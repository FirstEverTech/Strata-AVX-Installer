#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Strata AVX benchmark 1.1.0 (2026-12-16)

Measures prefill and decode speed (tokens/s) of the model that is currently
served by a running Strata server (OpenAI-compatible API, default port 8080).
Standard library only. Speeds come from the engine's own clock (`timings` in
the non-streaming reply), not from network timing.

Phases per context size (1k / 8k / 32k tokens):
  (a discarded warm-up request runs first)
  cold  - prompt starts with a random nonce, so no prefix is cached;
          gives prefill t/s and decode t/s at that context depth
  warm  - the same prompt again; gives decode t/s with a warm cache and the
          prompt processing time that remains (cache_n shows what was reused)

Usage (from a terminal, with the model already running):
  <build>\\terminal\\.venv\\Scripts\\python.exe strata_benchmark.py
  ... strata_benchmark.py --mode full
  ... strata_benchmark.py --nick John --publish
  ... strata_benchmark.py --no-publish

Output (next to this script): benchmark-results\\<stamp>\\
  report.md, results.json, samples.csv, submission.json
and one line appended to benchmark-results\\history.csv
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
# one line: the .../exec URL of the Apps Script web app that adds results to the issue
ENDPOINT_URL = "https://raw.githubusercontent.com/%s/main/data/strata-benchmark-endpoint.txt" % REPO
RESULTS_URL = "https://github.com/%s/issues/1" % REPO
HERE = os.path.dirname(os.path.abspath(__file__))

SIZES = {"1k": 1024, "8k": 8192, "32k": 32768}
MODES = {
    # sizes, cold runs, warm runs
    "quick": (["1k", "8k"], 2, 2),
    "full": (["1k", "8k", "32k"], 3, 3),
}
GEN_TOKENS = 96          # requested output length per run
MIN_DECODED = 32         # runs that produce fewer tokens are flagged and ignored for decode stats
TASK = "Write a long, detailed essay about the history of computing."

_VOCAB = ("system memory kernel buffer thread socket process register cache "
          "latency bandwidth compiler pointer vector matrix tensor layer token "
          "context window server client request response schema module driver "
          "packet stream queue signal clock cycle branch fetch decode issue "
          "retire block page table index hash tree graph node edge path route "
          "field record column row query plan scan join merge sort split").split()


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
            out["decode_tps"] = out["completion_tokens"] / wall   # fallback, includes prefill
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
    """Tokens per filler word, measured on this model's tokenizer."""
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
            # IsProcessorFeaturePresent: 39 = AVX, 40 = AVX2, 41 = AVX-512F (constants from memory)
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
    """hardware.json written by the installer: {"hw": {...}, "sw": {...}, "model": {...}}."""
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


def run_size(api, model, label, target, base, tpw, n_cold, n_warm, samples):
    """Returns the per-size summary dict, or {"skipped": reason}."""
    words = int((target - base) / tpw)
    runs = []

    def record(kind, i, r):
        ok = (r["predicted_n"] or 0) >= MIN_DECODED
        row = dict(r, size=label, kind=kind, index=i, ok=ok)
        samples.append(row)
        runs.append(row)
        print("  [%s %s %d] prompt %s t (cache %s), prefill %s t/s, decode %s t/s%s" % (
            label, kind, i, r["prompt_tokens"], r["cache_n"],
            "-" if r["prompt_tps"] is None else "%.1f" % r["prompt_tps"],
            "-" if r["decode_tps"] is None else "%.1f" % r["decode_tps"],
            "" if ok else "  (too few tokens, ignored)"), flush=True)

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
    print("Strata AVX benchmark %s, mode %s" % (BENCH_VERSION, a.mode))
    print("Model: %s, context: %s" % (model, ctx))

    nick, publish = ask_publish(a.nick, a.publish)

    sizes, n_cold, n_warm = MODES[a.mode]
    try:
        print("Warm-up and calibration ...", flush=True)
        api.chat(model, [{"role": "user", "content": "Hi"}], 8)
        base, tpw = calibrate(api, model)
    except Exception as e:
        print("Failed: %s" % e)
        return 2

    # Discarded full-size warm-up: the first long request after a start is slower (decode ~64 vs ~115 t/s seen on 1.0.0)
    try:
        print("Warm-up (discarded) ...", flush=True)
        api.chat(model, build_messages(new_nonce(), int((SIZES["1k"] - base) / tpw)), GEN_TOKENS)
    except Exception as e:
        print("Warm-up failed: %s" % e)
        return 2

    samples, results = [], {}
    t_start = time.time()
    for label in sizes:
        target = SIZES[label]
        if ctx and target + GEN_TOKENS + 64 > int(ctx):
            results[label] = {"skipped": "context %s is too small" % ctx}
            print("  [%s] skipped: context %s is too small" % (label, ctx))
            continue
        results[label] = run_size(api, model, label, target, base, tpw, n_cold, n_warm, samples)
        if "skipped" in results[label]:
            print("  [%s] skipped: %s" % (label, results[label]["skipped"]))
    elapsed = round(time.time() - t_start)

    # metadata: hardware.json (installer) overrides auto-detection
    hj = load_hardware_json()
    hw = detect_hardware()
    hw.update({k: v for k, v in (hj.get("hw") or {}).items() if v is not None})
    sw = dict(hj.get("sw") or {})
    if not sw.get("strata"):
        # fallback: take the Strata version from the build folder name
        # (C:\AI\Strata-<version>-avx-cuda-<cuda>) that sits next to the data folder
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
        mdl["context"] = int(ctx)  # what the server runs with now; hardware.json can be out of date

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

    print("")
    print(make_report(res))
    print("Elapsed: %d s. Saved to: %s" % (elapsed, folder))

    if publish:
        submit(res, nick, os.path.join(folder, "submission.json"))
    return 0


def ask_publish(nick, publish):
    """Both questions are asked before the test starts, so it can run unattended."""
    interactive = sys.stdin is not None and sys.stdin.isatty()
    if publish is None:
        publish = False
        if interactive:
            print("")
            print("The result can be added to the public list: %s" % RESULTS_URL)
            print("Sent: nick, hardware, software versions, model and speeds.")
            try:
                publish = input("Publish the result on GitHub? [Y/n]: ").strip().lower() not in ("n", "no")
            except EOFError:
                publish = False
    if publish and nick is None and interactive:
        try:
            nick = input("Nick / name [Enter = Anonymous]: ")
        except EOFError:
            nick = None
    nick = " ".join((nick or "").split())[:32] or "Anonymous"
    print("")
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
