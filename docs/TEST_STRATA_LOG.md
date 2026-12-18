# Live Test Log — Strata 0.2.33 (AVX)

- **Engine:** Strata 0.2.33 (built via Strata AVX Installer)
- **Model:** Qwen4-35B-A3B (`UD-IQ4_XS`)
- **Hardware:** Intel Xeon E5-1680 v2 (AVX, no AVX2) + NVIDIA RTX 4070 Ti + 32 GB DDR3
- **Test date:** 17 December 2026
- **Notes:** Transcript as recorded (a stray `[cite: N]` marker at the end of the file was removed). *Thought* = reasoning phase shown by the UI. The Strata UI reports only token count and tok/s per answer: no TTFT, prefill or total time.

---

## Prompt 1: Greeting

**User:**
> Hi!

**Thought:** `0.3 s`
> The user is just saying "hi." Respond in a friendly way.

**Assistant:**
> Hi there! 👋 How can I help you today? Whether it's working with files, exploring a project, or anything else — just let me know!

**Metrics:** `48 tokens · 70.6 tok/s`

---

## Prompt 2: Python Directory Scanner Script

**User:**
> Write a complete Python script (standard library only) that:
> 1. Recursively scans a given directory.
> 2. Counts the total number of files, calculates their total size in MB, and groups file counts by extension.
> 3. Prints a clean summary report in the console (top 10 most common extensions and top 5 largest files).
> 4. Handles PermissionError gracefully without crashing.
> Include brief code comments and a short usage example.

**Thought:** `1.6 s`
> The user is asking for a script. I could just write it directly inside the chat. Should I also write it to a file? The request is to "write a complete Python script." I can provide it inline and optionally save it. The allowed directories are probably not important. I'll just provide the code in the reply. For convenience, I could also save it to a file. Since I don't know which directories are allowed, the simplest thing is to answer with code. Maybe I'll first check the allowed directories and suggest saving. Anyway, I'll present the script within the reply, with usage examples included.

**Assistant:**

Here's a complete, standard-library-only script:

```python
#!/usr/bin/env python3
"""
Directory statistics scanner.

Recursively scans a directory, summarizes file counts, total size,
extension distribution, and largest files. Skips unreadable entries
(PermissionError, broken symlinks, etc.) without crashing.

Usage:
    python dir_stats.py /path/to/directory
    python dir_stats.py .          # scan current directory
"""

import os
import sys
from collections import Counter


def scan_directory(root):
    """Walk `root` recursively and collect file statistics.

    Returns:
        tuple: (total_files, total_size_bytes, Counter of extensions,
                list of (path, size) for all files)
    """
    total_files = 0
    total_size = 0
    ext_counts = Counter()
    all_files = []  # (full_path, size_bytes)

    # os.walk yields (dirpath, dirnames, filenames) per directory.
    # onerror lets us handle unreadable directories gracefully.
    def on_error(err):
        # err is a PermissionError (or OSError subclass); just report it.
        print(f"[warn] Skipping: {err.filename} ({err.strerror})",
              file=sys.stderr)

    for dirpath, dirnames, filenames in os.walk(root, onerror=on_error):
        for name in filenames:
            path = os.path.join(dirpath, name)
            try:
                size = os.path.getsize(path)
            except (PermissionError, OSError):
                # File vanished or we can't stat it — skip silently-ish.
                continue

            total_files += 1
            total_size += size
            all_files.append((path, size))

            # Normalize extension: ".PY" -> ".py", files with no ext -> "(none)"
            ext = os.path.splitext(name)[1].lower() or "(none)"
            ext_counts[ext] += 1

    return total_files, total_size, ext_counts, all_files


def print_report(root, total_files, total_size, ext_counts, all_files):
    """Print a clean, human-readable summary to the console."""
    mb = total_size / (1024 * 1024)

    print("=" * 52)
    print(f"Directory report: {os.path.abspath(root)}")
    print("=" * 52)
    print(f"Total files : {total_files:,}")
    print(f"Total size  : {mb:,.2f} MB")
    print(f"Unique exts : {len(ext_counts)}")

    # --- Top 10 most common extensions ---
    print("\nTop 10 file extensions:")
    print(f"  {'Extension':<12} {'Count':>10}  {'% of files':>10}")
    for ext, count in ext_counts.most_common(10):
        pct = 100.0 * count / total_files if total_files else 0.0
        print(f"  {ext:<12} {count:>10,}  {pct:>9.1f}%")

    # --- Top 5 largest files ---
    print("\nTop 5 largest files:")
    top5 = sorted(all_files, key=lambda t: t[1], reverse=True)[:5]
    if not top5:
        print("  (no files found)")
    for path, size in top5:
        print(f"  {size / (1024 * 1024):>10.2f} MB  {path}")
    print("=" * 52)


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <directory>", file=sys.stderr)
        sys.exit(1)

    root = sys.argv[1]
    if not os.path.isdir(root):
        print(f"Error: '{root}' is not a valid directory.", file=sys.stderr)
        sys.exit(1)

    total_files, total_size, ext_counts, all_files = scan_directory(root)
    print_report(root, total_files, total_size, ext_counts, all_files)


if __name__ == "__main__":
    main()
```

Usage example:

```bash
$ python dir_stats.py ~/Projects/myapp

====================================================
Directory report: /home/user/Projects/myapp
====================================================
Total files : 1,243
Total size  : 87.42 MB
Unique exts : 24

Top 10 file extensions:
  Extension         Count  % of files
  .py                412       33.1%
  .md                201       16.2%
  .png               155       12.5%
  .json               98        7.9%
  ...

Top 5 largest files:
      42.10 MB  /home/user/Projects/myapp/data/model.bin
      12.55 MB  /home/user/Projects/myapp/assets/logo.png
       ...
====================================================
```

Key design points:

- `os.walk` with `onerror` — unreadable directories trigger the error handler, print a warning to `stderr`, and the walk continues (no crash).
- Per-file `try/except` — handles `PermissionError`/`OSError` from `os.path.getsize` (e.g., a file was deleted mid-scan or is locked), skipping it gracefully.
- `collections.Counter` — efficient extension tallying; `most_common(10)` gives the top 10 for free.
- Extension normalization — extensions are lowercased, and files with no extension are grouped as `(none)`.

Want me to save this to a file, or extend it (e.g., add JSON output, a `--depth` limit, or a progress indicator)?

**Metrics:** `1,461 tokens · 63.2 tok/s`

---

## Prompt 3: Weekend Migration Plan (Win10 -> Win11 + M365)

**User:**
> Create a weekend migration plan to move a small office (15 users, Windows 10, local file server) to Windows 11 and Microsoft 365. Split the plan into 4 phases: - Friday afternoon (preparation) - Saturday (migration) - Sunday (testing and verification) - Monday morning (user support) For each phase, list 3 specific tasks, an estimated duration, one main risk, and how to mitigate it. Present the answer as a clean Markdown table.

**Thought:** `0.8 s`
> The user is asking for a weekend migration plan in a clean Markdown table format. 4 phases, and for each phase: 3 tasks, required time, 1 main risk, mitigation measures. I just need to answer directly.

**Assistant:**

### Weekend Migration Plan: Windows 10 → Windows 11 + Microsoft 365
*Scope: 15 users · Local file server → SharePoint/OneDrive · Weekend window: Fri PM – Mon AM*

#### Phase Overview

| Phase | Duration | Focus |
|---|---|---|
| 1. Friday afternoon — Preparation | ~4 hrs (13:00–17:00) | Prep & backup |
| 2. Saturday — Migration | ~8 hrs (08:00–16:00) | OS upgrade + M365 setup |
| 3. Sunday — Testing & Verification | ~5 hrs (09:00–14:00) | QA & sign-off |
| 4. Monday morning — User Support | ~3 hrs (08:00–11:00) | Help desk & stabilization |

#### Detailed Plan

| Phase | 3 Specific Tasks | Est. Duration | Main Risk | Mitigation |
|---|---|---|---|---|
| Friday afternoon<br>(Preparation) | 1. Run a full backup of the file server + verify restore of 2–3 sample folders<br>2. Check Windows 11 compatibility (TPM 2.0, CPU) and pre-download the Windows 11 ISO / Intune setup for all 15 PCs<br>3. Create M365 tenant accounts, licenses (E3/Business Standard), and set up migration staging in SharePoint/OneDrive | 4 hrs | Backup failure discovered too late — the file server backup is incomplete or corrupt | Test the restore immediately after backup; keep a second copy on external/NAS media; freeze all file changes at 17:00 Friday |
| Saturday<br>(Migration) | 1. Upgrade each PC to Windows 11 in batches of 5 (pilot 2 IT machines first, then rollout)<br>2. Join PCs to the M365 tenant, sign users in, install Office from the portal<br>3. Migrate file server data to SharePoint/OneDrive using the迁移 tool (e.g., ShareGate or OneDrive migration center), keeping folder structure intact | 8 hrs | Windows 11 upgrade failure or blue screen on user machines — data loss or unusable PC | Pilot on 2 non-critical machines first; create a recovery USB image per model before upgrading; keep the old Windows partition (Windows.old) for 30 days as rollback |
| Sunday<br>(Testing & Verification) | 1. Verify all migrated files: spot-check 10% of folders + confirm file counts/checksums against the backup manifest<br>2. Test core workflows per user: Outlook send/receive, Teams, OneDrive sync, printing, and shared folder access<br>3. Fix outstanding issues and have each of the 15 users confirm sign-off (short checklist or email confirmation) | 5 hrs | Files not fully migrated or sync conflicts corrupt documents — silent data gaps | Compare file counts/sizes between source and SharePoint before deleting anything; do NOT decommission the file server until Sunday sign-off is complete |
| Monday morning<br>(User Support) | 1. Staff a 3-hour on-site/remote help desk (08:00–11:00) for logon, sync, and Outlook issues<br>2. Re-map any remaining drive-letter shortcuts and update group policies/login scripts<br>3. Send all users a short "what changed" summary + post issues channel for the following week | 3 hrs | Unexpected user issues at Monday peak — lost productivity when everyone starts work at once | Stagger support availability (stay reachable until 12:00); keep the file server online (read-only) as a fallback for the first week; prepare a one-page quick-reference guide Friday |

#### Key Success Factors

- Never delete the old file server on the weekend — keep it read-only as a rollback path until at least Tuesday.
- Batch the upgrades (5 at a time) so a single failed machine never blocks the whole migration.
- Pilot before you roll — 2 IT machines on Saturday morning catch 90% of driver/compatibility problems early.
- Backup = verified restore — an untested backup is just hope.

Want me to turn this into a printable checklist, or add a detailed hour-by-hour schedule for Saturday?

**Metrics:** `1,020 tokens · 77.9 tok/s`
