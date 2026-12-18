#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Local LLM benchmark 1.4.1 (2026-12-18)

Measures prefill and decode speed (tokens/s) of the model that is currently
served by a running local inference server (OpenAI-compatible API by default).
Standard library only. Speeds come from the engine's own clock (`timings` in
the non-streaming reply), not from network timing.

Usage (from a terminal, with the model already running):
  <build>\\terminal\\.venv\\Scripts\\python.exe strata_benchmark.py
  ... strata_benchmark.py --mode full
  ... strata_benchmark.py --nick John --publish
  ... strata_benchmark.py --no-publish
  ... strata_benchmark.py --port 8010 --gpu-layers 99
  ... strata_benchmark.py --runtime llama.cpp --engine-version b1234
  ... strata_benchmark.py --runtime ollama --port 11434
  ... strata_benchmark.py --runtime lm-studio --port 1234
  ... strata_benchmark.py --runtime jan --port 1337 --api-key YOUR_KEY
  ... strata_benchmark.py --model local:qwen4-35b-a3b-iq4_xs:177c4638b254
  ... strata_benchmark.py --host 127.0.0.1 --port 10100 --api-prefix /inference \
        --engine-name Magnitude --engine-version local --no-publish
  ... strata_benchmark.py --cpu-kernels "AVX-2"
"""
import argparse
import csv
import hashlib
import json
import os
import platform
import random
import re
import statistics
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone

BENCH_VERSION = "1.4.1"
SCHEMA = 2  # Keep schema 2: Code_1.1.1.gs already accepts it.
REPO = "FirstEverTech/Strata-AVX-Installer"
ENDPOINT_URL = "https://raw.githubusercontent.com/%s/main/data/strata-benchmark-endpoint.txt" % REPO
RESULTS_URL = "https://github.com/%s/issues/1" % REPO
HERE = os.path.dirname(os.path.abspath(__file__))

SIZES = {"1k": 1024, "8k": 8192, "32k": 32768}
MODES = {
    "quick": (["1k", "8k"], 2, 2),
    "full": (["1k", "8k", "32k"], 3, 3),
}
GEN_TOKENS = 96
MIN_DECODED = 32
TASK = "Write a long, detailed essay about the history of computing."

_VOCAB = ("system memory kernel buffer thread socket process register cache "
          "latency bandwidth compiler pointer vector matrix tensor layer token "
          "context window server client request response schema module driver "
          "packet stream queue signal clock cycle branch fetch decode issue "
          "retire block page table index hash tree graph node edge path route "
          "field record column row query plan scan join merge sort split").split()


# ---------------------------------------------------------------- WinAPI console (black background + banner)

_ISATTY = bool(getattr(sys.stdout, "isatty", lambda: False)())
_win = None
if os.name == "nt" and _ISATTY:
    try:
        import ctypes
        from ctypes import wintypes

        class COORD(ctypes.Structure):
            _fields_ = [("X", wintypes.SHORT), ("Y", wintypes.SHORT)]

        class SMALL_RECT(ctypes.Structure):
            _fields_ = [("Left", wintypes.SHORT), ("Top", wintypes.SHORT),
                        ("Right", wintypes.SHORT), ("Bottom", wintypes.SHORT)]

        class CONSOLE_SCREEN_BUFFER_INFO(ctypes.Structure):
            _fields_ = [("dwSize", COORD), ("dwCursorPosition", COORD),
                        ("wAttributes", wintypes.WORD), ("srWindow", SMALL_RECT),
                        ("dwMaximumWindowSize", COORD)]

        k32 = ctypes.windll.kernel32
        STD_OUTPUT_HANDLE = -11
        h_out = k32.GetStdHandle(STD_OUTPUT_HANDLE)
        _win = (k32, h_out, COORD, CONSOLE_SCREEN_BUFFER_INFO)
    except Exception:
        _win = None

FG_WHITE = 0x0007   # gray/white on black (default)
FG_BRIGHT = 0x000F  # bright white on black
FG_YELLOW = 0x000E
FG_GREEN = 0x000A
FG_CYAN = 0x000B
FG_RED = 0x000C
BG_BLUE = 0x0010    # dark blue background bit
ATTR_BLUE_WHITE = 0x001F
ATTR_BLACK_WHITE = 0x000F
ATTR_BLACK_GRAY = 0x0008


def _fill_attr(count, attr, start=0):
    if not _win:
        return
    k32, h_out, COORD, _ = _win
    import ctypes
    written = ctypes.wintypes.DWORD(0)
    c = COORD(start, 0)
    k32.FillConsoleOutputAttribute(h_out, attr, count, c, ctypes.byref(written))


def _fill_chars(char, count, start=0):
    if not _win:
        return
    k32, h_out, COORD, _ = _win
    import ctypes
    written = ctypes.wintypes.DWORD(0)
    c = COORD(start, 0)
    k32.FillConsoleOutputCharacterW(h_out, ctypes.wintypes.WCHAR(char), count, c, ctypes.byref(written))


def _set_attr(attr):
    if not _win:
        return
    k32, h_out, _, _ = _win
    k32.SetConsoleTextAttribute(h_out, attr)


def _paint_entire_screen_black():
    if not _win:
        return
    k32, h_out, COORD, INFO = _win
    import ctypes
    info = INFO()
    if not k32.GetConsoleScreenBufferInfo(h_out, ctypes.byref(info)):
        return
    cells = info.dwSize.X * info.dwSize.Y
    _fill_attr(cells, 0x0000)
    _fill_chars(" ", cells)
    _fill_attr(cells, ATTR_BLACK_WHITE)
    k32.SetConsoleCursorPosition(h_out, COORD(0, 0))


def _paint_row_blue(row_y, width):
    if not _win:
        return
    k32, h_out, COORD, _ = _win
    import ctypes
    written = ctypes.wintypes.DWORD(0)
    k32.FillConsoleOutputAttribute(h_out, ATTR_BLUE_WHITE, width, COORD(0, row_y), ctypes.byref(written))


def _write_banner_line(row_y, text, fg_attr=FG_WHITE):
    if not _win:
        sys.stdout.write(text + "\n")
        return
    k32, h_out, COORD, _ = _win
    import ctypes
    written = ctypes.wintypes.DWORD(0)
    k32.SetConsoleCursorPosition(h_out, COORD(0, row_y))
    attr = BG_BLUE | (fg_attr & 0x0F)
    _paint_row_blue(row_y, len(text))
    k32.SetConsoleTextAttribute(h_out, attr)
    k32.WriteConsoleW(h_out, text, len(text), ctypes.byref(written), None)
    k32.SetConsoleTextAttribute(h_out, ATTR_BLACK_WHITE)


def _row(text, inner=71):
    t = text[:inner]
    left = (inner - len(t)) // 2
    return ("**" + ((" " * left) + t).ljust(inner) + "**")


def _write_colored_segment(text, attr):
    if _win:
        k32, h_out, _, _ = _win
        import ctypes
        written = ctypes.wintypes.DWORD(0)
        k32.SetConsoleTextAttribute(h_out, attr)
        k32.WriteConsoleW(h_out, text, len(text), ctypes.byref(written), None)
        k32.SetConsoleTextAttribute(h_out, ATTR_BLACK_WHITE)
    else:
        sys.stdout.write(text)
    sys.stdout.flush()


def show_banner(engine_name):
    strata = engine_name == "Strata"
    _paint_entire_screen_black()
    rows = [
        ("/" + "*" * 73, FG_WHITE),
        (_row("STRATA AVX - LOCAL LLM ON YOUR OWN PC" if strata else "LOCAL LLM ON YOUR OWN PC"), FG_BRIGHT),
        (_row("-" * 69), FG_BRIGHT),
        (_row(""), FG_BRIGHT),
        (_row(("STRATA AVX BENCHMARK - v%s" if strata else "LOCAL LLM BENCHMARK - v%s") % BENCH_VERSION), FG_YELLOW),
        (_row(""), FG_BRIGHT),
        (_row("Author: Marcin Grygiel / GitHub.com/FirstEverTech"), FG_GREEN),
        (_row(""), FG_BRIGHT),
        (_row("Builds Strata for AVX CPUs and runs local GGUF models offline." if strata
              else "Benchmarks a local OpenAI-compatible inference server."), FG_BRIGHT),
        (_row("Measures prompt and generation speed, publishes nothing by default."), FG_BRIGHT),
        (_row("Use at your own risk."), FG_BRIGHT),
        (_row(""), FG_BRIGHT),
        (("*" * 73) + "/", FG_WHITE),
    ]
    for y, (text, fg) in enumerate(rows):
        _write_banner_line(y, text, fg)
    if _win:
        k32, h_out, COORD, _ = _win
        k32.SetConsoleCursorPosition(h_out, COORD(0, len(rows)))
        k32.SetConsoleTextAttribute(h_out, ATTR_BLACK_WHITE)
    sys.stdout.flush()


def show_info_box(model, mode, ctx, out_dir):
    bar = " " + ("=" * 73)
    _write_colored_segment("\n" + bar + "\n", FG_GREEN)
    _write_colored_segment(" [MODEL]     ", FG_GREEN)
    _write_colored_segment("%s\n\n" % model, ATTR_BLACK_WHITE)
    _write_colored_segment(" [MODE]      ", FG_BRIGHT)
    _write_colored_segment("%s\n" % mode, FG_CYAN)
    _write_colored_segment(" [CONTEXT]   ", FG_BRIGHT)
    _write_colored_segment("%s tokens\n" % (ctx if ctx is not None else "n/a"), ATTR_BLACK_WHITE)
    _write_colored_segment(" [RESULTS]   ", FG_BRIGHT)
    _write_colored_segment("%s\n\n" % out_dir, ATTR_BLACK_WHITE)
    _write_colored_segment(" [EXIT]      ", FG_BRIGHT)
    _write_colored_segment("Close this window (or press Ctrl+C) to stop the benchmark.\n", ATTR_BLACK_GRAY)
    _write_colored_segment(bar + "\n", FG_GREEN)


def _write_bracket(tag, text, tag_attr=FG_CYAN, text_attr=ATTR_BLACK_WHITE, newline=False):
    tail = "\n" if newline else ""
    if _win:
        k32, h_out, _, _ = _win
        import ctypes
        written = ctypes.wintypes.DWORD(0)
        k32.SetConsoleTextAttribute(h_out, tag_attr)
        head = " [" + tag + "]"
        k32.WriteConsoleW(h_out, head, len(head), ctypes.byref(written), None)
        k32.SetConsoleTextAttribute(h_out, text_attr)
        rest = "  " + text + tail
        k32.WriteConsoleW(h_out, rest, len(rest), ctypes.byref(written), None)
        k32.SetConsoleTextAttribute(h_out, ATTR_BLACK_WHITE)
        sys.stdout.flush()
    else:
        sys.stdout.write(" [%s]  %s%s" % (tag, text, tail))
        sys.stdout.flush()


def _write_tagline(tag, text, tag_attr=FG_WHITE, text_attr=ATTR_BLACK_WHITE, newline=False):
    tail = "\n" if newline else ""
    if _win:
        k32, h_out, _, _ = _win
        import ctypes
        written = ctypes.wintypes.DWORD(0)
        k32.SetConsoleTextAttribute(h_out, tag_attr)
        head = " [" + tag + "]"
        k32.WriteConsoleW(h_out, head, len(head), ctypes.byref(written), None)
        k32.SetConsoleTextAttribute(h_out, text_attr)
        rest = "  " + text + tail
        k32.WriteConsoleW(h_out, rest, len(rest), ctypes.byref(written), None)
        k32.SetConsoleTextAttribute(h_out, ATTR_BLACK_WHITE)
        sys.stdout.flush()
    else:
        sys.stdout.write(" [%s]  %s%s" % (tag, text, tail))
        sys.stdout.flush()


def _status_line(text):
    _write_bracket(" .. ", text, tag_attr=FG_GREEN, newline=True)


def _read_answer():
    if sys.stdin is not None and sys.stdin.isatty():
        try:
            return input()
        except EOFError:
            return ""
    line = sys.stdin.readline() if sys.stdin is not None else ""
    return line.rstrip("\r\n")


# ---------------------------------------------------------------- HTTP / runtime adapters

class Api:
    """Small runtime adapters. All timings are taken from the runtime response.

    OpenAI-compatible runtimes: Strata, llama.cpp, KoboldCpp, Jan, LocalAI,
    and Magnitude (with --api-prefix /inference).
    Native APIs: Ollama and LM Studio.
    """
    def __init__(self, host, port, key, timeout, runtime="auto", api_prefix=""):
        self.base = "http://%s:%d" % (host, port)
        self.key = key
        self.timeout = timeout
        self.runtime = runtime
        self.api_prefix = api_prefix.rstrip("/")
        self.num_ctx = None  # explicit context for Ollama / LM Studio

    def _req(self, path, body=None, timeout=None):
        headers = {"Content-Type": "application/json"}
        if self.key:
            headers["Authorization"] = "Bearer " + self.key
        data = json.dumps(body).encode("utf-8") if body is not None else None
        req = urllib.request.Request(self.base + self.api_prefix + path, data=data, headers=headers,
                                     method="POST" if body is not None else "GET")
        with urllib.request.urlopen(req, timeout=timeout or self.timeout) as r:
            return json.loads(r.read().decode("utf-8", "replace"))

    def models(self):
        if self.runtime == "ollama":
            raw = self._req("/api/tags", timeout=15)
            models = raw.get("models") or []
            return {"data": [{"id": x.get("name"), "owned_by": "ollama"} for x in models if x.get("name")]}
        if self.runtime == "lm-studio":
            raw = self._req("/api/v1/models", timeout=15)
            models = [x for x in (raw.get("models") or []) if x.get("type") == "llm"]
            loaded = []
            for item in models:
                instances = item.get("loaded_instances") or []
                if instances:
                    inst = instances[0]
                    loaded.append({"id": inst.get("id") or item.get("key"),
                                   "owned_by": "lm-studio",
                                   "context_length": (inst.get("config") or {}).get("context_length"),
                                   "quantization": (item.get("quantization") or {}).get("name")})
            if not loaded:
                raise RuntimeError("LM Studio has no loaded LLM. Load a GGUF model first.")
            return {"data": loaded}
        return self._req("/v1/models", timeout=15)

    def props(self):
        if self.runtime in ("ollama", "lm-studio"):
            return {}
        try:
            p = self._req("/props", timeout=10)
            return p if isinstance(p, dict) else {}
        except Exception:
            return {}

    @staticmethod
    def _number(value):
        return value if isinstance(value, (int, float)) and not isinstance(value, bool) else None

    def chat(self, model, messages, max_tokens):
        t0 = time.perf_counter()
        if self.runtime == "ollama":
            opts = {"temperature": 0, "num_predict": max_tokens}
            if self.num_ctx:
                opts["num_ctx"] = self.num_ctx
            reply = self._req("/api/chat", {
                "model": model, "messages": messages, "stream": False,
                "options": opts
            })
            wall = time.perf_counter() - t0
            prompt_n = self._number(reply.get("prompt_eval_count"))
            predicted_n = self._number(reply.get("eval_count"))
            prompt_ns = self._number(reply.get("prompt_eval_duration"))
            predicted_ns = self._number(reply.get("eval_duration"))
            prompt_tps = prompt_n / (prompt_ns / 1e9) if prompt_n and prompt_ns and prompt_ns > 0 else None
            decode_tps = predicted_n / (predicted_ns / 1e9) if predicted_n and predicted_ns and predicted_ns > 0 else None
            return {"wall_s": wall, "prompt_tokens": prompt_n, "completion_tokens": predicted_n,
                    "cache_n": reply.get("prompt_eval_cached_count"), "prompt_n": prompt_n,
                    "prompt_ms": prompt_ns / 1e6 if prompt_ns is not None else None,
                    "prompt_tps": prompt_tps, "predicted_n": predicted_n,
                    "predicted_ms": predicted_ns / 1e6 if predicted_ns is not None else None,
                    "decode_tps": decode_tps, "source": "engine" if decode_tps and prompt_tps else "wall"}

        if self.runtime == "lm-studio":
            # LM Studio v1 exposes engine-side input/output counts and decode tok/s,
            # but not prompt-processing duration. Prefill is intentionally left N/A.
            user_text = "\n".join(str(m.get("content", "")) for m in messages if m.get("role") == "user")
            body = {"model": model, "input": user_text,
                    "temperature": 0, "max_output_tokens": max_tokens,
                    "stream": False, "store": False}
            if self.num_ctx:
                body["context_length"] = self.num_ctx
            reply = self._req("/api/v1/chat", body)
            wall = time.perf_counter() - t0
            stats = reply.get("stats") or {}
            prompt_n = self._number(stats.get("input_tokens"))
            predicted_n = self._number(stats.get("total_output_tokens"))
            decode_tps = self._number(stats.get("tokens_per_second"))
            predicted_ms = (predicted_n / decode_tps * 1000.0) if predicted_n and decode_tps and decode_tps > 0 else None
            return {"wall_s": wall, "prompt_tokens": prompt_n, "completion_tokens": predicted_n,
                    "cache_n": None, "prompt_n": prompt_n, "prompt_ms": None,
                    "prompt_tps": None, "predicted_n": predicted_n,
                    "predicted_ms": predicted_ms, "decode_tps": decode_tps,
                    "source": "engine" if decode_tps is not None and prompt_n is not None else "wall"}

        body = {"model": model, "messages": messages, "max_tokens": max_tokens,
                "temperature": 0, "stream": False}
        reply = self._req("/v1/chat/completions", body)
        wall = time.perf_counter() - t0
        usage = reply.get("usage") or {}
        tm = reply.get("timings") or {}
        prompt_n = self._number(usage.get("prompt_tokens"))
        predicted_n = self._number(tm.get("predicted_n", usage.get("completion_tokens")))
        prompt_ms = self._number(tm.get("prompt_ms"))
        predicted_ms = self._number(tm.get("predicted_ms"))
        prompt_tps = self._number(tm.get("prompt_per_second"))
        decode_tps = self._number(tm.get("predicted_per_second"))
        out = {"wall_s": wall, "prompt_tokens": prompt_n,
               "completion_tokens": self._number(usage.get("completion_tokens")),
               "cache_n": self._number(tm.get("cache_n")),
               "prompt_n": self._number(tm.get("prompt_n")), "prompt_ms": prompt_ms,
               "prompt_tps": prompt_tps, "predicted_n": predicted_n,
               "predicted_ms": predicted_ms, "decode_tps": decode_tps,
               "source": "engine" if tm else "wall"}
        if out["decode_tps"] is None and out["completion_tokens"] and wall > 0:
            out["decode_tps"] = out["completion_tokens"] / wall
            out["source"] = "wall"
        return out


# ---------------------------------------------------------------- prompts

def filler(words, seed):
    rnd = random.Random(seed)
    return " ".join(rnd.choice(_VOCAB) for _ in range(max(0, words)))


def build_messages(nonce, words):
    text = "[%s]\n%s\n\n%s" % (nonce, filler(words, 1234), TASK)
    return [{"role": "user", "content": text}]


def new_nonce():
    return "%012x" % random.SystemRandom().getrandbits(48)


def calibrate(api, model):
    base = api.chat(model, build_messages(new_nonce(), 0), 1)["prompt_tokens"]
    w = 600
    big = api.chat(model, build_messages(new_nonce(), w), 1)["prompt_tokens"]
    if not base or not big or big <= base:
        raise RuntimeError("Calibration failed (server returned no prompt_tokens)")
    return base, (big - base) / float(w)


# ---------------------------------------------------------------- hardware

def _run(cmd, timeout=15):
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return r.stdout.strip() if r.returncode == 0 else ""
    except Exception:
        return ""


def detect_hardware():
    hw = {"os": "%s %s" % (platform.system(), platform.release()), "cpu": None, "isa": None,
          "gpu": None, "vram_mb": None, "driver": None, "cc": None, "ram_gb": None}
    if os.name == "nt":
        hw["cpu"] = _run(["powershell", "-NoProfile", "-Command",
                          "(Get-CimInstance Win32_Processor | Select-Object -First 1).Name"]) or None
        try:
            import ctypes

            class MS(ctypes.Structure):
                _fields_ = [("dwLength", ctypes.c_ulong), ("dwMemoryLoad", ctypes.c_ulong),
                            ("ullTotalPhys", ctypes.c_ulonglong), ("ullAvailPhys", ctypes.c_ulonglong),
                            ("ullTotalPageFile", ctypes.c_ulonglong), ("ullAvailPageFile", ctypes.c_ulonglong),
                            ("ullTotalVirtual", ctypes.c_ulonglong), ("ullAvailVirtual", ctypes.c_ulonglong),
                            ("ullAvailExtendedVirtual", ctypes.c_ulonglong)]
            ms = MS()
            ms.dwLength = ctypes.sizeof(MS)
            ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(ms))
            hw["ram_gb"] = round(ms.ullTotalPhys / 1024 ** 3)
            f = ctypes.windll.kernel32.IsProcessorFeaturePresent
            hw["isa"] = "AVX512" if f(41) else "AVX2" if f(40) else "AVX" if f(39) else "no AVX"
        except Exception:
            pass
    else:
        hw["cpu"] = platform.processor() or None
    out = _run(["nvidia-smi", "--query-gpu=name,memory.total,driver_version,compute_cap",
                "--format=csv,noheader,nounits"])
    if out:
        p = [x.strip() for x in out.splitlines()[0].split(",")]
        if len(p) >= 4:
            hw["gpu"], hw["driver"], hw["cc"] = p[0], p[2], p[3]
            try:
                hw["vram_mb"] = int(float(p[1]))
            except ValueError:
                pass
    return hw


def load_hardware_json():
    path = os.path.join(HERE, "hardware.json")
    try:
        with open(path, "r", encoding="utf-8-sig") as f:
            d = json.load(f)
        return d if isinstance(d, dict) else {}
    except Exception:
        return {}


# ---------------------------------------------------------------- engine

def detect_engine(props, entry, name=None, version=None, runtime="auto"):
    build = str(props.get("build_info") or "").strip()
    owner = str(entry.get("owned_by") or "").lower()
    eng = {"engine": "unknown", "engine_version": None, "engine_commit": None}
    llama = re.match(r"^(b\d+)(?:-([0-9a-fA-F]+))?", build)
    if build.lower().startswith("strata") or owner == "strata":
        eng["engine"] = "Strata"
        eng["engine_version"] = build[6:].strip() or None if build.lower().startswith("strata") else None
    elif llama or owner == "llamacpp":
        eng["engine"] = "llama.cpp"
        if llama:
            eng["engine_version"], eng["engine_commit"] = llama.group(1), llama.group(2)
    elif build:
        eng["engine_version"] = build[:48]
    runtime_names = {"strata": "Strata", "llama.cpp": "llama.cpp", "koboldcpp": "KoboldCpp",
                     "jan": "Jan", "localai": "LocalAI", "ollama": "Ollama", "lm-studio": "LM Studio"}
    if runtime in runtime_names and not name:
        name = runtime_names[runtime]
    if name:
        if name.lower() != eng["engine"].lower():
            eng["engine_version"], eng["engine_commit"] = None, None
        eng["engine"] = "Strata" if name.lower() == "strata" else name
    if version:
        eng["engine_version"] = version
    return eng


def engine_label(res):
    v = res.get("engine_version")
    if res["engine"] == "Strata":
        v = res["sw"].get("strata") or v
    return res["engine"] + (" " + str(v) if v else "")


# ---------------------------------------------------------------- memory

def memory_status():
    """(available RAM, total RAM, committed) in GB, or None."""
    gb = 1024.0 ** 3
    try:
        if os.name == "nt":
            import ctypes

            class MS(ctypes.Structure):
                _fields_ = [("dwLength", ctypes.c_ulong), ("dwMemoryLoad", ctypes.c_ulong),
                            ("ullTotalPhys", ctypes.c_ulonglong), ("ullAvailPhys", ctypes.c_ulonglong),
                            ("ullTotalPageFile", ctypes.c_ulonglong), ("ullAvailPageFile", ctypes.c_ulonglong),
                            ("ullTotalVirtual", ctypes.c_ulonglong), ("ullAvailVirtual", ctypes.c_ulonglong),
                            ("ullAvailExtendedVirtual", ctypes.c_ulonglong)]
            ms = MS()
            ms.dwLength = ctypes.sizeof(MS)
            if not ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(ms)):
                return None
            return (ms.ullAvailPhys / gb, ms.ullTotalPhys / gb,
                    (ms.ullTotalPageFile - ms.ullAvailPageFile) / gb)
        info = {}
        with open("/proc/meminfo") as f:
            for line in f:
                k, v = line.split(":", 1)
                info[k] = int(v.split()[0]) * 1024
        return (info["MemAvailable"] / gb, info["MemTotal"] / gb, info.get("Committed_AS", 0) / gb)
    except Exception:
        return None


class MemoryWatch:
    """Samples system memory while a test size runs; keeps the lowest available value."""

    def __init__(self, enabled):
        self.before = memory_status() if enabled else None
        self.low = self.before[0] if self.before else None
        self._stop = threading.Event()
        self._t = threading.Thread(target=self._loop, daemon=True)
        if self.before:
            self._t.start()

    def _loop(self):
        while not self._stop.wait(0.5):
            m = memory_status()
            if m:
                self.low = min(self.low, m[0])

    def finish(self):
        if not self.before:
            return None
        self._stop.set()
        self._t.join()
        after = memory_status() or self.before
        low = min(self.low, after[0])
        limit = min(2.0, self.before[1] * 0.07)
        return {"available_before_gb": round(self.before[0], 1), "available_min_gb": round(low, 1),
                "available_after_gb": round(after[0], 1), "committed_before_gb": round(self.before[2], 1),
                "committed_after_gb": round(after[2], 1), "total_gb": round(self.before[1], 1),
                "pressure": low < limit}


# ---------------------------------------------------------------- stats

def med(v):
    return round(statistics.median(v), 2) if v else None


def _print_run_line(label, kind, i, prompt_tokens, cache_n, prompt_tps, decode_tps, ok):
    """Wypisuje linię wyniku: 1 spacja, nawias cold=cyan / warm=czerwony,
    'prom' i 'cach' skrócone o 2 znaki, żeby nie łamało się w oknie 80 kolumn."""
    tag = "[%s %s %d]" % (label, kind, i)
    bracket_attr = FG_CYAN if kind == "cold" else FG_RED
    rest = " prom %s t (cach %s), prefill %s t/s, decode %s t/s%s" % (
        prompt_tokens, cache_n,
        "-" if prompt_tps is None else "%.1f" % prompt_tps,
        "-" if decode_tps is None else "%.1f" % decode_tps,
        "" if ok else "  (too few tokens, ignored)")
    if _win:
        k32, h_out, _, _ = _win
        import ctypes
        written = ctypes.wintypes.DWORD(0)
        k32.SetConsoleTextAttribute(h_out, ATTR_BLACK_WHITE)
        k32.WriteConsoleW(h_out, " ", 1, ctypes.byref(written), None)
        k32.SetConsoleTextAttribute(h_out, bracket_attr)
        k32.WriteConsoleW(h_out, tag, len(tag), ctypes.byref(written), None)
        k32.SetConsoleTextAttribute(h_out, ATTR_BLACK_WHITE)
        k32.WriteConsoleW(h_out, rest + "\n", len(rest) + 1, ctypes.byref(written), None)
        sys.stdout.flush()
    else:
        print(" " + tag + rest, flush=True)


def run_size(api, model, label, target, base, tpw, n_cold, n_warm, samples):
    words = int((target - base) / tpw)
    runs = []

    def record(kind, i, r):
        ok = (r["predicted_n"] or 0) >= MIN_DECODED
        row = dict(r, size=label, kind=kind, index=i, ok=ok)
        samples.append(row)
        runs.append(row)
        _print_run_line(label, kind, i, r["prompt_tokens"], r["cache_n"],
                        r["prompt_tps"], r["decode_tps"], ok)

    last_messages = None
    try:
        for i in range(1, n_cold + 1):
            last_messages = build_messages(new_nonce(), words)
            record("cold", i, api.chat(model, last_messages, GEN_TOKENS))
        for i in range(1, n_warm + 1):
            record("warm", i, api.chat(model, last_messages, GEN_TOKENS))
    except urllib.error.HTTPError as e:
        detail = ""
        try:
            detail = e.read().decode("utf-8", "replace")[:200]
        except Exception:
            pass
        return {"skipped": "HTTP %d %s" % (e.code, detail)}
    except Exception as e:
        return {"skipped": "%s: %s" % (type(e).__name__, e)}

    cold = [r for r in runs if r["kind"] == "cold"]
    warm = [r for r in runs if r["kind"] == "warm"]
    dec = [r["decode_tps"] for r in runs if r["ok"] and r["decode_tps"]]
    pre = [r["prompt_tps"] for r in cold if r["prompt_tps"]]
    return {
        "target_tokens": target,
        "prompt_tokens": med([r["prompt_tokens"] for r in cold if r["prompt_tokens"]]),
        "prefill_tps": med(pre),
        "prefill_max": round(max(pre), 2) if pre else None,
        "prefill_s": med([r["prompt_ms"] / 1000.0 for r in cold if r["prompt_ms"]]),
        "decode_tps": med(dec),
        "decode_min": round(min(dec), 2) if dec else None,
        "decode_max": round(max(dec), 2) if dec else None,
        "warm_prompt_ms": med([r["prompt_ms"] for r in warm if r["prompt_ms"] is not None]),
        "warm_cache_n": med([r["cache_n"] for r in warm if r["cache_n"] is not None]),
        "n": len(dec),
        "source": runs[0]["source"] if runs else None,
    }


# ---------------------------------------------------------------- output

def fmt(v, d=1):
    return "-" if v is None else ("%.*f" % (d, v) if isinstance(v, float) else str(v))


def fmt_context(v):
    try:
        n = int(v)
    except (TypeError, ValueError):
        return "-"
    short = "%dM" % (n // 1048576) if n % 1048576 == 0 else "%dK" % round(n / 1024.0)
    return "%s (%d tokens)" % (short, n)


def warnings_for(res):
    out = []
    if res.get("timing_source") == "wall":
        out.append("Speeds from wall clock, not engine clock. Not comparable with engine-timed runs.")
    elif res.get("timing_source") == "mixed":
        out.append("Mixed engine and wall-clock samples detected. The run is not eligible for publication or direct ranking.")
    if res.get("engine") == "LM Studio" and not (res.get("score") or {}).get("prefill_tps_8k"):
        out.append("LM Studio native API exposes input token count and generation tok/s, but not prompt-processing duration; prefill t/s is unavailable and this run cannot be published to the ranking table.")
    for label, r in res["results"].items():
        m = r.get("memory")
        if m and m["pressure"]:
            out.append("RAM pressure detected @ %s prompt: %.1f of %.1f GB available at the lowest point. "
                       "Possibly measured while swapping." % (label, m["available_min_gb"], m["total_gb"]))
    return out


def table_lines(results, max_width=79):
    """Console table. Column widths follow the content; if the table is wider than the
    console, padding and then decimals are given up, widest offenders first."""
    rows = [(k, r) for k, r in results.items() if "skipped" not in r]

    def num(v, d):
        return "-" if v is None else "%.*f" % (d, v)

    def build(tight, pre_d, mm_d, unit):
        head = ["Siz", "Prom", "Prefill", "Pre.", "Decode", "Min-Max", "Warm", "Run"]
        align = ["<", ">", "<", ">", "<", "^", "^", "^"]
        body = [[k, num(r["prompt_tokens"], 0), num(r["prefill_tps"], pre_d) + unit,
                 num(r["prefill_s"], 1) + " s", num(r["decode_tps"], 1) + unit,
                 "%s-%s" % (num(r["decode_min"], mm_d), num(r["decode_max"], mm_d)),
                 num(r["warm_prompt_ms"], 0), str(r["n"])] for k, r in rows]
        pad = [0 if i in tight else 1 for i in range(8)]
        width = [max([len(head[i]) + 2] + [len(b[i]) + 2 * pad[i] for b in body]) for i in range(8)]

        def line(cells, is_head):
            out = []
            for i, x in enumerate(cells):
                p = 1 if is_head else pad[i]
                inner = width[i] - 2 * p
                out.append(" " * p + format(x, "%s%d" % ("<" if is_head else align[i], inner)) + " " * p)
            return " |" + "|".join(out) + "|"

        return [line(head, True), " |" + "|".join("-" * w for w in width) + "|"] + [line(b, False) for b in body]

    every = set(range(8))
    for opts in [(set(), 1, 1, " t/s"), ({5}, 1, 1, " t/s"), ({5}, 0, 1, " t/s"), ({5}, 0, 0, " t/s"),
                 (every, 0, 0, " t/s"), (every, 0, 0, "")]:
        lines = build(*opts)
        if max(map(len, lines)) <= max_width:
            break
    return lines


def make_report(res):
    m, hw, sw = res["model"], res["hw"], res["sw"]
    L = []
    L.append("# Local LLM benchmark 1.4.1 - engine: %s" % engine_label(res))
    L.append("")
    L.append("- Date (UTC): %s" % res["date"])
    L.append("- Model: %s (quant %s)" % (m.get("id"), fmt(m.get("quant"))))
    L.append("- Context window (configured): %s" % fmt_context(m.get("context")))
    L.append("- CPU: %s (%s)" % (fmt(hw.get("cpu")), fmt(hw.get("isa"))))
    L.append("- GPU: %s, %s MB, driver %s, CC %s" % (fmt(hw.get("gpu")), fmt(hw.get("vram_mb")),
                                                    fmt(hw.get("driver")), fmt(hw.get("cc"))))
    L.append("- RAM: %s GB, OS: %s" % (fmt(hw.get("ram_gb")), fmt(hw.get("os"))))
    L.append("- Engine: %s%s" % (engine_label(res),
             ", commit %s" % res["engine_commit"] if res.get("engine_commit") else ""))
    L.append("- GPU layers: %s" % (res["gpu_layers"] if res.get("gpu_layers") is not None else "not reported"))
    if res.get("cpu_kernels"):
        L.append("- CPU expert kernels: %s" % res["cpu_kernels"])
    L.append("- Benchmark %s, mode %s, speeds from the %s clock (decode = generated tokens / engine decode time)" % (BENCH_VERSION, res["mode"],
                                                                    res.get("timing_source")))
    L.append("")
    L.append("| Test size | Prompt tokens | Prefill t/s | Prefill time (s) | Decode t/s (median) | Decode min-max | Warm prompt (ms) | Runs |")
    L.append("|---|---|---|---|---|---|---|---|")
    for label, r in res["results"].items():
        if "skipped" in r:
            L.append("| %s | skipped: %s | | | | | | |" % (label, r["skipped"]))
            continue
        L.append("| %s | %s | %s | %s | %s | %s-%s | %s | %s |" % (
            label, fmt(r["prompt_tokens"], 0), fmt(r["prefill_tps"]), fmt(r["prefill_s"]),
            fmt(r["decode_tps"]), fmt(r["decode_min"]), fmt(r["decode_max"]),
            fmt(r["warm_prompt_ms"], 0), r["n"]))
    L.append("")
    sc = res["score"]
    ctx = fmt_context(m.get("context"))
    L.append("**Score (median, ranking key): decode %s t/s, prefill %s t/s @ 8k prompt, context window %s.**" % (
        fmt(sc.get("decode_tps_8k")), fmt(sc.get("prefill_tps_8k")), ctx))
    L.append("")
    for label, r in res["results"].items():
        if "skipped" not in r:
            L.append("- Best (max) @ %s prompt: decode %s t/s, prefill %s t/s" % (
                label, fmt(r["decode_max"]), fmt(r["prefill_max"])))
    for w in warnings_for(res):
        L.append("")
        L.append("\u26a0 " + w)
    L.append("")
    return "\n".join(L)


def _print_console_report(res, folder, elapsed):
    """Konsolowe podsumowanie wg wymaganego układu i kolorów."""
    m, hw, sw = res["model"], res["hw"], res["sw"]
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    _write_colored_segment(" # %s\n" % ("Strata AVX Benchmark" if res["engine"] == "Strata" else "Local LLM Benchmark"), ATTR_BLACK_WHITE)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    _write_colored_segment(" - Date (UTC): %s\n" % res["date"], FG_YELLOW)
    _write_colored_segment(" - Model: %s (quant %s)\n" % (m.get("id"), fmt(m.get("quant"))), FG_YELLOW)
    _write_colored_segment(" - Context window (configured): %s\n" % fmt_context(m.get("context")), FG_YELLOW)
    _write_colored_segment(" - CPU: %s (%s)\n" % (fmt(hw.get("cpu")), fmt(hw.get("isa"))), FG_YELLOW)
    _write_colored_segment(" - GPU: %s, %s MB, driver %s, CC %s\n" % (
        fmt(hw.get("gpu")), fmt(hw.get("vram_mb")), fmt(hw.get("driver")), fmt(hw.get("cc"))), FG_YELLOW)
    _write_colored_segment(" - RAM: %s GB, OS: %s\n" % (fmt(hw.get("ram_gb")), fmt(hw.get("os"))), FG_YELLOW)
    _write_colored_segment(" - Engine: %s%s\n" % (engine_label(res),
        ", GPU layers %s" % res["gpu_layers"] if res.get("gpu_layers") is not None else ""), FG_YELLOW)
    if res.get("cpu_kernels"):
        _write_colored_segment(" - CPU expert kernels: %s\n" % res["cpu_kernels"], FG_YELLOW)
    _write_colored_segment(" - Runtime API: %s, model SHA-256: %s\n" % (res.get("runtime_api", "openai-compatible"), res.get("model_sha256") or "not recorded"), FG_YELLOW)
    _write_colored_segment(" - Benchmark %s, mode %s, speeds from the %s clock\n" % (
        BENCH_VERSION, res["mode"], res.get("timing_source")), FG_YELLOW)
    _write_colored_segment("   (decode = generated tokens /  engine decode time)\n", FG_YELLOW)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    for line in table_lines(res["results"]):
        _write_colored_segment(line + "\n", FG_GREEN)
    for label, r in res["results"].items():
        if "skipped" in r:
            _write_colored_segment(" [%s] skipped: %s\n" % (label, r["skipped"]), FG_YELLOW)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    sc = res["score"]
    _write_colored_segment(" Score: decode %s t/s @ 8k, prefill %s t/s @ 8k.  Elapsed: %d s.\n" % (
        fmt(sc.get("decode_tps_8k")), fmt(sc.get("prefill_tps_8k")), elapsed), FG_YELLOW)
    r8 = res["results"].get("8k") or {}
    if r8.get("decode_max"):
        _write_colored_segment(" Best:  decode %s t/s @ 8k, prefill %s t/s @ 8k.\n" % (
            fmt(r8["decode_max"]), fmt(r8.get("prefill_max"))), FG_YELLOW)
    for w in warnings_for(res):
        _write_colored_segment(" [WARN] %s\n" % w, FG_RED)
    short_dir = os.path.join(os.path.basename(os.path.dirname(folder)), os.path.basename(folder))
    _write_colored_segment(" Saved to: \\%s\n" % short_dir, ATTR_BLACK_GRAY)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)


def append_history(path, row):
    """Appends a row; columns missing from an older file are added at the end."""
    fields, old = [], []
    if os.path.exists(path):
        with open(path, "r", newline="", encoding="utf-8") as f:
            rd = csv.DictReader(f)
            fields = list(rd.fieldnames or [])
            old = list(rd)
    merged = fields + [k for k in row if k not in fields]
    if merged == fields:
        with open(path, "a", newline="", encoding="utf-8") as f:
            csv.DictWriter(f, fieldnames=fields).writerow(row)
        return
    with open(path + ".tmp", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=merged, extrasaction="ignore")
        w.writeheader()
        w.writerows(old + [row])
    os.replace(path + ".tmp", path)


def main():
    ap = argparse.ArgumentParser(description="Local LLM benchmark %s" % BENCH_VERSION)
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=8080)
    ap.add_argument("--api-key", default=os.environ.get("LOCAL_LLM_API_KEY", os.environ.get("STRATA_API_KEY", "")))
    ap.add_argument("--mode", choices=sorted(MODES), default="quick")
    ap.add_argument("--timeout", type=float, default=1800.0, help="per request, seconds")
    ap.add_argument("--out", default=os.path.join(HERE, "benchmark-results"))
    ap.add_argument("--nick", help="name shown in the public results table (default: Anonymous)")
    pub = ap.add_mutually_exclusive_group()
    pub.add_argument("--publish", "--submit", dest="publish", action="store_true", default=None,
                     help="publish the result without asking")
    pub.add_argument("--no-publish", dest="publish", action="store_false", help="keep the result local")
    ap.add_argument("--runtime", choices=["auto", "strata", "llama.cpp", "lm-studio", "ollama", "koboldcpp", "jan", "localai"],
                    default="auto", help="runtime/API adapter (default: auto/OpenAI-compatible)")
    ap.add_argument("--api-prefix", default="",
                    help="API path prefix, e.g. /inference for Magnitude")
    ap.add_argument("--model", help="model id to benchmark (default: first listed)")
    ap.add_argument("--engine-name", help="override the detected engine name")
    ap.add_argument("--engine-version", help="override the detected engine version")
    ap.add_argument("--gpu-layers", help="offload setting of the server, recorded only; does not configure it")
    ap.add_argument("--cpu-kernels", help="actual CPU expert kernel line reported by the engine, e.g. 'AVX-2'")
    ap.add_argument("--model-file", help="path to the exact GGUF file; SHA-256 is calculated")
    ap.add_argument("--model-sha256", help="SHA-256 of the exact model file (if --model-file is not supplied)")
    a = ap.parse_args()

    runtime_api = a.runtime if a.runtime in ("ollama", "lm-studio") else "openai"
    api = Api(a.host, a.port, a.api_key, a.timeout, runtime_api, a.api_prefix)
    try:
        info = api.models()
    except Exception as e:
        print("Cannot reach the server at %s (%s). Start the model first." % (api.base, e))
        return 2
    models_list = info.get("data") or []
    if a.model:
        matches = [m for m in models_list if m.get("id") == a.model]
        if not matches:
            print("Model %r not found. Available: %s" % (a.model, [m.get("id") for m in models_list]))
            return 2
        entry = matches[0]
    else:
        entry = models_list[0] if models_list else {}
    model = entry.get("id")
    props = api.props()
    ctx = (entry.get("context_length") or entry.get("max_model_len")
           or (props.get("default_generation_settings") or {}).get("n_ctx"))
    if a.runtime == "ollama":
        # Ollama defaults num_ctx to 4096; force at least enough for the 32K test
        # so the 8K and 32K prompts are not silently truncated.
        api.num_ctx = max(int(ctx or 0), 32768 + GEN_TOKENS + 64)
    elif a.runtime == "lm-studio":
        api.num_ctx = int(ctx) if ctx else None
    eng = detect_engine(props, entry, a.engine_name, a.engine_version, a.runtime)
    is_strata = eng["engine"] == "Strata"
    if not model:
        print("The server lists no model.")
        return 2

    nick, publish = ask_publish(a.nick, a.publish, model, a.mode, ctx, a.out, eng["engine"])

    sizes, n_cold, n_warm = MODES[a.mode]
    try:
        _status_line("Warm-up and calibration ...")
        api.chat(model, [{"role": "user", "content": "Hi"}], 8)
        base, tpw = calibrate(api, model)
    except Exception as e:
        print("Failed: %s" % e)
        return 2

    try:
        _status_line("Warm-up (discarded) ...")
        api.chat(model, build_messages(new_nonce(), int((SIZES["1k"] - base) / tpw)), GEN_TOKENS)
    except Exception as e:
        print("Warm-up failed: %s" % e)
        return 2

    print("", flush=True)
    samples, results = [], {}
    t_start = time.time()
    for label in sizes:
        target = SIZES[label]
        if ctx and target + GEN_TOKENS + 64 > int(ctx):
            results[label] = {"skipped": "context %s is too small" % ctx}
            print(" [%s] skipped: context %s is too small" % (label, ctx))
            continue
        watch = MemoryWatch(a.host in ("127.0.0.1", "localhost", "::1"))
        results[label] = run_size(api, model, label, target, base, tpw, n_cold, n_warm, samples)
        mem = watch.finish()
        if mem:
            results[label]["memory"] = mem
        if "skipped" in results[label]:
            print(" [%s] skipped: %s" % (label, results[label]["skipped"]))
    elapsed = round(time.time() - t_start)

    # hardware.json describes the Strata install. For non-Strata engines we keep
    # hw (CPU/RAM/GPU are the same machine) but drop sw and model, which are
    # Strata-specific.
    hj = load_hardware_json()
    if not is_strata:
        hj = {"hw": hj.get("hw")}
    hw = detect_hardware()
    hw.update({k: v for k, v in (hj.get("hw") or {}).items() if v is not None})
    sw = dict(hj.get("sw") or {})
    if is_strata and not sw.get("strata"):
        best = None
        try:
            for d in os.listdir(os.path.dirname(os.path.dirname(HERE))):
                mm = re.match(r"^Strata-(\d[\d.]*)-avx-cuda-", d)
                if mm:
                    ver = tuple(int(x) for x in mm.group(1).split("."))
                    if best is None or ver > best[0]:
                        best = (ver, mm.group(1))
        except OSError:
            pass
        if best:
            sw["strata"] = best[1]
    mdl = {"id": model, "quant": entry.get("quantization") or None, "context": ctx}
    mdl.update({k: v for k, v in (hj.get("model") or {}).items() if v is not None})
    if ctx:
        mdl["context"] = int(ctx)

    model_sha256 = a.model_sha256.strip().lower() if a.model_sha256 else None
    if a.model_file:
        h = hashlib.sha256()
        with open(os.path.abspath(a.model_file), "rb") as mf:
            for chunk in iter(lambda: mf.read(1024 * 1024), b""):
                h.update(chunk)
        model_sha256 = h.hexdigest()
    if model_sha256 and not re.match(r"^[0-9a-f]{64}$", model_sha256):
        raise ValueError("--model-sha256 must be exactly 64 hexadecimal characters")
    r8 = results.get("8k") or {}
    now = datetime.now(timezone.utc)
    res = {
        "schema": SCHEMA, "bench_version": BENCH_VERSION, "mode": a.mode,
        "date": now.strftime("%Y-%m-%dT%H:%M:%SZ"), "elapsed_s": elapsed,
        "timing_source": (samples[0]["source"] if samples and len({x["source"] for x in samples}) == 1
                          else "mixed" if samples else None),
        "script_sha256": hashlib.sha256(open(os.path.abspath(__file__), "rb").read()).hexdigest()[:16],
        "engine": eng["engine"], "engine_version": eng["engine_version"], "engine_commit": eng["engine_commit"],
        "gpu_layers": a.gpu_layers, "cpu_kernels": a.cpu_kernels or None,
        "model_sha256": model_sha256, "runtime_api": runtime_api,
        "api_prefix": a.api_prefix or "",
        "model": mdl, "hw": hw, "sw": sw, "results": results,
        "score": {"decode_tps_8k": r8.get("decode_tps"), "prefill_tps_8k": r8.get("prefill_tps")},
    }
    res["id"] = hashlib.sha256(json.dumps(res, sort_keys=True).encode()).hexdigest()[:12]

    folder = os.path.join(a.out, now.strftime("%Y%m%d-%H%M%S") + "-" + "".join(
        c if c.isalnum() or c in "-_." else "_" for c in model))
    os.makedirs(folder, exist_ok=True)
    with open(os.path.join(folder, "results.json"), "w", encoding="utf-8") as f:
        json.dump(dict(res, samples=samples), f, indent=2)
    with open(os.path.join(folder, "submission.json"), "w", encoding="ascii") as f:
        json.dump(res, f, ensure_ascii=True, separators=(",", ":"))
    with open(os.path.join(folder, "report.md"), "w", encoding="utf-8") as f:
        f.write(make_report(res))
    cols = ["size", "kind", "index", "ok", "prompt_tokens", "cache_n", "prompt_n", "prompt_ms", "prompt_tps",
            "predicted_n", "predicted_ms", "decode_tps", "wall_s", "source"]
    with open(os.path.join(folder, "samples.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        w.writeheader()
        w.writerows(samples)
    append_history(os.path.join(a.out, "history.csv"), {
        "date": res["date"], "model": model, "mode": a.mode, "gpu": hw.get("gpu"), "cpu": hw.get("cpu"),
        "strata": sw.get("strata"), "decode_tps_8k": res["score"]["decode_tps_8k"],
        "prefill_tps_8k": res["score"]["prefill_tps_8k"], "id": res["id"], "context_window": mdl.get("context"),
        "engine": res["engine"], "engine_version": res["engine_version"], "gpu_layers": a.gpu_layers})

    _print_console_report(res, folder, elapsed)

    if publish:
        submit(res, nick, os.path.join(folder, "submission.json"))
    return 0


def ask_publish(nick, publish, model, mode, ctx, out_dir, engine_name):
    show_banner(engine_name)
    _set_attr(ATTR_BLACK_WHITE)
    show_info_box(model, mode.capitalize(), ctx, out_dir)

    # pusty wiersz między zieloną ramką a [SENT]
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    _write_tagline("SENT", "Nick, hardware, software versions, model and speeds.\n",
                   tag_attr=FG_GREEN, text_attr=ATTR_BLACK_WHITE)

    if publish is None:
        publish = False
        if sys.stdin is not None and sys.stdin.isatty():
            _write_bracket(" .. ", "Publish the result on GitHub? [Y/N]: ", tag_attr=FG_GREEN)
            try:
                publish = input().strip().lower() in ("y", "yes", "")
            except EOFError:
                publish = False

    if publish and nick is None:
        _write_tagline("LINK", RESULTS_URL + "\n", tag_attr=FG_GREEN, text_attr=ATTR_BLACK_GRAY)
        _write_tagline("NICK", "Your nick/name [Enter = Anonymous]: ", tag_attr=FG_GREEN)
        nick = _read_answer()

    nick = " ".join((nick or "").split())[:32] or "Anonymous"
    return nick, publish


def submit(res, nick, path):
    try:
        _submit(res, nick, path)
    finally:
        print("")


def _submit(res, nick, path):
    if not res["score"].get("decode_tps_8k") or not res["score"].get("prefill_tps_8k"):
        print(" Not published: the 8k test has no complete result.")
        return
    if res.get("timing_source") != "engine":
        print(" Not published: the server returns no engine timings (wall clock only).")
        return
    try:
        with urllib.request.urlopen(ENDPOINT_URL, timeout=15) as r:
            url = r.read().decode("utf-8-sig").strip()
        if not url.startswith("https://script.google.com/"):
            raise ValueError("invalid endpoint address")
        body = json.dumps(dict(res, nick=nick)).encode("utf-8")
        req = urllib.request.Request(url, data=body, method="POST",
                                     headers={"Content-Type": "application/json"})
        print(" Publishing as %s ..." % nick, flush=True)
        with urllib.request.urlopen(req, timeout=60) as r:
            reply = json.loads(r.read().decode("utf-8"))
        if not reply.get("ok"):
            raise RuntimeError(reply.get("error") or "rejected by the server")
    except Exception as e:
        print(" Not published (%s: %s)" % (type(e).__name__, e))
        print(" The result is saved in: %s" % path)
        return
    print(" Published: %s" % RESULTS_URL)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("\nInterrupted.")
        sys.exit(130)