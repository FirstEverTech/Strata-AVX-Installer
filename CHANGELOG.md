# Changelog

All notable changes of the Strata AVX Installer. Versions are `year.month.build`.

## [2027.01.0010] - 2027-01-02

### Fixed
- **Qwen4 of Strata 0.2.47 - 0.2.49 did not start on a CPU without AVX2** (`strata.exe` ended at once with exit code `0xC000001D`, "the engine exited before it was ready", nothing in the engine log). Strata 0.2.46 is not affected. Strata 0.2.47 added a 256-entry lookup table (`Mxfp4E8m0Lut`, `engine\src\quant\x86\dot_avx2.cpp`) that is filled by a dynamic initializer. The file is compiled with AVX2 enabled, so the compiler vectorizes the fill loop with AVX2 instructions, and they run before `main()`, ahead of any CPU check.
- The installer now makes that table, and the similar `Ue4m3Table` of `engine\src\quant\internal.hpp`, `constexpr` in the cloned sources before the engine is compiled: the tables become data in the program file and no initializer runs at start. The values are identical to what the initializers produced (checked bit by bit for all 256 entries of each table).

### Added
- Screen 6/7 prints a `Source patch` line: patched / already patched / not needed. A release that has no such table (0.2.46 and older) or has it already `constexpr` is left alone. The original files are saved in `<build folder>\install-logs\source-patch-backup`. When the code of a release has another form than expected, the installer warns and builds without the patch.
- `avx-build.json` carries `"patch": "avx2-lut-1"` for an engine built from patched sources. An engine built earlier from unpatched sources (no such entry) is rebuilt without `-Rebuild`.
- Only the q4_lite (Qwen4) engine is patched; the NemoChonk, Muse Glimmer and DeepSeek engines are built as before.

## [2026.12.0009]

- Experimental: `-Model deepseek` installs DeepSeek-V4.1-Flash-1214 (ISTA-DASLab GSQ-RCO IQ1_S) on the strata-dsv41 engine of Strata v0.2.46 (NVIDIA only; 12 GB+ VRAM; about 223.5 GB of downloads). DSpark drafting is off on PCs with less than 64 GB of RAM.
- Tool calls: fixed the message without "name" after the tool-use limit (Strata 0.2.45 and newer).

## [2026.12.0008]

- Muse Glimmer: fixed "tool message has no name and no matching tool_call_id" after a tool call in the web chat (patch of the cloned Strata server).
- Muse Glimmer: suffix speculation is off (`--suffix 0`), so the benchmark shows the chat speed.
- Tray: new "Run LLM IQ Test" (`src/strata-iq-test.ps1`); the benchmark and the IQ test are in their own menu group.
- Muse Glimmer is now listed as Meta Muse Glimmer 1.5.

## [2026.12.0007]

- Experimental: `-Model glimmer` installs Muse Glimmer 1.5 30B (ISTA-DASLab GSQ-RCO IQ3_XXS) on the strata-glimmer engine of Strata v0.2.44 (NVIDIA only).
- NemoChonk is now listed as Mistral 5 Nano (NemoChonk) 95B.

## [2026.12.0006]

- NemoChonk: AVX1 CPU expert kernel for GGUF IQ quants (it was scalar); the engine is rebuilt once.

## [2026.12.0005]

- Experimental: `-Model nemochonk` compiles the ncx engine of Strata v0.2.42 on this PC and installs NemoChonk-Nano-95B-A7B GSQ-RCO IQ2_XXS (NVIDIA only) with picture input and a tray entry; it can be picked from the model list or from `models\_other`. `-Update` rebuilds every installed engine with the same Strata release and keeps the NemoChonk context, port and tray switches.
- Tray: Qwen models get the Qwen icon, NemoChonk the Mistral icon.

## [2026.12.0004] - 2026-12-21

### Added
- **Choice of the Strata version** on screen 4/7 (now "STRATA VERSION AND CONTEXT WINDOW"): **[1]** latest release (default), **[2]** the latest version ensuring high performance, **[3]** a specific version (type the number, e.g. `0.2.34`).
- The choice is saved in `<Root>\Strata-data\installer-settings.json` and reused by `-Update` (tray "Update Strata AVX"). A pinned version stays; the other components (CUDA / ROCm, Python packages, tray, benchmark) are still updated.
- `-StrataVersion` accepts `latest`, `performance` or a version number. Given on the command line it overrides the saved choice and replaces it. A tag that does not exist is reported together with the newest tags.
- A version typed in [3] or given with `-StrataVersion` must be a real release: a malformed number, a version older than the oldest one in `strata-performance.md` and a version that does not exist are rejected (the question is repeated).
- New database `data/strata-performance.md` ("Strata Performance Chart"): Decode 8k and Prefill 8k of the built-in benchmark per Strata version (Qwen4 35B A3B IQ4_XS, 128K context), with the engine version, the driver version and the GPU runtime (CUDA or ROCm). Performance check: a version needs at least **95%** of the best Decode 8k in the chart (for the GPU backend of the PC). Option [1] prints `[PERFORMANCE] High / Not tested / Low (n% of the top result)` for the latest release (green / yellow / red). Option [2] picks the **newest** version that reaches 95%; versions marked `?` are not considered; with no matching result the latest release is used.

- **Tray update check.** When the tray starts (also from "Startup with Windows") and then every 6 hours, it checks in the background whether a newer installer is published (`src/strata-avx-installer.ver`) and, in the "latest" Strata mode, whether a newer Strata release tag exists. The menu entry then reads **Update Strata AVX (Update Available)**; the tooltip names what is new. A failed check (for example the network is not ready after logon) is repeated after 5 minutes. A pinned Strata version and the high-performance mode do not count a newer Strata release as an update. With a newer installer the entry opens its release page, because `-Update` keeps the installed installer. The tray script is generated by the installer, so the check is active after the next installer run.

### Changed
- Screen 2/7: the "AVX build" warning no longer states that AVX is slower than AVX2 as a fact; it says that AVX instead of AVX2 instructions may lower performance and that this has not been confirmed.
- The "Previous version(s)" list after `-Update` has a blank line under the heading and the paths are indented like the other lines.
- Errors are printed as `[ERROR]` aligned with `[PASS]` / `[FAIL]`; a failing step no longer prints a second `ERROR:` line.
- The failure hint is wrapped and indented; it shows the real `install-logs` folder of the failed build.

### Fixed
- `Write-Log` wrote its entries into the step log (for example `trunk-<model>.log`) when called from `Invoke-Tool`.
- The `-Quiet` relaunch passed default parameter values as if they were given (a default `-Context` then applied to all models, a default `-StrataVersion` replaced the saved choice).
- The elevation restart passes `-StrataVersion` only when it was given.

## [2026.12.0003]

- AMD Radeon (ROCm / HIP) support for the cards Strata supports officially (wave32: RDNA2 and newer).
- Screen 2/7 (under the install folder overview) asks whether to create a "Strata AVX Files" desktop shortcut to Strata-data\files (Y/N, one key, no Enter; -Yes / -Auto create it, -Update refreshes it only if it exists, -NoShortcuts skips it).
- The engine is compiled on this PC with STRATA_ENABLE_HIP=ON, STRATA_GEOMETRY=q4_lite and STRATA_ISA_FLOOR=avx (no STRATA_PORTABLE: it excludes the ISA floor), so it runs on a CPU without AVX2. Nothing here has been run on a real AMD card by the installer's author yet.
- Screen 2/7 detects the GPU: NVIDIA first (as before), else an AMD Radeon (Win32_VideoController, PCI device table and name rules of Strata v0.2.34). New parameters: -Backend Auto|Cuda|Hip and -AmdArch gfxNNNN (forces the architecture when the card is not recognised).
- Validated / community / unvalidated architectures are reported as Strata's hip_backend.cmake lists them. Vega / GCN (gfx906, gfx90c; wave64) is refused with an explanation: Strata's Windows HIP backend is wave32 only.
- No CUDA Toolkit is needed: ROCm (compiler, HIP runtime, rocBLAS) is installed from AMD's TheRock Python wheels into Strata-data\rocm-win-<gfx> (several GB, shared by all builds of that card); version and index are read from the cloned terminal\tools\hip\build_windows.bat.
- The build folder is Strata-<version>-avx-hip-<gfx>; the run config gets "backend": "hip" and the ROCm bin folder in lib_dirs; hardware.json carries the GPU name for the benchmark. -SelfTest lists the AMD adapters and their architecture. strata-device --list-devices is run after the build (non-fatal check).

## [2026.12.0002]

- Models kept in models\_other and a failure hint with the log paths.
- New Get-OtherModels: scans <Root>\Strata-data\models\_other\<model-id>\ for GGUF files (shard 1 / shard 2 / PLE / ngram / mmproj, quant from the file name) and lists the folders that are not installed yet.
- Screen 3/7 gains [O] scan _other; -Model also accepts "other". Number ranges (e.g. 1-8) can be typed at the model prompt. GGUF files placed loose in _other are grouped by their shard prefix (-0000N-of-) next to the _other\<model-id>\ folders.
- The [O] list also shows the models that are already installed (information only); the model title puts the quantization in brackets, like the database titles.
- -Update re-processes the models from _other next to the installed ones.
- Local (_other) models: every file is verified, the mmproj is taken from the model folder, hard-linked from models\_shared, or downloaded into _shared (resumable); the trunk view and the expert pack are then built like for any other model.
- Failed installs print likely causes and the log locations (Show-InstallFailureHint).
- Warning when the chosen Strata version is older than 0.2.29 (the GSQ-RCO IQ3_XXS quant needs Strata >= 0.2.29).
- Legacy GPU support: NVIDIA Pascal (sm_60/61) and Volta (sm_70).
- Screen 2/7 no longer refuses a GPU below sm_75: a Pascal or Volta card is accepted as a legacy GPU with a warning (the experimental, community-tested upstream path, STRATA_EXPERIMENTAL_SM60); only cards below sm_52 (Maxwell) are still refused.
- Screen 5/7: a legacy GPU is built with the newest installed CUDA 12.x toolkit (CUDA 13 dropped sm_60/sm_70, so CUDA 13 cannot build these cards). When no CUDA 12.x is installed the script explains where to get one (winget only offers CUDA 13); -CudaVersion on a legacy GPU must be a 12.x version.
- Screen 6/7: the engine configure of a legacy GPU gains -DSTRATA_EXPERIMENTAL_SM60=ON; STRATA_ISA_FLOOR=avx stays, so an AVX-only CPU plus a Pascal/Volta card builds and runs (the build folder is separate, Strata-<version>-avx-cuda-12.x, and coexists with an RTX build).
- Driver: warning when the driver predates CUDA 12 (Pascal/Volta are supported up to driver branch R580, the last one for these cards).
- The picture reader package is taken from the cuda12 release assets on a legacy GPU.
- -SelfTest reports the compute capability and marks a legacy GPU; Show-InstallFailureHint mentions the legacy GPU path and prints the real step-log folder (<build folder>\install-logs) under the chosen install folder.
- mmproj / PLE files in a subfolder of a model (e.g. _other\<id>\sub\) are recognised: roles are matched by file name and -Update scans recursively.
- Sizes are formatted and parsed culture-independent (a pl-PL PC no longer reads "32,0 GB" as 320 GB); "xxx MB" is no longer read as GB.
- Tray: the benchmark menu label shows the version read from strata_benchmark.py (passed through tray.json as benchVersion).
- Tray: [IMAGES], [WEB] and [FILES] are clickable toggles: they turn the feature off or on for all models (the parts are parked in the run config; a running model is closed and started again with the new settings).
- Self test, watchdog, tray improvements and install polish:
- -SelfTest: checks the CPU (AVX), the NVIDIA driver, the CUDA toolkits, the disk space and the install folder, saves a report to the desktop and exits; nothing is installed or changed.
- The launcher restarts the server automatically after an unexpected stop (up to 3 starts) and shows a WATCHDOG note.
- Tray: the [MODEL] tag is clickable and opens the model's Hugging Face page (the link from the Model column of the database; models outside the list open an HF search by the model id). The tray fills in missing links on its own at startup, so models installed by older versions also get their page;
- Tray: the menu header is three lines: "Strata AVX Installer v<tool>" (bold), "Based on Strata v<x> - Engine v<y>" (click opens the Strata release) and "GGUF LLMs Database: <date>" (click opens the database in the repository).
- Tray: new [MONITOR] tag shows the CPU / MEM / VRAM use in percent (e.g. "CPU 3% | MEM 74% | VRAM 90%"); its dot takes the color of the busiest value (< 50 % green, < 80 % amber, >= 80 % red); click opens the Task Manager.
- Tray: new [SPEED] tag shows the engine speed as "Dec: x t/s | Pre: y t/s"; its dot is green from 100 t/s decode, amber from 50 t/s, red below that (white when no model is loaded); a click opens the Strata monitor page.
- Kept models of the previous tray manifest are re-pointed to the new build folder, so they survive the deletion of the previous one during -Update.
- After every model a smoke test verifies that all paths in the run config exist.
- Unfinished downloads (.part files) in the shared folder can be deleted on request.
- Warning when a context above 768K is chosen on a PC with less than 48 GB of RAM.

## [2026.12.0001]

- First release.
- Model database loaded from data/gguf-llms-latest.md (add models without updating the script).
- Universal Intel style screens, self-hash verification and credits screen.
- Launcher rewritten as launch.ps1 with colour-coded status output.
- -Debug handled via the common parameter (DebugPreference), fixing the "parameter defined multiple times" error from a duplicate switch.
- Existing model files that differ from the current Hugging Face file (Strata pins an older revision) are kept with a warning instead of aborting.
- Models whose list entry has no picture file get the default mmproj-BF16.gguf (vision works with the current database).
- A file already on disk with the same SHA-256 under another name (shard 2 of another quant) is linked instead of downloaded again.
- Notification-area (tray) menu with the Strata icon: start/stop a model (a running one is closed first), live status (model, chat, API, context, images, web, files), benchmark, Startup with Windows. Skip it with -NoTray. strata_benchmark.py is copied to the files folder.
- Picture reader: the engine package is taken from the release assets (newest cuda13 build), with the engines_from release as fallback; earlier build folders are reused.
- Update: tray gains "Based on Strata vX" (opens the matching release), "Configure Strata AVX", "Trending LLMs on Hugging Face" and "Remove installed models..." (deletes model, pack, config, log and shortcut). The benchmark script is downloaded from data/strata_benchmark.py (the built-in copy is the offline fallback) so it can be updated in the repository. hardware.json (Strata version + model) is written for the benchmark; the benchmark itself falls back to the version in the build folder name. Models without their own logo use hugging-face.ico. -Model also accepts a Hugging Face URL (custom model).
- Update: tray gains "Update Strata AVX" (parameter -Update): reinstalls into the same folder with the installed models and the newest Strata release, without prompts; at the end it asks whether to delete the previous build folder(s).
- Fixed the missing Hugging Face icon (the file in the repository is hugging-face.ico) and the clipped buttons of the "Remove installed models" window.
- Model list: author and date moved to the title line.
- v2026.12.0001: tray [CONTEXT] shows the size as 128K/256K/... and opens a chooser (64K ... 1M or a custom value) with RAM recommendations; the choice sets the context of ALL models (a running model is closed and reloaded). -Context given on the command line now applies to every installed model and survives the elevation restart. The installer's model list marks installed models green. Tray model entries carry a tag: database models keep their list number [1], [2], ... (smallest on top), models installed outside the list get the first free letter [A], [B], ... in install order.
- The installer asks for the context size (Enter = current value, 128K on a new install). Cleaner model list. "Based on Strata" shows the Strata version again. The benchmark (1.0.3) reports the configured context window.
- The context window has its own screen (7 screens in total); cleaner model list header.
- Screen 2 shows the free space after the install folder is chosen; screen 3 checks the space for the chosen models (asks again when it does not fit), has no 5 s pause except after [R], no longer accepts an empty answer, and offers [S] to prepare Strata AVX without models. Screen 4 ends with READY FOR INSTALLATION. "Strata AVX Tray" shortcut on the desktop. About / Support: sorted list, Buy Me a Coffee preselected.
