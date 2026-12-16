#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Strata AVX benchmark 1.1.0 (2026-12-16)

Measures prefill and decode speed (tokens/s) of the model that is currently
served by a running Strata server (OpenAI-compatible API, default port 8080).
Standard library only. Speeds come from the engine's own clock (`timings` in
the non-streaming reply), not from network timing.

Usage (from a terminal, with the model already running):
  <build>\\terminal\\.venv\\Scripts\\python.exe strata_benchmark.py
  ... strata_benchmark.py --mode full
  ... strata_benchmark.py --nick John --publish
  ... strata_benchmark.py --no-publish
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
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone

BENCH_VERSION = "1.1.0"
SCHEMA = 1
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


def show_banner():
    _paint_entire_screen_black()
    rows = [
        ("/" + "*" * 73, FG_WHITE),
        (_row("STRATA AVX - LOCAL LLM ON YOUR OWN PC"), FG_BRIGHT),
        (_row("-" * 69), FG_BRIGHT),
        (_row(""), FG_BRIGHT),
        (_row("STRATA AVX BENCHMARK - v%s" % BENCH_VERSION), FG_YELLOW),
        (_row(""), FG_BRIGHT),
        (_row("Author: Marcin Grygiel / GitHub.com/FirstEverTech"), FG_GREEN),
        (_row(""), FG_BRIGHT),
        (_row("Builds Strata for AVX CPUs and runs local GGUF models offline."), FG_BRIGHT),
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
    _write_bracket(" .. ", text, newline=True)


def _read_answer():
    if sys.stdin is not None and sys.stdin.isatty():
        try:
            return input()
        except EOFError:
            return ""
    line = sys.stdin.readline() if sys.stdin is not None else ""
    return line.rstrip("\r\n")


# ---------------------------------------------------------------- HTTP

class Api:
    def __init__(self, host, port, key, timeout):
        self.base = "http://%s:%d" % (host, port)
        self.key = key
        self.timeout = timeout

    def _req(self, path, body=None, timeout=None):
        headers = {"Content-Type": "application/json"}
        if self.key:
            headers["Authorization"] = "Bearer " + self.key
        data = json.dumps(body).encode("utf-8") if body is not None else None
        req = urllib.request.Request(self.base + path, data=data, headers=headers,
                                     method="POST" if body is not None else "GET")
        with urllib.request.urlopen(req, timeout=timeout or self.timeout) as r:
            return json.loads(r.read().decode("utf-8", "replace"))

    def models(self):
        return self._req("/v1/models", timeout=15)

    def chat(self, model, messages, max_tokens):
        body = {"model": model, "messages": messages, "max_tokens": max_tokens,
                "temperature": 0, "stream": False}
        t0 = time.perf_counter()
        reply = self._req("/v1/chat/completions", body)
        wall = time.perf_counter() - t0
        usage = reply.get("usage") or {}
        tm = reply.get("timings") or {}
        out = {
            "wall_s": wall,
            "prompt_tokens": usage.get("prompt_tokens"),
            "completion_tokens": usage.get("completion_tokens"),
            "cache_n": tm.get("cache_n"),
            "prompt_n": tm.get("prompt_n"),
            "prompt_ms": tm.get("prompt_ms"),
            "prompt_tps": tm.get("prompt_per_second"),
            "predicted_n": tm.get("predicted_n", usage.get("completion_tokens")),
            "predicted_ms": tm.get("predicted_ms"),
            "decode_tps": tm.get("predicted_per_second"),
            "source": "engine" if tm else "wall",
        }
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


def make_report(res):
    m, hw, sw = res["model"], res["hw"], res["sw"]
    L = []
    L.append("# Strata AVX benchmark")
    L.append("")
    L.append("- Date (UTC): %s" % res["date"])
    L.append("- Model: %s (quant %s)" % (m.get("id"), fmt(m.get("quant"))))
    L.append("- Context window (configured): %s" % fmt_context(m.get("context")))
    L.append("- CPU: %s (%s)" % (fmt(hw.get("cpu")), fmt(hw.get("isa"))))
    L.append("- GPU: %s, %s MB, driver %s, CC %s" % (fmt(hw.get("gpu")), fmt(hw.get("vram_mb")),
                                                    fmt(hw.get("driver")), fmt(hw.get("cc"))))
    L.append("- RAM: %s GB, OS: %s" % (fmt(hw.get("ram_gb")), fmt(hw.get("os"))))
    L.append("- Strata %s, engine %s, installer %s" % (fmt(sw.get("strata")), fmt(sw.get("engine")),
                                                       fmt(sw.get("installer"))))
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
    L.append("**Score (ranking key): decode %s t/s at 8k context, prefill %s t/s at 8k.**" % (
        fmt(sc.get("decode_tps_8k")), fmt(sc.get("prefill_tps_8k"))))
    L.append("")
    return "\n".join(L)


def _print_console_report(res, folder, elapsed):
    """Konsolowe podsumowanie wg wymaganego układu i kolorów."""
    m, hw, sw = res["model"], res["hw"], res["sw"]
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    _write_colored_segment(" # Strata AVX Benchmark\n", ATTR_BLACK_WHITE)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    _write_colored_segment(" - Date (UTC): %s\n" % res["date"], FG_YELLOW)
    _write_colored_segment(" - Model: %s (quant %s)\n" % (m.get("id"), fmt(m.get("quant"))), FG_YELLOW)
    _write_colored_segment(" - Context window (configured): %s\n" % fmt_context(m.get("context")), FG_YELLOW)
    _write_colored_segment(" - CPU: %s (%s)\n" % (fmt(hw.get("cpu")), fmt(hw.get("isa"))), FG_YELLOW)
    _write_colored_segment(" - GPU: %s, %s MB, driver %s, CC %s\n" % (
        fmt(hw.get("gpu")), fmt(hw.get("vram_mb")), fmt(hw.get("driver")), fmt(hw.get("cc"))), FG_YELLOW)
    _write_colored_segment(" - RAM: %s GB, OS: %s\n" % (fmt(hw.get("ram_gb")), fmt(hw.get("os"))), FG_YELLOW)
    _write_colored_segment(" - Strata %s, engine %s, installer %s\n" % (
        fmt(sw.get("strata")), fmt(sw.get("engine")), fmt(sw.get("installer"))), FG_YELLOW)
    _write_colored_segment(" - Benchmark %s, mode %s, speeds from the %s clock\n" % (
        BENCH_VERSION, res["mode"], res.get("timing_source")), FG_YELLOW)
    _write_colored_segment("   (decode = generated tokens /  engine decode time)\n", FG_YELLOW)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    # Tabela wg nowego układu (kolumny z jednostkami), cała zielona
    _write_colored_segment(" | Siz | Prom | Prefill    | Pre.   | Decode   | Min-Max    | Warm | Run |\n", FG_GREEN)
    _write_colored_segment(" |-----|------|------------|--------|----------|------------|------|-----|\n", FG_GREEN)
    for label, r in res["results"].items():
        if "skipped" in r:
            _write_colored_segment(" | %s | skipped: %s | | | | | | |\n" % (label, r["skipped"]), FG_GREEN)
            continue
        prefill_cell = ("%s t/s" % fmt(r["prefill_tps"])).ljust(10)
        pre_s_cell = ("%s s" % fmt(r["prefill_s"])).rjust(6)
        decode_cell = ("%s t/s" % fmt(r["decode_tps"])).ljust(8)
        warm_val = fmt(r["warm_prompt_ms"], 0)
        runs_val = str(r["n"])
        warm_cell = (" %s " % warm_val).center(4)
        runs_cell = (" %s " % runs_val).center(3)
        _write_colored_segment(" | %-3s | %4s | %-10s | %s | %-8s | %-10s | %s | %s |\n" % (
            label, fmt(r["prompt_tokens"], 0), prefill_cell, pre_s_cell,
            decode_cell, "%s-%s" % (fmt(r["decode_min"]), fmt(r["decode_max"])),
            warm_cell, runs_cell), FG_GREEN)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    sc = res["score"]
    _write_colored_segment(" Score: decode %s t/s @ 8k, prefill %s t/s @ 8k.  Elapsed: %d s.\n" % (
        fmt(sc.get("decode_tps_8k")), fmt(sc.get("prefill_tps_8k")), elapsed), FG_YELLOW)
    short_dir = os.path.join(os.path.basename(os.path.dirname(folder)), os.path.basename(folder))
    _write_colored_segment(" Saved to: \\%s\n" % short_dir, ATTR_BLACK_GRAY)
    _write_colored_segment("\n", ATTR_BLACK_WHITE)


def main():
    ap = argparse.ArgumentParser(description="Strata AVX benchmark %s" % BENCH_VERSION)
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=8080)
    ap.add_argument("--api-key", default=os.environ.get("STRATA_API_KEY", ""))
    ap.add_argument("--mode", choices=sorted(MODES), default="quick")
    ap.add_argument("--timeout", type=float, default=1800.0, help="per request, seconds")
    ap.add_argument("--out", default=os.path.join(HERE, "benchmark-results"))
    ap.add_argument("--nick", help="name shown in the public results table (default: Anonymous)")
    pub = ap.add_mutually_exclusive_group()
    pub.add_argument("--publish", "--submit", dest="publish", action="store_true", default=None,
                     help="publish the result without asking")
    pub.add_argument("--no-publish", dest="publish", action="store_false", help="keep the result local")
    a = ap.parse_args()

    api = Api(a.host, a.port, a.api_key, a.timeout)
    try:
        info = api.models()
    except Exception as e:
        print("Cannot reach the server at %s (%s). Start the model first." % (api.base, e))
        return 2
    entry = (info.get("data") or [{}])[0]
    model = entry.get("id")
    ctx = entry.get("context_length") or entry.get("max_model_len")
    if not model:
        print("The server lists no model.")
        return 2

    nick, publish = ask_publish(a.nick, a.publish, model, a.mode, ctx, a.out)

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
        results[label] = run_size(api, model, label, target, base, tpw, n_cold, n_warm, samples)
        if "skipped" in results[label]:
            print(" [%s] skipped: %s" % (label, results[label]["skipped"]))
    elapsed = round(time.time() - t_start)

    hj = load_hardware_json()
    hw = detect_hardware()
    hw.update({k: v for k, v in (hj.get("hw") or {}).items() if v is not None})
    sw = dict(hj.get("sw") or {})
    if not sw.get("strata"):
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
    mdl = {"id": model, "quant": None, "context": ctx}
    mdl.update({k: v for k, v in (hj.get("model") or {}).items() if v is not None})
    if ctx:
        mdl["context"] = int(ctx)

    r8 = results.get("8k") or {}
    now = datetime.now(timezone.utc)
    res = {
        "schema": SCHEMA, "bench_version": BENCH_VERSION, "mode": a.mode,
        "date": now.strftime("%Y-%m-%dT%H:%M:%SZ"), "elapsed_s": elapsed,
        "timing_source": samples[0]["source"] if samples else None,
        "script_sha256": hashlib.sha256(open(os.path.abspath(__file__), "rb").read()).hexdigest()[:16],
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
    hist = os.path.join(a.out, "history.csv")
    new = not os.path.exists(hist)
    header = ["date", "model", "mode", "gpu", "cpu", "strata", "decode_tps_8k", "prefill_tps_8k", "id", "context_window"]
    if not new:
        with open(hist, "r", encoding="utf-8") as f:
            old = f.read().splitlines()
        if old and "context_window" not in old[0]:
            old[0] = ",".join(header)
            with open(hist, "w", encoding="utf-8", newline="") as f:
                f.write("\r\n".join(old) + "\r\n")
    with open(hist, "a", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        if new:
            w.writerow(header)
        w.writerow([res["date"], model, a.mode, hw.get("gpu"), hw.get("cpu"), sw.get("strata"),
                    res["score"]["decode_tps_8k"], res["score"]["prefill_tps_8k"], res["id"], mdl.get("context")])

    _print_console_report(res, folder, elapsed)

    if publish:
        submit(res, nick, os.path.join(folder, "submission.json"))
    return 0


def ask_publish(nick, publish, model, mode, ctx, out_dir):
    _paint_entire_screen_black()
    show_banner()
    _set_attr(ATTR_BLACK_WHITE)
    show_info_box(model, mode.capitalize(), ctx, out_dir)

    # pusty wiersz między zieloną ramką a [SENT]
    _write_colored_segment("\n", ATTR_BLACK_WHITE)
    _write_tagline("SENT", "Nick, hardware, software versions, model and speeds.\n",
                   tag_attr=FG_CYAN, text_attr=ATTR_BLACK_WHITE)

    if publish is None:
        publish = False
        _write_bracket(" .. ", "Publish the result on GitHub? [Y/N]: ")
        answer = _read_answer().strip().lower()
        publish = answer in ("y", "yes", "")

    if publish and nick is None:
        _write_tagline("LINK", RESULTS_URL + "\n", tag_attr=FG_BRIGHT, text_attr=ATTR_BLACK_GRAY)
        _write_tagline("NICK", "   Your nick/name [Enter = Anonymous]: ", tag_attr=FG_BRIGHT)
        nick = _read_answer()

    nick = " ".join((nick or "").split())[:32] or "Anonymous"
    return nick, publish


def submit(res, nick, path):
    print("")
    if not res["score"].get("decode_tps_8k") or not res["score"].get("prefill_tps_8k"):
        print("Not published: the 8k test has no complete result.")
        return
    try:
        with urllib.request.urlopen(ENDPOINT_URL, timeout=15) as r:
            url = r.read().decode("utf-8-sig").strip()
        if not url.startswith("https://script.google.com/"):
            raise ValueError("invalid endpoint address")
        body = json.dumps(dict(res, nick=nick)).encode("utf-8")
        req = urllib.request.Request(url, data=body, method="POST",
                                     headers={"Content-Type": "application/json"})
        print("Publishing as %s ..." % nick, flush=True)
        with urllib.request.urlopen(req, timeout=60) as r:
            reply = json.loads(r.read().decode("utf-8"))
        if not reply.get("ok"):
            raise RuntimeError(reply.get("error") or "rejected by the server")
    except Exception as e:
        print("Not published (%s: %s)" % (type(e).__name__, e))
        print("The result is saved in: %s" % path)
        return
    print("Published: %s" % RESULTS_URL)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print("\nInterrupted.")
        sys.exit(130)