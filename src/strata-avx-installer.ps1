<#PSScriptInfo
.VERSION 2026.12.0009
.GUID c7a91f52-3d6e-4f8a-9b2c-51e0d8a4f613
.NAME Strata-AVX-Installer
.AUTHOR Marcin Grygiel
.COMPANYNAME FirstEver.tech
.COPYRIGHT (c) 2025-2026 Marcin Grygiel / FirstEver.tech. All rights reserved.
.TAGS Strata AVX Qwen GGUF CUDA LLM LocalAI Installer
.LICENSEURI https://github.com/FirstEverTech/Strata-AVX-Installer/blob/main/LICENSE
.PROJECTURI https://github.com/FirstEverTech/Strata-AVX-Installer
.ICONURI https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/icon.png
.EXTERNALMODULEDEPENDENCIES
.REQUIREDSCRIPTS
.EXTERNALSCRIPTDEPENDENCIES
.RELEASENOTES
v2026.12.0009
- Experimental: -Model deepseek installs DeepSeek-V4.1-Flash-1214 (ISTA-DASLab GSQ-RCO IQ1_S) on the
  strata-dsv41 engine of Strata v0.2.46 (NVIDIA only; 12 GB+ VRAM; about 223.5 GB of downloads).
  DSpark drafting is off on PCs with less than 64 GB of RAM.
- Tool calls: fixed the message without "name" after the tool-use limit (Strata 0.2.45 and newer).
v2026.12.0008
- Muse Glimmer: fixed "tool message has no name and no matching tool_call_id" after a tool call in
  the web chat (patch of the cloned Strata server).
- Muse Glimmer: suffix speculation is off (--suffix 0), so the benchmark shows the chat speed.
- Tray: new "Run LLM IQ Test" (src/strata-iq-test.ps1); benchmark and IQ test in their own menu group.
- Muse Glimmer is now listed as Meta Muse Glimmer 1.5.
v2026.12.0007
- Experimental: -Model glimmer installs Muse Glimmer 1.5 30B (ISTA-DASLab GSQ-RCO IQ3_XXS) on the
  strata-glimmer engine of Strata v0.2.44 (NVIDIA only).
- NemoChonk is now listed as Mistral 5 Nano (NemoChonk) 95B.
v2026.12.0006
- NemoChonk: AVX1 CPU expert kernel for GGUF IQ quants (was scalar); the engine is rebuilt once.
v2026.12.0005
- Experimental: -Model nemochonk compiles the ncx engine of Strata v0.2.42 on this PC and installs
  NemoChonk-Nano-95B-A7B GSQ-RCO IQ2_XXS (NVIDIA only) with picture input and a tray entry; it can
  be picked from the model list or from models\_other. -Update rebuilds every installed engine with
  the same Strata release and keeps the NemoChonk context, port and tray switches.
- Tray: Qwen models get the Qwen icon, NemoChonk the Mistral icon.
v2026.12.0004
- Strata version choice (screen 4/7): latest (default), latest high-performance, or a specific version.
  Saved in <Root>\Strata-data\installer-settings.json and reused by -Update.
- -StrataVersion accepts latest, performance or a version number and replaces the saved choice.
  Only existing releases not older than the oldest one in the performance chart are accepted.
- New data/strata-performance.md: high performance means at least 95% of the best Decode 8k for the GPU backend.
- Tray: update check at start and every 6 hours.
- AVX vs AVX2 performance warning reworded; layout improvements.
- Fixed: Write-Log writing into step logs; -Quiet relaunch treating defaults as given parameters;
  -StrataVersion passed on elevation only when given.
v2026.12.0003
- AMD Radeon (ROCm/HIP) support for wave32 cards (RDNA2+); not yet tested on a real AMD card by the author.
  New parameters: -Backend and -AmdArch. No CUDA Toolkit needed.
- Optional "Strata AVX Files" desktop shortcut.
v2026.12.0002
- Local models from models\_other; legacy NVIDIA Pascal/Volta support (CUDA 12.x).
- -SelfTest, launcher watchdog, new tray tags and toggles, locale-independent size parsing.
v2026.12.0001
- First release.

Releases: https://github.com/FirstEverTech/Strata-AVX-Installer/releases
#>

<#
.SYNOPSIS
    Builds Strata (https://github.com/Niko1221/Strata, MIT) for CPUs with AVX but without AVX2
    and sets up GGUF models from a remotely updated database (Qwen4-35B-A3B and more).

.DESCRIPTION
    Screen 1/7: Initialization, security checks (Windows, GitHub, script self-hash, updater version).
    Screen 2/7: Hardware check (GPU, RAM, CPU, PCIe) and install folder.
    Screen 3/7: Model selection - the list is downloaded from
                https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/data/gguf-llms-latest.md
    Screen 4/7: Strata version (latest / high performance / specific), context window and start confirmation.
    Screen 5/7: Tools (Git, Python, Visual Studio Build Tools, CUDA Toolkit; installed with winget).
                An AMD Radeon needs no CUDA Toolkit: its ROCm compiler and libraries come on screen 6/7.
    Screen 6/7: Strata sources, q4_lite engine (STRATA_ISA_FLOOR=avx), Python environment, picture reader.
    Screen 7/7: Model download (resumable, SHA-256 checked), preparation, run configs, launcher, shortcuts.

    Requires Administrator privileges (auto-elevates) and internet access.

.PARAMETER Model
    Model ID, number from the list, a comma-separated combination ("1,2") or "all".
    It can also be a Hugging Face URL (https://huggingface.co/<repo> or .../<file>.gguf),
    which installs that repository as a custom model. Default: No. 1.
    'nemochonk' (experimental) builds the NemoChonk engine and installs NemoChonk-Nano-95B-A7B
    GSQ-RCO IQ2_XXS; NVIDIA only.
    'glimmer' (experimental) builds the strata-glimmer engine and installs Muse Glimmer 1.5 30B
    GSQ-RCO IQ3_XXS; NVIDIA only.
    'deepseek' (experimental) builds the strata-dsv41 engine and installs DeepSeek-V4.1-Flash-1214
    GSQ-RCO IQ1_S with its Engram table, DSpark-3 drafter and mmproj; NVIDIA only. Not part of 'all'.

.PARAMETER Root
    Installation root. Default: C:\AI

.PARAMETER StrataVersion
    'latest', 'performance' (the latest version with at least 95% of the best Decode 8k in data/strata-performance.md for this GPU backend)
    or a version such as 0.2.34. Given on the command line it overrides and replaces the saved choice;
    without it screen 4/7 asks (and -Update reuses the saved choice).

.PARAMETER CudaVersion
    'latest' (newest installed, else install) or an installed version such as 13.5.

.PARAMETER Backend
    'Auto' (default: NVIDIA when nvidia-smi is found, else an AMD Radeon), 'Cuda' or 'Hip'.
    The AMD (HIP) path covers the wave32 cards Strata supports (RDNA2 and newer); not run on a real card by the author yet.

.PARAMETER AmdArch
    AMD GPU architecture such as gfx1100 or gfx1030. Only needed when the card is not recognised
    by its PCI device id or name.

.PARAMETER Context
    Token context window written into the run configs. When given explicitly it is set for ALL
    installed models, not only for the selected ones (the tray menu can change it later too).
    Default: 131072 (128K).

.PARAMETER Update
    Reinstalls the installed models with the newest Strata release, without prompts (model files are
    kept, port and context come from the existing run configs). Asks at the end whether to delete the
    previous build folder(s). Used by "Update Strata AVX" in the tray menu.

.PARAMETER SelfTest
    v2026.12.0002: Run the self test: check the CPU, the GPU driver, the CUDA toolkits, the disk
    space and the install folder, save a report to the desktop and exit. Nothing is changed.

.PARAMETER NoTray
    Do not create the notification-area (tray) menu and do not start it.

.PARAMETER Debug
    Verbose diagnostic output (common parameter; sets $DebugPreference).

.EXAMPLE
    .\strata-avx-installer.ps1
    Runs the installer interactively.

.EXAMPLE
    .\strata-avx-installer.ps1 -Model all -Auto
    Installs every model from the database without prompts.

.EXAMPLE
    .\strata-avx-installer.ps1 -Model https://huggingface.co/banyohavlusu23/Qwen4-35B-A3B-Fable-5-Coding-Distilled-GGUF
    Installs a model found on Hugging Face as a custom model.

.NOTES
    Author:  Marcin Grygiel / FirstEver.tech
    License: MIT
    All actions are logged to %ProgramData%\strata_avx_install.log.
.LINK
    https://github.com/FirstEverTech/Strata-AVX-Installer
#>
[CmdletBinding()]
param(
    [string]$Model = '',
    [string]$Root = 'C:\AI',
    [string]$StrataVersion = 'Latest',
    [string]$CudaVersion = 'Latest',
    [ValidateSet('Auto', 'Cuda', 'Hip')][string]$Backend = 'Auto', # v2026.12.0003
    [string]$AmdArch = '', # v2026.12.0003
    [string]$PythonVersion = '3.12',
    [int]$Port = 8080,
    [int]$Context = 131072,
    [int]$Jobs = 0,
    [switch]$Rebuild,
    [switch]$NoShortcuts,
    [switch]$NoTray,
    [switch]$KeepOfficialLaunchers,
    [switch]$NoWebFiles,
    [switch]$Force,
    [switch]$Yes,
    [switch]$Auto,
    [switch]$Quiet,
    [switch]$SkipVerify,
    [switch]$Update,
    [switch]$SelfTest # v2026.12.0002: report the PC state and exit, change nothing
)
# inside functions $PSBoundParameters is the function's own, so keep the script's
$script:BoundParams = $PSBoundParameters

# =============================================
# DEBUG MODE (common -Debug parameter)
# =============================================
# -Debug is a common parameter (added by CmdletBinding); it sets
# $DebugPreference to 'Inquire'. Normalize it and derive $DebugMode.
if ($DebugPreference -eq 'Inquire') { $DebugPreference = 'Continue' }
$DebugMode = ($DebugPreference -ne 'SilentlyContinue')

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# =============================================
# SCRIPT VERSION
# =============================================
$ScriptVersion = "2026.12.0009" # v2026.12.0009: DeepSeek V4.1 Flash (experimental)
$DisplayVersion = $ScriptVersion
# =============================================

# =============================================
# CONFIGURATION
# =============================================
$repoBase      = "https://github.com/FirstEverTech/Strata-AVX-Installer"
$githubBaseUrl = "https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/data/"
$modelDbUrl    = $githubBaseUrl + "gguf-llms-latest.md" # v2026.12.0002: also read for its "Latest Update =" date
$dbDate        = ''
$perfDbUrl     = $githubBaseUrl + "strata-performance.md" # v2026.12.0004: Strata Performance Chart (Decode / Prefill 8k per Strata version)
# v2026.12.0004: Strata version choice (set on screen 4/7 by Select-StrataVersion, used on screen 6/7)
$script:StrataMode = 'latest'      # latest | performance | custom
$script:StrataPin = ''             # the version of the custom mode
$script:StrataPerfPick = ''        # newest version with >= 95% of the best Decode 8k for the GPU backend of this PC ('' = none yet)
$script:StrataTagCache = $null     # release tags read once (git ls-remote or the GitHub API)
$script:PerfRows = @()             # rows of strata-performance.md
$script:PerfShown = $false         # the [PERFORMANCE] line was already printed
$creditsUrl    = $githubBaseUrl + "strata-avx-message.txt"
$benchmarkUrl  = $githubBaseUrl + "strata_benchmark.py"
$iqTestUrl     = "https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/src/strata-iq-test.ps1" # v2026.12.0008: LLM IQ test
$verFileUrl    = "https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/src/strata-avx-installer.ver"
# id -> list-number map used for the tray menu tags (filled from the model database when available)
$dbNoMap       = @{}

# the installation folder prompt (screen 2/7) runs BEFORE $Root is re-read from the parameter,
# so it stashes the answer here; the main flow picks it up before $rootFull is derived
$script:AnsweredRoot = $null

$StrataRepo     = 'https://github.com/Niko1221/Strata.git'
$StrataReleases = 'https://github.com/Niko1221/Strata/releases/download'
# used when a model entry of the database lists no mmproj file (Qwen4 picture projector, shared by all quants)
$DefaultMmprojUrl = 'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-BF16.gguf'

$logFile   = Join-Path $env:ProgramData "strata_avx_install.log"
$script:InstallationErrors = @()
$script:ScriptStartTime    = Get-Date
# set when the model chooser gets [R] reinstall: the prepared parts are rebuilt on screen 7/7
$script:Reinstall = $false
# set when the model chooser gets [S] skip: Strata AVX is prepared without any model
$script:SkipModels = $false
# v2026.12.0002 (R7): the model and stage being installed, for Show-InstallFailureHint in the main catch block
$script:InstallStage   = ''
$script:InstallModelId = ''
# v2026.12.0002: legacy GPU (Pascal sm_60/61, Volta sm_70) - the engine is then built with
# STRATA_EXPERIMENTAL_SM60=ON and a CUDA 12.x toolkit (CUDA 13 dropped these architectures)
$script:LegacyGpu = $false

# v2026.12.0003: AMD Radeon (ROCm / HIP) support. $script:GpuBackend is 'cuda' (NVIDIA, as before) or 'hip' (AMD).
# The tables follow Strata v0.2.34 (MIT, github.com/Niko1221/Strata): terminal/strata_control/engine_component.py
# (WIN_AMD_DEVICE_ARCH, WIN_AMD_UMA_IDS, WIN_AMD_IGPU_IDS, gfx_from_name) and engine/cmake/hip_backend.cmake (the
# validated / community / unvalidated lists). The Vega ids below (Renoir, Cezanne, Barcelo = gfx90c) are this
# installer's own mapping: Strata lists those ids only as unsupported integrated GPUs.
$script:GpuBackend = 'cuda'
$script:HipArch = ''          # for example gfx1100
$script:HipClass = ''         # validated | community | unvalidated | wave64
$script:HipWave64 = $false    # gfx906 / gfx90c: the experimental STRATA_HIP_GFX906 build (wave64)
$script:AmdDeviceArch = @{ '744c' = 'gfx1100'; '7448' = 'gfx1100'; '745e' = 'gfx1100'; '747e' = 'gfx1101'; '7480' = 'gfx1102'
                           '7590' = 'gfx1200'; '7550' = 'gfx1201'; '7551' = 'gfx1201'
                           '73bf' = 'gfx1030'; '73af' = 'gfx1030'; '73a5' = 'gfx1030'; '73a1' = 'gfx1030'; '73df' = 'gfx1031'
                           '73ff' = 'gfx1032'; '73ef' = 'gfx1032'; '73e3' = 'gfx1032' }
$script:AmdUmaDeviceArch = @{ '1586' = 'gfx1151'; '150e' = 'gfx1150'; '15bf' = 'gfx1103'; '15c8' = 'gfx1103'; '164f' = 'gfx1103'
                              '1900' = 'gfx1103'; '1901' = 'gfx1103' }
$script:AmdVegaDeviceArch = @{ '1636' = 'gfx90c'; '1638' = 'gfx90c'; '15e7' = 'gfx90c' }
$script:AmdIgpuIds = @('1114', '1902', '164e', '1681', '1638', '1636', '15d8', '15e7')
$script:HipValidated = @('gfx1100', 'gfx1103', 'gfx1151', 'gfx1201')
$script:HipCommunity = @('gfx1101', 'gfx1150', 'gfx1200')
$script:HipUnvalidated = @('gfx1010', 'gfx1011', 'gfx1012', 'gfx1102', 'gfx1030', 'gfx1031', 'gfx1032', 'gfx1034', 'gfx1152', 'gfx1153', 'gfx1170', 'gfx1171', 'gfx1172', 'gfx1250')
$script:HipWave64List = @('gfx906', 'gfx90c')
# the rocm-sdk-device-<gfx> packages of AMD's nightly index https://nightly.repo.amd.com/rocm/whl-next/ (listed 2026-12-19)
$script:RocmDeviceWheels = @('gfx1010', 'gfx1011', 'gfx1012', 'gfx1030', 'gfx1031', 'gfx1032', 'gfx1033', 'gfx1034', 'gfx1035', 'gfx1036',
                             'gfx1100', 'gfx1101', 'gfx1102', 'gfx1103', 'gfx1150', 'gfx1151', 'gfx1152', 'gfx1153', 'gfx1170', 'gfx1171',
                             'gfx1200', 'gfx1201', 'gfx1250', 'gfx900', 'gfx906', 'gfx908', 'gfx90a', 'gfx90c', 'gfx942', 'gfx950')

function Get-AmdArchFromName([string]$Name) {
    # the architecture a marketing name implies ('' when the name says nothing); the rules of Strata's gfx_from_name
    $t = ($Name -replace '\s+', ' ').ToUpper()
    if ($t -notmatch 'AMD|RADEON|RYZEN') { return '' }
    if ($t -match '\b(8060S|8050S)\b' -or $t -match 'RYZEN AI MAX') { return 'gfx1151' }
    if ($t -match '\bR9700\b|\bR97\d\d\b|\bAI PRO R97' -or $t -match '\bRX 9070\b') { return 'gfx1201' }
    if ($t -match '\bRX 906\d\b|\bR96\d\d\b|\bAI PRO R96') { return 'gfx1200' }
    if ($t -match '\b(?:RX |W)(7[5-9]\d\d)\b') {
        $series = [int][math]::Floor([int]$Matches[1] / 100)
        switch ($series) { 79 { return 'gfx1100' } 78 { return 'gfx1101' } 77 { return 'gfx1101' } 76 { return 'gfx1102' } 75 { return 'gfx1102' } }
    }
    if ($t -match '\b(780M|760M|740M)\b') { return 'gfx1103' }
    if ($t -match '\b(880M|890M)\b') { return 'gfx1150' }
    if ($t -match '\b860M\b') { return 'gfx1152' }
    if ($t -match '\bRX (6\d{3})\b') {
        $n = [int]$Matches[1]
        if ($n -ge 6800) { return 'gfx1030' }
        if ($n -eq 6700 -or $n -eq 6750 -or $t -match '6700 XT') { return 'gfx1031' }
        if ($n -ge 6600 -and $n -lt 6700) { return 'gfx1032' }
        if ($n -eq 6500 -or $n -eq 6400) { return 'gfx1034' }
    }
    return ''
}
function Get-AmdGpus {
    # the AMD display adapters Windows reports (PCI vendor 1002): Name, DeviceId (4 hex digits), Arch ('' when unknown), Integrated, RamBytes, Driver
    $list = @()
    try {
        foreach ($v in @(Get-CimInstance -ClassName Win32_VideoController -ErrorAction Stop)) {
            if ([string]$v.PNPDeviceID -match 'VEN_1002&DEV_([0-9A-Fa-f]{4})') {
                $id = $Matches[1].ToLower()
                $name = ([string]$v.Name).Trim()
                $arch = ''; $integrated = $false
                if ($script:AmdDeviceArch.ContainsKey($id)) { $arch = $script:AmdDeviceArch[$id] }
                elseif ($script:AmdUmaDeviceArch.ContainsKey($id)) { $arch = $script:AmdUmaDeviceArch[$id]; $integrated = $true }
                elseif ($script:AmdVegaDeviceArch.ContainsKey($id)) { $arch = $script:AmdVegaDeviceArch[$id]; $integrated = $true }
                elseif ($script:AmdIgpuIds -contains $id) { $integrated = $true }
                if (-not $arch) { $arch = Get-AmdArchFromName $name }
                $ram = 0.0
                if ($v.AdapterRAM) { $ram = [double]$v.AdapterRAM }
                $list += [pscustomobject]@{ DeviceId = $id; Name = $name; Arch = $arch; Integrated = $integrated; RamBytes = $ram; Driver = [string]$v.DriverVersion }
            }
        }
    } catch { }
    return @($list)
}
function Get-HipArchClass([string]$Arch) {
    if ($script:HipValidated -contains $Arch) { return 'validated' }
    if ($script:HipCommunity -contains $Arch) { return 'community' }
    if ($script:HipUnvalidated -contains $Arch) { return 'unvalidated' }
    if ($script:HipWave64List -contains $Arch) { return 'wave64' }
    return ''
}
function Install-RocmWheels {
    # v2026.12.0003: ROCm (compiler, HIP runtime, rocBLAS, device code of one architecture) from AMD's TheRock Python wheels into a
    # private venv, the way Strata's terminal\tools\hip\build_windows.bat does it. Returns the ROCm root folder.
    param([Parameter(Mandatory)][string]$Python, [Parameter(Mandatory)][string]$VenvDir, [Parameter(Mandatory)][string]$Arch,
          [Parameter(Mandatory)][string]$Version, [Parameter(Mandatory)][string]$Index, [Parameter(Mandatory)][string]$LogDir)
    $venvPy = Join-Path $VenvDir 'Scripts\python.exe'
    $sdk = Join-Path $VenvDir 'Scripts\rocm-sdk.exe'
    if (-not (Test-Path -LiteralPath $venvPy)) {
        & $Python -m venv $VenvDir
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $venvPy)) { throw 'Could not create the ROCm Python environment.' }
    }
    $extras = 'libraries,devel,device-' + $Arch
    $want = '{0} {1}' -f $Version, $extras
    $stamp = Join-Path $VenvDir 'strata-rocm.txt'
    $have = ''
    if (Test-Path -LiteralPath $stamp) { $have = (Get-Content -LiteralPath $stamp -Raw).Trim() }
    if ($have -ne $want) {
        Write-Status info 'ROCm' ('Installing ROCm {0} [{1}] from {2} (several GB, once; shared by every build for {3}) ...' -f $Version, $extras, $Index, $Arch)
        $pipCmd = '"{0}" -m pip install --disable-pip-version-check --index-url "{1}" "rocm[{2}]=={3}"' -f $venvPy, $Index, $extras, $Version
        [void](Invoke-Tool -What 'rocm install' -CommandLine $pipCmd -LogFile (Join-Path $LogDir 'rocm-install.log'))
        [void](Invoke-Tool -What 'rocm init' -CommandLine ('"{0}" init' -f $sdk) -LogFile (Join-Path $LogDir 'rocm-init.log'))
        Set-Content -LiteralPath $stamp -Value $want -Encoding ASCII
    } else {
        Write-Status pass 'ROCm' ('{0} [{1}] already installed in {2}' -f $Version, $extras, $VenvDir)
    }
    $rootOut = @(& $sdk path --root)
    $root = ([string]$rootOut[0]).Trim()
    if (-not $root -or -not (Test-Path -LiteralPath (Join-Path $root 'lib\llvm\bin\clang++.exe'))) {
        throw ('The ROCm folder has no compiler (lib\llvm\bin\clang++.exe): {0}. Delete {1} and run this script again.' -f $root, $VenvDir)
    }
    if ($root -cmatch '[^\x20-\x7E]') { throw ('The ROCm folder path contains non-ASCII characters ({0}); choose an install folder with a plain ASCII path.' -f $root) }
    if (-not (Test-Path -LiteralPath (Join-Path $root ('.kpack\blas_lib_{0}.kpack' -f $Arch)))) {
        Write-Status warn 'ROCm' ('No rocBLAS device code for {0} (.kpack\blas_lib_{0}.kpack) in the ROCm folder: the engine may fail to start' -f $Arch)
    }
    Write-Status pass 'ROCm' $root
    return $root
}
function New-HipBuildCmd {
    # v2026.12.0003: a small ASCII .cmd that sets up the MSVC (vcvars) and HIP environment and runs one command line. Running the build through
    # a file avoids cmd's line-length limit and the quoting of PATH entries that contain parentheses.
    param([Parameter(Mandatory)][string]$Path, [string]$Vcvars = '', [Parameter(Mandatory)][string]$RocmRoot, [Parameter(Mandatory)][string]$WorkDir, [Parameter(Mandatory)][string]$Command)
    $lines = @('@echo off')
    if ($Vcvars) { $lines += ('call "{0}" >nul' -f $Vcvars); $lines += 'if errorlevel 1 exit /b 1' }
    $lines += 'set "HIP_PLATFORM=amd"'
    $lines += ('set "HIP_PATH={0}"' -f $RocmRoot)
    $lines += ('set "ROCM_PATH={0}"' -f $RocmRoot)
    $lines += ('set "PATH={0}\bin;{0}\lib\llvm\bin;%PATH%"' -f $RocmRoot)
    $lines += ('cd /d "{0}"' -f $WorkDir)
    $lines += $Command
    $lines += 'if errorlevel 1 exit /b 1'
    $lines += 'exit /b 0'
    $text = ($lines -join "`r`n") + "`r`n"
    if ($text -cmatch '[^\x00-\x7F]') { throw ('The build helper {0} would contain non-ASCII characters (a path with accents?). Use an install folder with a plain ASCII path.' -f $Path) }
    [IO.File]::WriteAllText($Path, $text, [System.Text.Encoding]::ASCII)
}
# =============================================

# =============================================
# SELF-TEST (-SelfTest): v2026.12.0002 - checks this PC and the install, changes nothing
# =============================================
if ($SelfTest) {
    if (-not ('SelfCheck.K32' -as [type])) { Add-Type -Namespace SelfCheck -Name K32 -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool IsProcessorFeaturePresent(uint f);' }
    $lines = @()
    $lines += 'Strata AVX Installer ' + $ScriptVersion + ' - SELF TEST (' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ')'
    $lines += ''
    $osBuild = [Environment]::OSVersion.Version.Build
    $lines += ('Windows build: ' + $osBuild + $(if ([int]$osBuild -lt 17763) { ' (WARNING: older than 1809, TLS 1.2 may not work properly)' } else { ' (ok)' }))
    $avx = [SelfCheck.K32]::IsProcessorFeaturePresent(39); $avx2 = [SelfCheck.K32]::IsProcessorFeaturePresent(40)
    $lines += ('CPU: AVX=' + $avx + '  AVX2=' + $avx2 + $(if (-not $avx) { ' (WARNING: the engine needs at least AVX)' } else { '' }))
    $smiCmd = Get-Command nvidia-smi -ErrorAction SilentlyContinue
    if ($smiCmd) {
        $gpuInfo = (& $smiCmd.Source '--query-gpu=name,driver_version,compute_cap' '--format=csv,noheader' | Select-Object -First 1) # v2026.12.0002: compute_cap added
        $lines += ('NVIDIA driver: ' + $gpuInfo)
        if ($gpuInfo -match '(?<cc>\d+\.\d+)\s*$') { # v2026.12.0002: the compute capability decides the GPU path
            $ccInt = [int]([double]$Matches['cc'] * 10)
            $ccText = $Matches['cc'] -replace '\.', ''
            if ($ccInt -lt 52) { $lines += ('GPU: sm_' + $ccText + ' (WARNING: older than Maxwell sm_52, the engine cannot run on it)') }
            elseif ($ccInt -lt 75) { $lines += ('GPU: sm_' + $ccText + ' (legacy GPU: built with the experimental STRATA_EXPERIMENTAL_SM60 path and a CUDA 12.x toolkit)') }
        }
    }
    elseif (@(Get-AmdGpus).Count -gt 0) { $lines += 'NVIDIA driver: not found (this PC has an AMD GPU: the HIP path is used)' } # v2026.12.0003
    else { $lines += 'NVIDIA driver: NOT FOUND (WARNING: install the current driver)' }
    $cudaBase = Join-Path $env:ProgramFiles 'NVIDIA GPU Computing Toolkit\CUDA'
    $cudas = @(if (Test-Path -LiteralPath $cudaBase) { Get-ChildItem -LiteralPath $cudaBase -Directory | ForEach-Object { $_.Name } })
    $lines += ('CUDA toolkits: ' + $(if ($cudas.Count) { $cudas -join ', ' } else { $(if ($smiCmd) { 'none (WARNING)' } else { 'none' }) }))
    foreach ($ag in @(Get-AmdGpus)) { # v2026.12.0003: AMD adapters and the architecture Strata would run them as
        $agClass = Get-HipArchClass $ag.Arch
        $lines += ('AMD GPU: {0} (device {1}, arch {2}{3}{4})' -f $ag.Name, $ag.DeviceId, $(if ($ag.Arch) { $ag.Arch } else { 'unknown' }), $(if ($ag.Integrated) { ', integrated' } else { '' }), $(if ($agClass) { ', ' + $agClass } else { '' }))
    }
    try { $free = [math]::Round((Get-PSDrive -Name (Split-Path $Root -Qualifier).TrimEnd(':')).Free / 1GB); $lines += ('Free space on ' + (Split-Path $Root -Qualifier) + ': ' + $free + ' GB') } catch { $lines += 'Free space: could not be read' }
    $stModels = Join-Path $Root 'Strata-data\models'
    if (Test-Path -LiteralPath $stModels) {
        $mdl = @(Get-ChildItem -LiteralPath $stModels -Directory | Where-Object { $_.Name -notlike '_*' } | ForEach-Object { $_.Name })
        $lines += ('Model folders: ' + $(if ($mdl.Count) { $mdl -join ', ' } else { 'none' }))
    } else { $lines += 'Model folders: no Strata-data folder yet' }
    $builds = @(Get-ChildItem -LiteralPath $Root -Directory -Filter 'Strata-*-avx-*' -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
    $lines += ('Build folders: ' + $(if ($builds.Count) { $builds -join ', ' } else { 'none' }))
    $lines += ''
    $lines += 'Nothing was changed. This report can be sent for support.'
    foreach ($l in $lines) { Write-Host $l }
    try {
        $outFile = Join-Path ([Environment]::GetFolderPath('Desktop')) ('strata-selftest-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.txt')
        $lines | Set-Content -LiteralPath $outFile -Encoding UTF8
        Write-Host ''
        Write-Host ('Report saved to: ' + $outFile) -ForegroundColor Green
    } catch { }
    exit 0
}
# =============================================

# =============================================
# QUIET MODE RELUNCH
# =============================================
if ($Quiet) {
    $scriptPath = $PSCommandPath
    $newArgs = @()
    foreach ($sw in 'Model', 'Root', 'StrataVersion', 'CudaVersion', 'Backend', 'AmdArch', 'PythonVersion', 'Port', 'Context', 'Jobs') { # v2026.12.0003: Backend, AmdArch
        if (-not $script:BoundParams.ContainsKey($sw)) { continue } # v2026.12.0004: only what was really given (defaults were passed as explicit values)
        $v = (Get-Variable -Name $sw -ValueOnly)
        if ($null -ne $v -and $v.ToString() -ne '') { $newArgs += "-$sw `"$v`"" }
    }
    foreach ($sw in 'Rebuild', 'NoShortcuts', 'NoTray', 'KeepOfficialLaunchers', 'Force', 'Yes', 'SkipVerify', 'Update', 'SelfTest') { # v2026.12.0002: pass -SelfTest through the relaunch
        if (Get-Variable -Name $sw -ValueOnly) { $newArgs += "-$sw" }
    }
    if ($DebugMode) { $newArgs += '-Debug' }
    if (-not $Auto) { $newArgs += '-Auto' }
    Start-Process -FilePath "powershell.exe" -ArgumentList "-WindowStyle Hidden -File `"$scriptPath`" $($newArgs -join ' ')"
    exit 0
}

# =============================================
# AUTO-ELEVATE IF NOT ADMIN
# =============================================
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host ""
    Write-Host " Administrator privileges required. Restarting with elevation..." -ForegroundColor Yellow
    Write-Host ""
    $scriptPath = $PSCommandPath
    # the installation folder can be chosen on screen 2/7; pass it along so the
    # elevated instance does not ask again
    if ($script:AnsweredRoot) { $Root = [string]$script:AnsweredRoot; $PSBoundParameters['Root'] = $Root }
    $argList = @()
    if ($Model)                        { $argList += "-Model `"$Model`"" }
    if ($Root -ne 'C:\AI')             { $argList += "-Root `"$($Root -replace '\\$', '\\')`"" }
    if ($PSBoundParameters.ContainsKey('StrataVersion')) { $argList += "-StrataVersion `"$StrataVersion`"" } # v2026.12.0004: only when given
    if ($CudaVersion -ne 'latest')     { $argList += "-CudaVersion `"$CudaVersion`"" }
    if ($Backend -ne 'Auto')           { $argList += "-Backend `"$Backend`"" } # v2026.12.0003
    if ($AmdArch)                      { $argList += "-AmdArch `"$AmdArch`"" } # v2026.12.0003
    if ($Auto)                        { $argList += '-Auto' }
    if ($Update)                      { $argList += '-Update' }
    if ($PSBoundParameters.ContainsKey('Context')) { $argList += "-Context $Context" }
    if ($SkipVerify)                  { $argList += '-SkipVerify' }
    if ($DebugMode)                   { $argList += '-Debug' }
    try {
        Start-Process -FilePath "powershell.exe" -ArgumentList "-NoExit -File `"$scriptPath`" $($argList -join ' ')" -Verb RunAs
    } catch {
        Write-Host " Elevation failed. Please run the script as Administrator manually." -ForegroundColor Red
        exit 1
    }
    exit 0
}

try { $Host.UI.RawUI.BackgroundColor = "Black" } catch { }
try {
    [console]::WindowWidth = 75
    [console]::WindowHeight = 55
    [console]::BufferWidth = [console]::WindowWidth
} catch { }

# =============================================
# LOGGING
# =============================================
function Write-Log {
    param([string]$Message, [string]$Type = "INFO", [switch]$NoConsole)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    # $script:logFile on purpose: a bare $logFile resolves (dynamic scoping) to the $LogFile parameter of
    # Invoke-Tool / Invoke-Streaming when called from there, so the entry landed in the step log
    try { Add-Content -Path $script:logFile -Value "[$timestamp] [$Type] $Message" -ErrorAction SilentlyContinue } catch { }
    if ($Type -eq "ERROR") {
        $script:InstallationErrors += $Message
        if (-not $NoConsole) {
            Clear-Live
            $prefix = '  [ERROR] '
            $eLines = Split-Wrapped $Message ((Get-ConsoleWidth) - $prefix.Length)
            Write-Host $prefix -ForegroundColor Red -NoNewline
            Write-Host $eLines[0] -ForegroundColor Red
            for ($k = 1; $k -lt $eLines.Count; $k++) { Write-Host ((' ' * $prefix.Length) + $eLines[$k]) -ForegroundColor Red }
        }
    }
}
function Write-DebugMessage {
    param([string]$Message)
    Write-Log -Message $Message -Type "DEBUG"
    if ($DebugMode) { Write-Host " DEBUG: $Message" -ForegroundColor Gray }
}

# =============================================
# REMOTE CONTENT
# =============================================
function Get-RemoteText {
    param([string]$Url)
    $finalUrl = $Url
    if ($Url -notmatch '/releases/download/') {
        $cacheBuster = "t=" + (Get-Date -Format 'yyyyMMddHHmmss')
        $finalUrl = if ($Url.Contains('?')) { $Url + "&" + $cacheBuster } else { $Url + "?" + $cacheBuster }
    }
    $lastMsg = ''
    for ($try = 1; $try -le 3; $try++) {
        try {
            Write-DebugMessage "Downloading (try $try): $finalUrl"
            $response = Invoke-WebRequest -Uri $finalUrl -UseBasicParsing -TimeoutSec 20 -ErrorAction Stop
            if ($response.Content -is [byte[]]) { return [System.Text.Encoding]::UTF8.GetString($response.Content) }
            return $response.Content.ToString()
        } catch {
            $lastMsg = $_.Exception.Message
            Write-Log "Error downloading from: $Url (try $try) - $lastMsg" -Type "ERROR"
            Start-Sleep -Seconds 2
        }
    }
    $script:LastDownloadError = $lastMsg
    return $null
}

# =============================================
# VERSION COMPARISON (Universal Intel style)
# =============================================
function Compare-ToolVersions {
    param([string]$Version1, [string]$Version2)
    try {
        $v1 = [version]($Version1 -replace '[^0-9.]', '')
        $v2 = [version]($Version2 -replace '[^0-9.]', '')
        return $v1.CompareTo($v2)
    } catch { return 0 }
}

function Test-StrataVersionSupport { # v2026.12.0002: R8 new function
    # v2026.12.0002 (R8): warn when the chosen Strata version is too old for the GSQ-RCO IQ3_XXS quant
    param([string]$Version = '') # v2026.12.0004: the resolved version (-StrataVersion can now also be 'performance')
    if (-not $Version) { return }
    try {
        $v = [version]($Version -replace '[^0-9.]', '')
        if ($v -lt [version]'0.2.29') {
            Write-Status warn 'Strata' ('Version {0} is older than 0.2.29: the GSQ-RCO IQ3_XXS quant needs Strata >= 0.2.29' -f $v)
        }
    } catch { }
}

# =============================================
# HEADER (Universal Intel style banner)
# =============================================
function Show-Header {
    Clear-Host
    Write-Host "/*************************************************************************" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**" -NoNewline -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "           STRATA AVX INSTALLER - LOCAL LLMs ON YOUR OWN PC            " -NoNewline -ForegroundColor White -BackgroundColor DarkBlue
    Write-Host "**" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "** --------------------------------------------------------------------- **" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**                                                                       **" -ForegroundColor Gray -BackgroundColor DarkBlue
    $paddedVersion = $DisplayVersion.PadRight(14)
    Write-Host "**" -NoNewline -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "                       Tool Version: $paddedVersion                    " -NoNewline -ForegroundColor Yellow -BackgroundColor DarkBlue
    Write-Host "**" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**                                                                       **" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**" -NoNewline -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "           Author: Marcin Grygiel / GitHub.com/FirstEverTech           " -NoNewline -ForegroundColor Green -BackgroundColor DarkBlue
    Write-Host "**" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**                                                                       **" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**         Builds Strata (MIT, Niko1221) for AVX CPUs, downloads         **" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**         GGUF models from Hugging Face. Nothing leaves your PC.        **" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**         Use at your own risk. Installation: up to 30 minutes.         **" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "**                                                                       **" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host "*************************************************************************/" -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host ""
}

function Show-ScreenTitle {
    param([string]$Number, [string]$Total, [string]$Title)
    Show-Header
    Write-Host " [SCREEN $Number/$Total] $Title" -ForegroundColor Cyan
    Write-Host (" " + ("=" * 51)) -ForegroundColor Cyan
    Write-Host ""
}

# =============================================
# STATUS OUTPUT (restyled, Universal Intel feel)
# =============================================
$script:Live = $false
function Get-ConsoleWidth {
    $w = 100
    try { $w = $Host.UI.RawUI.WindowSize.Width - 2 } catch { }
    if ($w -lt 50) { $w = 100 }
    return $w
}
function Clear-Live {
    if ($script:Live) {
        Write-Host ("`r" + (' ' * (Get-ConsoleWidth)) + "`r") -NoNewline
        $script:Live = $false
    }
}
function Show-Live([string]$Text, [string]$Tag = '') {
    $w = Get-ConsoleWidth
    if ($Tag) { $Text = '  [' + $Tag + ']  ' + $Text } else { $Text = '        ' + $Text }
    if ($Text.Length -gt $w) { $Text = $Text.Substring(0, $w) }
    Write-Host ("`r" + $Text.PadRight($w)) -NoNewline -ForegroundColor Gray
    $script:Live = $true
}
function Write-ToolLine([string]$Tag, [string]$Text) {
    Clear-Live
    $prefix = '  [' + $Tag + ']  '
    $lines = Split-Wrapped $Text ((Get-ConsoleWidth) - $prefix.Length)
    Write-Host $prefix -ForegroundColor DarkGray -NoNewline
    Write-Host $lines[0] -ForegroundColor Gray
    for ($k = 1; $k -lt $lines.Count; $k++) { Write-Host ((' ' * $prefix.Length) + $lines[$k]) -ForegroundColor Gray }
}
function Split-Wrapped {
    param([string]$Text, [int]$Width)
    if ($Width -lt 20) { $Width = 20 }
    $out = New-Object System.Collections.ArrayList
    $line = ''
    foreach ($word in ($Text -split '\s+')) {
        if (-not $word) { continue }
        while ($word.Length -gt $Width) {
            if ($line) { [void]$out.Add($line); $line = '' }
            [void]$out.Add($word.Substring(0, $Width))
            $word = $word.Substring($Width)
        }
        if ($line -and (($line.Length + 1 + $word.Length) -gt $Width)) { [void]$out.Add($line); $line = $word }
        elseif ($line) { $line = $line + ' ' + $word }
        else { $line = $word }
    }
    if ($line -or $out.Count -eq 0) { [void]$out.Add($line) }
    return ,@($out.ToArray())
}
function Write-Wrapped {
    param([string]$Text, [int]$Indent = 1, [string]$Color = 'Gray')
    Clear-Live
    $pad = ' ' * $Indent
    foreach ($l in (Split-Wrapped $Text ((Get-ConsoleWidth) - $Indent))) { Write-Host ($pad + $l) -ForegroundColor $Color }
}
function Write-Status {
    param(
        [Parameter(Mandatory)][ValidateSet('pass', 'warn', 'fail', 'info')][string]$Kind,
        [Parameter(Mandatory)][string]$Label,
        [string]$Text = '',
        [string]$TextColor = '',
        [string]$Detail = ''
    )
    Clear-Live
    $tag   = @{ pass = '[PASS]'; warn = '[WARN]'; fail = '[FAIL]'; info = '[ .. ]' }[$Kind]
    $color = @{ pass = 'Green';  warn = 'Yellow'; fail = 'Red';    info = 'Cyan'   }[$Kind]
    $textColor = @{ pass = 'Gray'; warn = 'Yellow'; fail = 'Red';  info = 'Gray'   }[$Kind]
    if ($TextColor) { $textColor = $TextColor }
    $indent = 25
    $lines = Split-Wrapped $Text ((Get-ConsoleWidth) - $indent)
    Write-Host '  ' -NoNewline
    Write-Host $tag -ForegroundColor $color -NoNewline
    Write-Host ('  ' + $Label.PadRight(14) + ' ') -ForegroundColor White -NoNewline
    Write-Host $lines[0] -ForegroundColor $textColor
    for ($k = 1; $k -lt $lines.Count; $k++) { Write-Host ((' ' * $indent) + $lines[$k]) -ForegroundColor $textColor }
    if ($Detail) {
        foreach ($l in (Split-Wrapped $Detail ((Get-ConsoleWidth) - $indent))) { Write-Host ((' ' * $indent) + $l) -ForegroundColor Gray }
    }
    $logText = if ($Detail) { "$Text, $Detail" } else { $Text }
    if ($Kind -in @('warn', 'fail')) { Write-Log "$Label : $logText" -Type $(if ($Kind -eq 'fail') { "ERROR" } else { "WARN" }) -NoConsole }
}
function Write-StatusParts {
    # one status line without a label column: tag, then coloured text segments (@{ T = text; C = colour })
    param([Parameter(Mandatory)][ValidateSet('pass', 'warn', 'fail', 'info')][string]$Kind, [Parameter(Mandatory)][array]$Parts)
    Clear-Live
    $tag   = @{ pass = '[PASS]'; warn = '[WARN]'; fail = '[FAIL]'; info = '[ .. ]' }[$Kind]
    $color = @{ pass = 'Green';  warn = 'Yellow'; fail = 'Red';    info = 'Cyan'   }[$Kind]
    Write-Host '  ' -NoNewline
    Write-Host $tag -ForegroundColor $color -NoNewline
    Write-Host '  ' -NoNewline
    foreach ($part in $Parts) { Write-Host $part.T -ForegroundColor $part.C -NoNewline }
    Write-Host ''
    if ($Kind -in @('warn', 'fail')) { Write-Log (($Parts | ForEach-Object { $_.T }) -join '') -Type $(if ($Kind -eq 'fail') { "ERROR" } else { "WARN" }) -NoConsole }
}
function Show-InstallFailureHint { # v2026.12.0002: R7 new function
    # v2026.12.0002 (R7): what usually goes wrong and where the logs are, after a failed install
    param([string]$Stage = '', [string]$ModelId = '', [string]$ErrorText = '')
    Clear-Live
    $w = Get-ConsoleWidth
    $pad = ' ' * 10
    Write-Host ''
    $head = 'Installation failed' + $(if ($ErrorText) { ': ' + $ErrorText } else { '.' })
    $hl = Split-Wrapped $head ($w - $pad.Length)
    Write-Host '  [ERROR] ' -ForegroundColor Red -NoNewline
    Write-Host $hl[0] -ForegroundColor Red
    for ($k = 1; $k -lt $hl.Count; $k++) { Write-Host ($pad + $hl[$k]) -ForegroundColor Red }
    if ($Stage) { Write-Host ($pad + 'Stage: ' + $Stage) -ForegroundColor Yellow }
    if ($ModelId) { Write-Host ($pad + 'Model: ' + $ModelId) -ForegroundColor Yellow }
    Write-Host ''
    Write-Host '  Likely causes:' -ForegroundColor Gray
    $causes = @(
        'incomplete model files (shard 1 and shard 2 / PLE required)',
        'ambiguous file names (two large .gguf without -0000N-of-)',
        'unsupported quantization or architecture (GSQ-RCO IQ3_XXS needs Strata >= 0.2.29)',
        'missing mmproj that could not be downloaded into _shared',
        'interrupted download (rerun resumes)',
        'legacy GPU (Pascal/Volta): needs a CUDA 12.x toolkit; the SM60 build flag is added automatically', # v2026.12.0002
        'AMD (HIP): see rocm-install.log, cmake-configure.log, cmake-build.log and hip-devices.log in install-logs. Vega (gfx906/gfx90c) is not supported') # v2026.12.0003
    foreach ($c in $causes) {
        $cl = Split-Wrapped $c ($w - 5)
        Write-Host ('   - ' + $cl[0]) -ForegroundColor DarkGray
        for ($k = 1; $k -lt $cl.Count; $k++) { Write-Host ('     ' + $cl[$k]) -ForegroundColor DarkGray }
    }
    Write-Host ''
    # the step logs live in <build folder>\install-logs (the trunk, pack and build logs of the failed run)
    $stepDir = $script:StepLogDir
    if (-not $stepDir) {
        $hintRoot = if ($script:AnsweredRoot) { [string]$script:AnsweredRoot } else { $Root }
        $stepDir = Join-Path $hintRoot 'Strata-<version>-avx-<cuda-x.y or hip-gfx>\install-logs'
    }
    Write-Host ('  Installer log: ' + $script:logFile) -ForegroundColor Gray
    Write-Host ('  Step logs:     ' + $stepDir) -ForegroundColor Gray
}
function Write-Note([string]$Text, [string]$Color = 'DarkGray') {
    Clear-Live
    $indent = ' ' * 25
    $width = (Get-ConsoleWidth) - $indent.Length
    $line = ''
    foreach ($word in ($Text -split '\s+')) {
        if (($line.Length + $word.Length + 1) -gt $width -and $line) {
            Write-Host ($indent + $line) -ForegroundColor $Color
            $line = $word
        } else {
            $line = (($line + ' ' + $word)).Trim()
        }
    }
    if ($line) { Write-Host ($indent + $line) -ForegroundColor $Color }
}
function Format-Size([double]$Bytes) {
    # v2026.12.0002: invariant culture (the -f operator follows the PC's culture: pl-PL gave "32,0 GB")
    $inv = [Globalization.CultureInfo]::InvariantCulture
    if ($Bytes -ge 1e9) { return ([string]::Format($inv, '{0:F1} GB', ($Bytes / 1e9))) }
    return ([string]::Format($inv, '{0:F0} MB', ($Bytes / 1e6)))
}
function ConvertTo-Gb([string]$Text) {
    # v2026.12.0002: "32.0 GB" / "800 MB" / "1.2 TB" -> GB (1 GB = 1e9 bytes, like Format-Size); no unit = GB
    $m = [regex]::Match([string]$Text, '(?i)(\d[\d.,]*)\s*(TB|GB|MB|KB)?')
    if (-not $m.Success) { return 0.0 }
    $n = [double]::Parse(($m.Groups[1].Value -replace ',', ''), [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture)
    switch ($m.Groups[2].Value.ToUpper()) { 'TB' { return $n * 1000 } 'MB' { return $n / 1000 } 'KB' { return $n / 1000000 } default { return $n } }
}
function Wait-Screen {
    if ($Auto -or $Quiet) { return }
    Write-Host ''
    for ($sec = 5; $sec -ge 1; $sec--) { Write-Host ("`r  Continuing in $sec s ... ") -NoNewline -ForegroundColor DarkGray; Start-Sleep -Seconds 1 }
    Write-Host ''
}
function Pause-And-Credits {
    if (-not $Auto) {
        Write-Host "`n Press any key..." -ForegroundColor Gray
        $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
    }
    Show-FinalCredits
}

# =============================================
# PROCESS HELPERS (unchanged logic)
# =============================================
$script:LastExit = 0
function Invoke-Streaming {
    param([Parameter(Mandatory)][string]$CommandLine, [string]$LogFile, [scriptblock]$OnLine)
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $env:ComSpec
    $psi.Arguments = '/d /s /c "(' + $CommandLine + ') 2>&1"'
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $log = $null
    if ($LogFile) {
        New-Item -ItemType Directory -Force -Path (Split-Path $LogFile -Parent) | Out-Null
        $log = New-Object System.IO.StreamWriter($LogFile, $false, (New-Object System.Text.UTF8Encoding($false)))
        $log.AutoFlush = $true
    }
    $p = [System.Diagnostics.Process]::Start($psi)
    try {
        while ($true) {
            $line = $p.StandardOutput.ReadLine()
            if ($null -eq $line) { break }
            if ($log) { $log.WriteLine($line) }
            if ($OnLine) { & $OnLine $line | Out-Null }
        }
        $p.WaitForExit()
        $script:LastExit = $p.ExitCode
    } finally {
        if ($log) { $log.Dispose() }
    }
}
function Invoke-Tool {
    param([Parameter(Mandatory)][string]$What, [Parameter(Mandatory)][string]$CommandLine, [Parameter(Mandatory)][string]$LogFile)
    $started = Get-Date
    $script:ToolWhat = $What
    $handler = {
        param($line)
        $t = $line.Trim()
        if ($t) { Show-Live $t ((Get-Culture).TextInfo.ToTitleCase($script:ToolWhat)) }
    }
    Invoke-Streaming -CommandLine $CommandLine -LogFile $LogFile -OnLine $handler
    Clear-Live
    if ($script:LastExit -ne 0) {
        Write-Status fail $What ('Failed with exit code {0}. Last lines of {1}:' -f $script:LastExit, $LogFile)
        Get-Content -LiteralPath $LogFile -Tail 25 | ForEach-Object { Write-Wrapped $_ 8 'DarkGray' }
        throw ('{0} failed (exit code {1}).' -f $What, $script:LastExit)
    }
    return ((Get-Date) - $started)
}
function Update-SessionPath {
    $m = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $u = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = (@($m, $u) | Where-Object { $_ }) -join ';'
}
function Install-WithWinget {
    param([Parameter(Mandatory)][string]$Id, [Parameter(Mandatory)][string]$Name, [string[]]$Extra = @())
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw ("winget is not available, so '$Name' cannot be installed automatically. Install 'App Installer' from the Microsoft Store (or install $Name by hand) and run this script again.")
    }
    Write-Status info $Name 'Installing with winget (Windows may ask for permission; this can take a while) ...'
    $wingetArgs = @('install', '--id', $Id, '-e', '--source', 'winget', '--accept-package-agreements', '--accept-source-agreements', '--disable-interactivity') + $Extra
    & winget @wingetArgs
    $code = $LASTEXITCODE
    if ($code -ne 0 -and $code -ne -1978335135 -and $code -ne -1978335189) {
        throw ("winget could not install $Name (exit code $code).")
    }
    Update-SessionPath
}

# =============================================
# TOOL DETECTION (unchanged logic)
# =============================================
function Get-NvidiaSmi {
    $c = Get-Command nvidia-smi -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    foreach ($p in @("$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe")) {
        if (Test-Path -LiteralPath $p) { return $p }
    }
    return $null
}
function Find-Python([string]$Version) {
    if (-not (Get-Command py -ErrorAction SilentlyContinue)) { return $null }
    try {
        $exe = & py "-$Version" -c "import sys; print(sys.executable)" 2>$null
        if ($LASTEXITCODE -eq 0 -and $exe -and (Test-Path -LiteralPath ($exe | Select-Object -First 1))) { return ($exe | Select-Object -First 1) }
    } catch { }
    return $null
}
function Find-VisualStudio {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    if (-not (Test-Path -LiteralPath $vswhere)) { return $null }
    $path = & $vswhere -products * -version '[17.0,18.0)' -latest -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
    if ($path) { return ($path | Select-Object -First 1) }
    return $null
}
function Get-VsVersion([string]$VsPath) {
    $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
    $v = & $vswhere -path $VsPath -property catalog_productDisplayVersion
    if ($v) { return ($v | Select-Object -First 1) }
    return '17.x'
}
function Find-Cuda {
    $base = Join-Path $env:ProgramFiles 'NVIDIA GPU Computing Toolkit\CUDA'
    if (-not (Test-Path -LiteralPath $base)) { return @() }
    $found = @()
    foreach ($d in (Get-ChildItem -LiteralPath $base -Directory)) {
        if ($d.Name -match '^v(\d+\.\d+)$' -and (Test-Path -LiteralPath (Join-Path $d.FullName 'bin\nvcc.exe'))) {
            $found += [pscustomobject]@{ Version = [version]$Matches[1]; Path = $d.FullName }
        }
    }
    return @($found | Sort-Object Version)
}
function Get-HardwareFlag([uint32]$Flag) {
    if (-not ('Native.K32' -as [type])) {
        Add-Type -Namespace Native -Name K32 -MemberDefinition '[DllImport("kernel32.dll")] public static extern bool IsProcessorFeaturePresent(uint f);'
    }
    return [Native.K32]::IsProcessorFeaturePresent($Flag)
}

# =============================================
# SELF-HASH VERIFICATION (Universal Intel style)
# =============================================
function Verify-ScriptHash {
    if ($SkipVerify) {
        Write-Host " SKIPPED: Self-hash verification disabled (Testing Mode)." -ForegroundColor Yellow
        Write-Host ""
        return $true
    }
    try {
        Write-Host " Verifying Installer source file integrity..." -ForegroundColor Yellow
        $scriptPath = $PSCommandPath
        if (-not $scriptPath -or -not (Test-Path $scriptPath)) {
            Write-Host " FAIL: Cannot locate script file for hash verification." -ForegroundColor Red
            return $false
        }
        $currentHash = $null
        $retryCount = 0
        while ($retryCount -lt 3 -and -not $currentHash) {
            try {
                $currentHash = (Get-FileHash -Path $scriptPath -Algorithm SHA256).Hash.ToUpper()
            } catch {
                $retryCount++
                if ($retryCount -eq 3) { Write-Host " FAIL: Could not calculate script hash after 3 attempts." -ForegroundColor Red; return $false }
                Start-Sleep -Milliseconds 500
            }
        }
        $hashFileUrl = "$repoBase/releases/download/v$ScriptVersion/strata-avx-installer-$ScriptVersion-ps1.sha256"
        Write-DebugMessage "Downloading hash from: $hashFileUrl"
        try {
            $expectedHashLine = (Get-RemoteText -Url $hashFileUrl)
            if (-not $expectedHashLine) { throw ("hash file could not be downloaded: " + $script:LastDownloadError) }
            $expectedHashLine = $expectedHashLine.TrimStart([char]0xEF, [char]0xBB, [char]0xBF).Trim()
            $expectedHash = $null
            if ($expectedHashLine -match '^([A-Fa-f0-9]{64})\s+(\S+)$') { $expectedHash = $matches[1].ToUpper() }
            elseif ($expectedHashLine -match '^([A-Fa-f0-9]{64})$')     { $expectedHash = $expectedHashLine.ToUpper() }
            if (-not $expectedHash) {
                Write-Host " FAIL: Could not parse hash from file." -ForegroundColor Red
                return $false
            }
            if ($currentHash -eq $expectedHash) {
                Write-Host " Installer hash verification: PASSED" -ForegroundColor Green
                Write-Host ""
                return $true
            } else {
                Write-Host " FAIL: Installer hash verification failed. Hash doesn't match." -ForegroundColor Red
                Write-Host "`n WARNING: The installer file may have been modified or corrupted!" -ForegroundColor Red
                Write-Host " Please download the Installer from the official source:" -ForegroundColor Red
                Write-Host " $repoBase/releases" -ForegroundColor Cyan
                Write-Host ""
                Write-Host " Source: $expectedHash" -ForegroundColor Green
                Write-Host " Actual: $currentHash" -ForegroundColor Red
                return $false
            }
        } catch {
            Write-Wrapped "ERROR: Could not download or parse hash file: $($_.Exception.Message)" 1 'Red'
            Write-Host " Please download the Installer from the official source:" -ForegroundColor Red
            Write-Host " $repoBase/releases" -ForegroundColor Red
            Write-Host ""
            Write-Host " Actual: $currentHash" -ForegroundColor Red
            return $false
        }
    } catch {
        Write-Wrapped "ERROR: Could not verify script hash: $($_.Exception.Message)" 1 'Red'
        return $false
    }
}

# =============================================
# UPDATER VERSION CHECK (Universal Intel style)
# =============================================
function Check-ForUpdaterUpdates {
    try {
        Write-Host " Checking for newer installer version..." -ForegroundColor Yellow
        $latestVersion = (Get-RemoteText -Url $verFileUrl)
        if (-not $latestVersion) { throw "version file unavailable" }
        $latestVersion = $latestVersion.Trim()
        $comparisonResult = Compare-ToolVersions -Version1 $ScriptVersion -Version2 $latestVersion
        if ($comparisonResult -eq 0) {
            Write-Host " Status: Already on latest version." -ForegroundColor Green
            Write-Host ""
            Start-Sleep -Seconds 2
            return $true
        } elseif ($comparisonResult -lt 0) {
            Write-Wrapped "A new version $latestVersion is available (current: $ScriptVersion)." 1 'Yellow'
            if ($Auto -or $Update) {
                Write-Host " Auto/update mode: automatically continuing with current version (Y)." -ForegroundColor Cyan
                return $true
            }
            $continueChoice = Read-Host " Do you want to continue with the current version? (Y/N)"
            if ($continueChoice.Trim().ToUpper() -eq 'Y') { return $true }
            $downloadUrl = "$repoBase/releases/download/v$latestVersion/Strata-AVX-Installer-$latestVersion-Win10-Win11.exe"
            $outputPath = Join-Path ([Environment]::GetFolderPath('UserProfile') + "\Downloads") "Strata-AVX-Installer-$latestVersion-Win10-Win11.exe"
            Write-Wrapped "Downloading new version to: $outputPath" 1 'Yellow'
            try {
                Invoke-WebRequest -Uri $downloadUrl -OutFile $outputPath -UseBasicParsing -ErrorAction Stop
                Write-Host " SUCCESS: New version downloaded successfully." -ForegroundColor Green
                Start-Process -FilePath $outputPath
                exit 100
            } catch {
                Write-Wrapped "ERROR: Failed to download - $($_.Exception.Message)" 1 'Red'
                Write-Wrapped "Please download manually from: $repoBase/releases" 1 'Red'
                return $true
            }
        } else {
            Write-Host " Status: Running a newer version than published ($ScriptVersion)." -ForegroundColor Cyan
            Start-Sleep -Seconds 2
            return $true
        }
    } catch {
        Write-Host " WARNING: Could not check for updates. Continuing..." -ForegroundColor Yellow
        Write-DebugMessage "Update check failed: $($_.Exception.Message)"
        return $true
    }
}

# =============================================
# STRATA VERSION CHOICE AND PERFORMANCE CHECK (strata-performance.md)
# =============================================
# v2026.12.0004: screen 4/7 offers [1] the latest Strata release, [2] the latest version ensuring high performance
# or [3] a version typed by the user. "High performance" = at least 95% of the best Decode 8k in
# data/strata-performance.md for the GPU backend of this PC. The choice is saved in
# <Root>\Strata-data\installer-settings.json and reused by -Update.
$script:PerfThreshold = 0.95
function ConvertTo-InvariantDouble([string]$Text) {
    $d = 0.0
    $clean = ($Text -replace '[^0-9.,-]', '') -replace ',', ''
    if ([double]::TryParse($clean, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$d)) { return $d }
    return $null
}
function Format-Decode([double]$Value) {
    return $Value.ToString('N1', [Globalization.CultureInfo]::InvariantCulture)
}
function Get-StrataPerformance {
    # rows of data/strata-performance.md: Version, Engine, Driver, Runtime, Decode, Prefill (Decode / Prefill are $null for "?")
    param([Parameter(Mandatory)][string]$Url)
    $content = $null
    try {
        $r = Invoke-WebRequest -Uri ($Url + '?t=' + (Get-Date -Format 'yyyyMMddHHmmss')) -UseBasicParsing -TimeoutSec 15 -ErrorAction Stop
        if ($r.Content -is [byte[]]) { $content = [System.Text.Encoding]::UTF8.GetString($r.Content) } else { $content = [string]$r.Content }
    } catch {
        Write-DebugMessage ('strata-performance.md is not available: ' + $_.Exception.Message)
        return @()
    }
    $rows = @()
    foreach ($raw in ($content -split "`r?`n")) {
        $t = $raw.Trim()
        if (-not $t.StartsWith('|')) { continue }
        $cells = @($t.Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
        if ($cells.Count -lt 6) { continue }
        # first cell: 0.2.33 or [0.2.33](release link); the header and the separator row do not match
        $vm = [regex]::Match($cells[0], '^(?:\[(?<v>\d+(?:\.\d+)+)\]\([^)]*\)|(?<w>\d+(?:\.\d+)+))$')
        if (-not $vm.Success) { continue }
        $ver = $vm.Groups['w'].Value
        if ($vm.Groups['v'].Success) { $ver = $vm.Groups['v'].Value }
        $rows += [pscustomobject]@{
            Version = $ver; Engine = $cells[1]; Driver = $cells[2]; Runtime = $cells[3]
            Decode = (ConvertTo-InvariantDouble $cells[4]); Prefill = (ConvertTo-InvariantDouble $cells[5])
        }
    }
    return @($rows)
}
function Get-StrataTags {
    # release tags of the Strata repository as @{ Tag = 'v0.2.36'; Ver = [version] }, or @() when they cannot be read.
    # Screen 4/7 runs before Git is installed (screen 5/7), so without git the GitHub API is used.
    if ($null -ne $script:StrataTagCache) { return @($script:StrataTagCache) }
    $tags = @()
    if (Get-Command git -ErrorAction SilentlyContinue) {
        try {
            foreach ($l in (& git ls-remote --tags --refs $StrataRepo 2>$null)) {
                if ($l -match 'refs/tags/v(\d+\.\d+\.\d+(?:\.\d+)?)$') { $tags += [pscustomobject]@{ Tag = "v$($Matches[1])"; Ver = [version]$Matches[1] } }
            }
        } catch { $tags = @() }
    }
    if ($tags.Count -eq 0 -and $StrataRepo -match 'github\.com/([^/]+)/([^/]+?)(?:\.git)?$') {
        $api = 'https://api.github.com/repos/{0}/{1}/tags?per_page=100&page=' -f $Matches[1], $Matches[2]
        try {
            for ($page = 1; $page -le 5; $page++) {
                $r = Invoke-WebRequest -Uri ($api + $page) -UseBasicParsing -TimeoutSec 15 -Headers @{ 'User-Agent' = 'Strata-AVX-Installer' } -ErrorAction Stop
                $items = @(ConvertFrom-Json ([string]$r.Content))
                foreach ($it in $items) {
                    if ([string]$it.name -match '^v(\d+\.\d+\.\d+(?:\.\d+)?)$') { $tags += [pscustomobject]@{ Tag = "v$($Matches[1])"; Ver = [version]$Matches[1] } }
                }
                if ($items.Count -lt 100) { break }
            }
        } catch { Write-DebugMessage ('Strata tags from the GitHub API: ' + $_.Exception.Message) }
    }
    $script:StrataTagCache = @($tags)
    return @($tags)
}
function Get-PerfRows {
    # rows with a measured Decode 8k for this GPU backend ('cuda' = CUDA, 'hip' = ROCm / HIP)
    param($Rows, [string]$GpuBackend)
    $pattern = '(?i)^CUDA'
    if ($GpuBackend -eq 'hip') { $pattern = '(?i)^(ROCm|HIP)' }
    return @(@($Rows) | Where-Object { $null -ne $_.Decode -and $_.Decode -gt 0 -and $_.Runtime -match $pattern })
}
function Get-PerfTop {
    param($Rows, [string]$GpuBackend)
    $m = @(Get-PerfRows -Rows $Rows -GpuBackend $GpuBackend)
    if ($m.Count -eq 0) { return $null }
    return ($m | Sort-Object @{ Expression = { $_.Decode }; Descending = $true } | Select-Object -First 1)
}
function Get-PerfStatus {
    # Level: high (>= 95% of the best Decode 8k) | low | untested (no row / "?" / other GPU backend / no database)
    param($Rows, [string]$Version, [string]$GpuBackend)
    $top = Get-PerfTop -Rows $Rows -GpuBackend $GpuBackend
    if (-not $top) { return [pscustomobject]@{ Level = 'untested'; Percent = 0; Decode = $null; Top = $null } }
    $row = @(Get-PerfRows -Rows $Rows -GpuBackend $GpuBackend | Where-Object { $_.Version -eq $Version }) | Select-Object -First 1
    if (-not $row) { return [pscustomobject]@{ Level = 'untested'; Percent = 0; Decode = $null; Top = $top } }
    $ratio = [double]$row.Decode / [double]$top.Decode
    if ($ratio -ge $script:PerfThreshold) { return [pscustomobject]@{ Level = 'high'; Percent = [int][math]::Round($ratio * 100); Decode = [double]$row.Decode; Top = $top } }
    # Floor: a result under 95% is never shown as 95%
    return [pscustomobject]@{ Level = 'low'; Percent = [int][math]::Floor($ratio * 100); Decode = [double]$row.Decode; Top = $top }
}
function Get-PerfPick {
    # the NEWEST version with >= 95% of the best Decode 8k (versions without a result are not considered)
    param($Rows, [string]$GpuBackend, $Tags)
    $top = Get-PerfTop -Rows $Rows -GpuBackend $GpuBackend
    if (-not $top) { return $null }
    $known = @(@($Tags) | ForEach-Object { $_.Tag.TrimStart('v') })
    $ok = @(Get-PerfRows -Rows $Rows -GpuBackend $GpuBackend | Where-Object {
        ($_.Decode / $top.Decode) -ge $script:PerfThreshold -and ($known.Count -eq 0 -or $known -contains $_.Version) })
    if ($ok.Count -eq 0) { return $null }
    $best = $ok | Sort-Object @{ Expression = { [version]$_.Version }; Descending = $true } | Select-Object -First 1
    return [pscustomobject]@{ Version = [string]$best.Version; Decode = [double]$best.Decode; Percent = [int][math]::Round(100 * $best.Decode / $top.Decode); Top = $top }
}
function Show-PerfLine {
    # [PERFORMANCE] line: green = High, yellow = Not tested, red = Low
    param([Parameter(Mandatory)]$Status, [bool]$DbAvailable = $true)
    Clear-Live
    $color = 'Yellow'; $text = 'Not tested (check strata-performance.md)'
    if (-not $DbAvailable) { $text = 'Not tested (strata-performance.md could not be read)' }
    if ($Status.Level -eq 'high') { $color = 'Green'; $text = ('High ({0}% of the top result)' -f $Status.Percent) }
    elseif ($Status.Level -eq 'low') { $color = 'Red'; $text = ('Low ({0}% of the top result, use another version instead)' -f $Status.Percent) }
    $prefix = '  [PERFORMANCE] '
    $lines = Split-Wrapped $text ((Get-ConsoleWidth) - $prefix.Length)
    Write-Host $prefix -ForegroundColor $color -NoNewline
    Write-Host $lines[0] -ForegroundColor $color
    for ($k = 1; $k -lt $lines.Count; $k++) { Write-Host ((' ' * $prefix.Length) + $lines[$k]) -ForegroundColor $color }
    Write-Log ('Performance check: ' + $text) -Type $(if ($Status.Level -eq 'high') { 'INFO' } else { 'WARN' }) -NoConsole
}
function Test-StrataVersionInput {
    # a typed version must be a real number, not older than the oldest version of strata-performance.md and an existing release
    param([string]$Text, $Rows, $Tags)
    $v = ([string]$Text).Trim().TrimStart('v', 'V')
    if ($v -notmatch '^\d{1,4}(\.\d{1,4}){1,3}$') { return [pscustomobject]@{ Ok = $false; Version = ''; Message = ("'{0}' is not a version number such as 0.2.34." -f $Text) } }
    $oldest = $null
    foreach ($r in @($Rows)) { $rv = [version]$r.Version; if ($null -eq $oldest -or $rv -lt $oldest) { $oldest = $rv } }
    if ($oldest -and ([version]$v) -lt $oldest) {
        return [pscustomobject]@{ Ok = $false; Version = ''; Message = ('Strata {0} is older than {1}, the oldest version in strata-performance.md. Older versions are not supported.' -f $v, $oldest) }
    }
    $known = @(@($Tags) | ForEach-Object { $_.Tag.TrimStart('v') })
    $source = 'the Strata releases'
    if ($known.Count -eq 0) { $known = @(@($Rows) | ForEach-Object { $_.Version }); $source = 'strata-performance.md' } # release list unreadable: only versions of the database
    if ($known.Count -gt 0 -and $known -notcontains $v) {
        $near = ''
        if ($Tags -and @($Tags).Count -gt 0) { $near = ' Newest releases: ' + ((@($Tags) | Sort-Object Ver -Descending | Select-Object -First 5 | ForEach-Object { $_.Tag.TrimStart('v') }) -join ', ') + '.' }
        return [pscustomobject]@{ Ok = $false; Version = ''; Message = ('Strata {0} does not exist (not found in {1}).{2}' -f $v, $source, $near) }
    }
    return [pscustomobject]@{ Ok = $true; Version = $v; Message = '' }
}
function Get-InstallerSettings([string]$RootDir) {
    $f = Join-Path $RootDir 'Strata-data\installer-settings.json'
    if (-not (Test-Path -LiteralPath $f)) { return $null }
    try { return (Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { return $null }
}
function Save-InstallerSettings {
    param([Parameter(Mandatory)][string]$RootDir, [Parameter(Mandatory)][string]$Mode, [string]$Version = '')
    try {
        $dataPath = Join-Path $RootDir 'Strata-data'
        New-Item -ItemType Directory -Force -Path $dataPath | Out-Null
        $keepVersion = ''
        if ($Mode -eq 'custom') { $keepVersion = $Version }
        $obj = [ordered]@{ strataMode = $Mode; strataVersion = $keepVersion; updated = (Get-Date).ToString('s'); installer = $ScriptVersion }
        [IO.File]::WriteAllText((Join-Path $dataPath 'installer-settings.json'), (ConvertTo-Json -InputObject $obj), (New-Object System.Text.UTF8Encoding($false)))
    } catch { Write-Log ('Could not save installer-settings.json: ' + $_.Exception.Message) -Type 'WARN' }
}
function Select-StrataVersion {
    # Sets $script:StrataMode (latest | performance | custom), $script:StrataPin and $script:StrataPerfPick (version of mode 2).
    # Order: -StrataVersion on the command line, then (-Update / -Yes / -Auto) the saved choice, else the question.
    param([Parameter(Mandatory)][string]$RootDir, [Parameter(Mandatory)][string]$GpuBackend)
    $settings = Get-InstallerSettings $RootDir
    $savedMode = 'latest'; $savedPin = ''
    if ($settings) {
        $sm = [string]$settings.strataMode
        if ($sm -eq 'fastest') { $sm = 'performance' } # the name used by the first build of 2026.12.0004
        if (@('latest', 'performance', 'custom') -contains $sm) { $savedMode = $sm }
        if ($settings.strataVersion) { $savedPin = ([string]$settings.strataVersion).TrimStart('v') }
        if ($savedMode -eq 'custom' -and $savedPin -notmatch '^\d+(\.\d+){1,3}$') { $savedMode = 'latest'; $savedPin = '' }
    }
    $rows = @(Get-StrataPerformance -Url $perfDbUrl)
    $dbOk = ($rows.Count -gt 0)
    $tags = @(Get-StrataTags)
    $latestVer = ''
    if ($tags.Count -gt 0) { $latestVer = ($tags | Sort-Object Ver | Select-Object -Last 1).Tag.TrimStart('v') }
    $pick = Get-PerfPick -Rows $rows -GpuBackend $GpuBackend -Tags $tags
    $script:StrataPerfPick = ''
    if ($pick) { $script:StrataPerfPick = $pick.Version }

    $mode = 'latest'; $pin = ''; $origin = ''
    if ($script:BoundParams.ContainsKey('StrataVersion')) {
        $sv = ([string]$StrataVersion).Trim()
        if ($sv -ieq 'latest') { $mode = 'latest' }
        elseif ($sv -ieq 'performance' -or $sv -ieq 'fastest') { $mode = 'performance' }
        else {
            $chk = Test-StrataVersionInput -Text $sv -Rows $rows -Tags $tags
            if (-not $chk.Ok) { throw ('-StrataVersion: ' + $chk.Message) }
            $mode = 'custom'; $pin = $chk.Version
        }
        $origin = 'command line'
    } elseif ($Update -or $Yes -or $Auto) {
        $mode = $savedMode; $pin = $savedPin
        if ($mode -eq 'custom') {
            $chk = Test-StrataVersionInput -Text $pin -Rows $rows -Tags $tags
            if (-not $chk.Ok) {
                Write-Status warn 'Strata' ('Saved version not used: ' + $chk.Message + ' The latest release is used.')
                $mode = 'latest'; $pin = ''
            }
        }
        if ($settings) { $origin = 'saved choice' } else { $origin = 'default' }
    } else {
        $defNo = @{ latest = 1; performance = 2; custom = 3 }[$savedMode]
        if ($defNo -eq 2 -and -not $pick) { $defNo = 1 }
        Write-Host ''
        Write-Host '  Strata version (the engine is built from this release):' -ForegroundColor Cyan
        Write-Host ''
        $c1 = 'White'; $c2 = 'White'; $c3 = 'White'
        if (-not $pick) { $c2 = 'DarkGray' }
        if ($defNo -eq 1) { $c1 = 'Green' } elseif ($defNo -eq 2) { $c2 = 'Green' } else { $c3 = 'Green' }
        Write-Host '    [1] Latest release' -ForegroundColor $c1
        Write-Host '    [2] The latest version ensuring high performance' -ForegroundColor $c2
        if ($pick) { Write-Host ('        {0} ({2}% of top result, tested sys: Decode 8k {1} t/s)' -f $pick.Version, (Format-Decode $pick.Decode), $pick.Percent) -ForegroundColor $c2 }
        else { Write-Host '        no version with a measured result for this GPU yet (strata-performance.md)' -ForegroundColor $c2 }
        $t3 = '    [3] Specific version (type the number, e.g. 0.2.34)'
        if ($savedPin) { $t3 += (', current: ' + $savedPin) }
        Write-Host $t3 -ForegroundColor $c3
        Write-Host ''
        Write-Wrapped 'High perf = at least 95% of best Decode 8k in strata-performance.md. The choice is remembered: "Update Strata AVX" keeps it. A pinned version stays; the other parts (CUDA / ROCm, packages, tray, benchmark) are still updated.' 2 'Gray'
        Write-Host ''
        while ($true) {
            $in = ([string](Read-Host ('  Choice [Enter = {0}]' -f $defNo))).Trim()
            if (-not $in) { $in = [string]$defNo }
            if ($in -eq '1') { $mode = 'latest'; break }
            if ($in -eq '2') {
                if ($pick) { $mode = 'performance'; break }
                Write-Host '  No version with a measured result for this GPU backend in the database yet.' -ForegroundColor Red
                continue
            }
            if ($in -eq '3') {
                $done = $false
                while (-not $done) {
                    $ask = '  Strata version, e.g. 0.2.34'
                    if ($savedPin) { $ask += (' [Enter = ' + $savedPin + ']') } else { $ask += ' [Enter = back]' }
                    $p = ([string](Read-Host $ask)).Trim()
                    if (-not $p) { $p = $savedPin }
                    if (-not $p) { break }
                    $chk = Test-StrataVersionInput -Text $p -Rows $rows -Tags $tags
                    if ($chk.Ok) { $mode = 'custom'; $pin = $chk.Version; $done = $true }
                    else { Write-Wrapped $chk.Message 2 'Red' }
                }
                if ($done) { break }
                continue
            }
            Write-Host '  Invalid choice.' -ForegroundColor Red
        }
        $origin = 'your choice'
        Write-Host ''
    }
    $script:StrataMode = $mode
    $script:StrataPin = $pin
    $script:PerfShown = $false
    if ($mode -eq 'custom') {
        Write-Status pass 'Strata' ('Version {0} (pinned, {1}); the other components are still updated' -f $pin, $origin)
    } elseif ($mode -eq 'performance') {
        if ($pick) { Write-Status pass 'Strata' ('Latest version ensuring high performance: {0}, Decode 8k {1} t/s, {2}% of the top result ({3})' -f $pick.Version, (Format-Decode $pick.Decode), $pick.Percent, $origin) }
        else { Write-Status warn 'Strata' 'High performance version requested, but strata-performance.md has no measured result for this GPU backend: the latest release is used' }
    } else {
        Write-Status pass 'Strata' ('Latest release ({0})' -f $origin)
        # [1]: is the newest release in the performance chart, and how fast is it?
        if ($latestVer) {
            Show-PerfLine -Status (Get-PerfStatus -Rows $rows -Version $latestVer -GpuBackend $GpuBackend) -DbAvailable $dbOk
            $script:PerfShown = $true
        }
    }
    $script:PerfRows = $rows
}

# =============================================
# MODEL DATABASE (gguf-llms-latest.md)
# =============================================
function Get-ModelDatabase {
    param([string]$Url)
    $content = Get-RemoteText -Url $Url
    if (-not $content) { return $null }

    $tableRows = @{}
    $filesById = @{}
    $currentId = $null

    foreach ($raw in ($content -split "`r?`n")) {
        $line = $raw.Trim()
        if ($line -match '^###\s+([A-Za-z0-9._-]+)\s*$') { $currentId = $matches[1]; continue }
        if ($currentId -and $line -match '^-\s*\[[^\]]+\]\((https?://[^)]+)\)') {
            if (-not $filesById.ContainsKey($currentId)) { $filesById[$currentId] = @() }
            $filesById[$currentId] += $matches[1]
        }
        if ($line -match '^\|\s*(\d+)\*?\s*\|\s*\[(?<title>[^\]]+)\]\((?<site>[^)]+)\)\s*\|\s*(?<id>[A-Za-z0-9._-]+)\s*\|\s*(?<quant>[^|]+?)\s*\|\s*(?<size>[^|]+?)\s*\|\s*(?<params>[^|]+?)\s*\|\s*(?<ctx>[^|]+?)\s*\|\s*\[(?<pub>[^\]]+)\]\([^)]*\)\s*\|\s*(?<files>[^|]+?)\s*\|\s*(?<date>[^|]+?)\s*\|') { # v2026.12.0002: the Model column carries the Hugging Face page link
            $id = $matches['id']
            $tableRows[$id] = [pscustomobject]@{
                No        = [int]$matches[1]
                Title     = $matches['title'].Trim()
                Site      = $matches['site'].Trim() # v2026.12.0002: the model's Hugging Face page, straight from the database
                Id        = $id
                Quant     = $matches['quant'].Trim()
                Size      = $matches['size'].Trim()
                Params    = $matches['params'].Trim()
                Context   = $matches['ctx'].Trim()
                Publisher = $matches['pub'].Trim()
                Date      = $matches['date'].Trim()
                Files     = @()
            }
        }
    }

    $models = @($tableRows.Values | Sort-Object No)
    foreach ($m in $models) {
        if ($filesById.ContainsKey($m.Id)) { $m.Files = @($filesById[$m.Id]) }
    }
    Write-DebugMessage "Parsed $($models.Count) model(s) from $Url"
    return $models
}

function Get-BuiltInModelDatabase {
    return @(
        [pscustomobject]@{ No = 1; Title = 'Qwen4 35B-A3B (IQ4_XS)'; Site = 'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF'; Id = 'qwen4-35b-a3b'; Quant = 'UD-IQ4_XS'; Size = '32.0 GB'; Params = '35B (3B active)'; Context = '262K'; Publisher = 'unsloth'; Date = ''; # v2026.12.0002: Site for the offline fallback
            Files = @(
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00002-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-BF16.gguf') },
        [pscustomobject]@{ No = 2; Title = 'Qwen4 35B-A3B Abliterated (IQ4_XS)'; Site = 'https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF'; Id = 'qwen4-35b-a3b-abliterated'; Quant = 'UD-IQ4_XS'; Size = '32.0 GB'; Params = '35B (3B active)'; Context = '262K'; Publisher = 'SC117'; Date = ''; # v2026.12.0002: Site for the offline fallback
            Files = @(
                'https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00001-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00002-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-BF16.gguf') }
    )
}

function Test-ModelInstalled {
    # A model counts as installed when its trunk view and expert pack are already prepared.
    param([string]$RootDir, [string]$Id)
    if ($Id -match '^(?i)deepseek-v4') { # v2026.12.0009
        return (Test-Path -LiteralPath (Join-Path $RootDir ('Strata-data\deepseek41\' + $DsModelFile))) -and
            (@(Get-ChildItem -Path (Join-Path $RootDir 'DeepSeek-*\deepseek41.json') -ErrorAction SilentlyContinue).Count -gt 0)
    }
    if ($Id -match '^(?i)muse-glimmer') { # v2026.12.0007
        return (Test-Path -LiteralPath (Join-Path $RootDir ('Strata-data\glimmer\' + $GlimmerModelFile))) -and
            (@(Get-ChildItem -Path (Join-Path $RootDir 'Glimmer-*\glimmer.json') -ErrorAction SilentlyContinue).Count -gt 0)
    }
    if ($Id -match '^(?i)nemochonk') { # v2026.12.0005: model file in Strata-data\nemochonk and a run config
        return (Test-Path -LiteralPath (Join-Path $RootDir ('Strata-data\nemochonk\' + $NemoModelFile))) -and
            (@(Get-ChildItem -Path (Join-Path $RootDir 'NemoChonk-*\nemochonk.json') -ErrorAction SilentlyContinue).Count -gt 0)
    }
    $trunk = Join-Path $RootDir ('Strata-data\models\' + $Id + '\trunk40-' + $Id + '.gguf')
    $pack  = Join-Path $RootDir ('Strata-data\packs\' + $Id + '\native_experts.txt')
    return (Test-Path -LiteralPath $trunk) -and (Test-Path -LiteralPath $pack)
}

function New-OtherModelObject { # v2026.12.0002: R2 (helper of Get-OtherModels: builds the model object)
    # v2026.12.0002 (R2): role mapping and the object shape; $null when there is no usable trunk file
    param([string]$Id, [string]$FolderName, [string]$SourceRoot, $Ggufs, $SourceFiles, [string]$SharedDir)
    # shard 1 (trunk): the -00001-of- file, else the largest non-mmproj, non-ngram file; no candidate: skip
    $shard1 = $Ggufs | Where-Object { $_.Name -match '-00001-of-\d+\.gguf$' } | Select-Object -First 1
    if (-not $shard1) {
        $shard1 = $Ggufs | Where-Object { ($_.Name -notmatch '^mmproj') -and ($_.Name -notmatch '(?i)ngram') } |
            Sort-Object Length -Descending | Select-Object -First 1
    }
    if (-not $shard1) { return $null }
    # shard 2 (PLE); the ngram file is the fallback, only when there is no -00002-of- file
    $shard2 = $Ggufs | Where-Object { $_.Name -match '-00002-of-\d+\.gguf$' } | Select-Object -First 1
    $pleFile = $shard2
    if (-not $pleFile) { $pleFile = $Ggufs | Where-Object { $_.Name -match '(?i)ngram' } | Select-Object -First 1 }
    # PleName is RELATIVE to the model folder (e.g. 'ngram\foo.gguf'); the install path (R6)
    # lists _other files with relative names, so the existing PleName match keeps working
    $pleName = ''
    if ($pleFile) { $pleName = $pleFile.FullName.Substring($SourceRoot.Length).TrimStart('\') }
    # mmproj: in the model folder, else in models\_shared, else it will be downloaded into _shared (R6)
    $mmprojPath = ''; $mmprojSource = ''; $needsMmproj = $false
    $mmproj = $Ggufs | Where-Object { $_.Name -match '^mmproj' } | Select-Object -First 1
    if ($mmproj) { $mmprojPath = $mmproj.FullName; $mmprojSource = 'model' }
    else {
        $sharedMm = @(Get-ChildItem -LiteralPath $sharedDir -Filter 'mmproj*.gguf' -File -ErrorAction SilentlyContinue) | Select-Object -First 1
        if ($sharedMm) { $mmprojPath = $sharedMm.FullName; $mmprojSource = 'shared' }
        else { $needsMmproj = $true }
    }
    # quantization from the shard 1 file name, else 'custom'
    $quant = 'custom'
    $qm = [regex]::Match($shard1.Name, '(?i)((?:UD-)?(?:IQ|Q)\d[A-Z0-9_]*?(?:_[A-Z0-9]+)*)')
    if ($qm.Success) { $quant = $qm.Value }
    # title: the folder name with runs of - and _ replaced by spaces, trimmed; the quantization
    # suffix is moved into brackets, like the database titles: "Qwen4 35B A3B GSQ RCO (IQ3_XXS)"
    $title = ($FolderName -replace '[-_]+', ' ').Trim()
    $tqm = [regex]::Match($FolderName, '(?i)((?:UD-)?(?:IQ|Q)\d[A-Z0-9_]*?(?:_[A-Z0-9]+)*)')
    if ($tqm.Success) {
        $stripped = (($FolderName -replace [regex]::Escape($tqm.Value), '') -replace '[-_]+', ' ').Trim(' -') # v2026.12.0002: quant moves to brackets
        if ($stripped) { $title = $stripped + ' (' + $quant + ')' }
    }
    $sizeBytes = [int64](($Ggufs | Measure-Object -Property Length -Sum).Sum)
    return [pscustomobject]@{
        No = 0; Title = $title; Id = $Id; Quant = $quant; Tag = ''
        Size = (Format-Size ([double]$sizeBytes)); Params = 'n/a'; Context = 'n/a'; Publisher = ''; Date = ''; Files = @()
        Local = $true
        PleName = $pleName
        MmprojName = $(if ($mmprojPath) { Split-Path $mmprojPath -Leaf } else { '' })
        MaxContext = ''
        Port = 0
        MmprojPath = $mmprojPath      # v2026.12.0002: R2 absolute path of the mmproj file
        MmprojSource = $mmprojSource  # v2026.12.0002: R2 'model' | 'shared' | ''
        NeedsMmproj = $needsMmproj    # v2026.12.0002: R2 true = the install path downloads the default mmproj into _shared
        SourceFiles = @($SourceFiles) # v2026.12.0002: the files in _other (@{ Path; Name }); the install path stages them into the model folder (R6)
    }
}

function Get-OtherModels { # v2026.12.0002: R2 new function
    # v2026.12.0002 (R2): models found in <Root>\Strata-data\models\_other that are not installed
    # yet: the model folders (_other\<model-id>\) and the GGUF files placed loose in _other (the
    # shards of one model share the prefix in front of -0000N-of-). The object carries exactly the
    # fields Get-InstalledModels returns, plus MmprojPath / MmprojSource / NeedsMmproj / SourceFiles.
    param([Parameter(Mandatory)][string]$RootDir, [switch]$IncludeInstalled) # v2026.12.0002: the [O] list may show installed models (information only)
    $otherRoot = Join-Path $RootDir 'Strata-data\models\_other'
    if (-not (Test-Path -LiteralPath $otherRoot)) { return @() }
    $sharedDir = Join-Path $RootDir 'Strata-data\models\_shared'
    $result = @()
    # v2026.12.0005: the NemoChonk GGUF is one file, loose or in any subfolder; it never enters the Qwen4 grouping
    $nemoFile = Get-ChildItem -LiteralPath $otherRoot -Recurse -File -Filter $NemoModelFile -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($nemoFile) {
        $isInstalled = Test-ModelInstalled -RootDir $RootDir -Id $NemoId
        if ($IncludeInstalled -or -not $isInstalled) {
            $obj = [pscustomobject]@{
                No = 0; Title = $NemoTitle; Id = $NemoId; Quant = 'IQ2_XXS'; Tag = ''
                Size = (Format-Size ([double]$nemoFile.Length)); Params = 'n/a'; Context = 'n/a'; Publisher = ''; Date = ''; Files = @()
                Local = $true; PleName = ''; MmprojName = ''; MaxContext = ''; Port = 0
                MmprojPath = ''; MmprojSource = ''; NeedsMmproj = $false; SourceFiles = @()
            }
            if ($isInstalled) { $obj | Add-Member -NotePropertyName Installed -NotePropertyValue $true -Force }
            $result += ,$obj
        }
    }
    $gliFile = Get-ChildItem -LiteralPath $otherRoot -Recurse -File -Filter $GlimmerModelFile -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($gliFile) { # v2026.12.0007
        $isInstalled = Test-ModelInstalled -RootDir $RootDir -Id $GlimmerId
        if ($IncludeInstalled -or -not $isInstalled) {
            $obj = [pscustomobject]@{
                No = 0; Title = $GlimmerTitle; Id = $GlimmerId; Quant = 'IQ3_XXS'; Tag = ''
                Size = (Format-Size ([double]$gliFile.Length)); Params = 'n/a'; Context = 'n/a'; Publisher = ''; Date = ''; Files = @()
                Local = $true; PleName = ''; MmprojName = ''; MaxContext = ''; Port = 0
                MmprojPath = ''; MmprojSource = ''; NeedsMmproj = $false; SourceFiles = @()
            }
            if ($isInstalled) { $obj | Add-Member -NotePropertyName Installed -NotePropertyValue $true -Force }
            $result += ,$obj
        }
    }
    # v2026.12.0009: DeepSeek - listed when all five shards are in _other (any subfolder)
    $dsFound = @(Get-ChildItem -LiteralPath $otherRoot -Recurse -File -Filter ($DsModelFile -replace '00001-of', '*-of') -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty Name -Unique)
    if ($dsFound.Count -eq 5) {
        $isInstalled = Test-ModelInstalled -RootDir $RootDir -Id $DsId
        if ($IncludeInstalled -or -not $isInstalled) {
            $obj = [pscustomobject]@{
                No = 0; Title = $DsTitle; Id = $DsId; Quant = 'IQ1_S'; Tag = ''
                Size = '223.5 GB'; Params = 'n/a'; Context = 'n/a'; Publisher = ''; Date = ''; Files = @()
                Local = $true; PleName = ''; MmprojName = ''; MaxContext = ''; Port = 0
                MmprojPath = ''; MmprojSource = ''; NeedsMmproj = $false; SourceFiles = @()
            }
            if ($isInstalled) { $obj | Add-Member -NotePropertyName Installed -NotePropertyValue $true -Force }
            $result += ,$obj
        }
    }
    foreach ($d in @(Get-ChildItem -LiteralPath $otherRoot -Directory | Sort-Object Name)) {
        $id = $d.Name
        $isInstalled = Test-ModelInstalled -RootDir $RootDir -Id $id
        if ($isInstalled -and -not $IncludeInstalled) { continue } # v2026.12.0002: R2 skip installed folders
        $ggufs = @(Get-ChildItem -LiteralPath $d.FullName -Recurse -Filter '*.gguf' -File |
            Where-Object { $_.Name -notlike 'trunk40-*' -and $_.Name -notmatch '(?i)nemochonk|muse-glimmer|deepseek-v4' } | Sort-Object Name)
        if ($ggufs.Count -eq 0) { continue }
        $sourceFiles = @($ggufs | ForEach-Object { [pscustomobject]@{ Path = $_.FullName; Name = $_.FullName.Substring($d.FullName.Length).TrimStart('\') } })
        $obj = New-OtherModelObject -Id $id -FolderName $d.Name -SourceRoot $d.FullName -Ggufs $ggufs -SourceFiles $sourceFiles -SharedDir $sharedDir
        if ($obj) { if ($isInstalled) { $obj | Add-Member -NotePropertyName Installed -NotePropertyValue $true -Force }; $result += ,$obj }
    }
    # v2026.12.0002: GGUF files placed loose directly in _other - the shards of one model share the
    # prefix in front of -0000N-of- (e.g. Model-X-IQ3_XXS-00001-of-00002.gguf and ...-00002-of-...)
    $loose = @(Get-ChildItem -LiteralPath $otherRoot -Filter '*.gguf' -File | Where-Object { $_.Name -notlike 'trunk40-*' -and $_.Name -notmatch '(?i)nemochonk|muse-glimmer|deepseek-v4' } | Sort-Object Name)
    $groups = [ordered]@{}
    $attached = @()
    foreach ($f in $loose) {
        if ($f.Name -match '^(.+)-0000\d+-of-\d+\.gguf$') {
            $key = $Matches[1]
            if (-not $groups.Contains($key)) { $groups[$key] = @() }
            $groups[$key] += $f
        } else {
            $attached += $f # mmproj / ngram / other sidecars: attached to the only group below, if there is one
        }
    }
    if ($attached.Count -gt 0) {
        if ($groups.Count -eq 1) {
            $onlyKey = @($groups.Keys)[0]
            $groups[$onlyKey] = @($groups[$onlyKey]) + $attached
        } else {
            foreach ($f in $attached) { Write-Status warn '_other' ('"{0}" is not a shard file; put it into an _other\<model-id>\ folder - skipped' -f $f.Name) }
        }
    }
    foreach ($key in @($groups.Keys)) {
        $id = $key
        $isInstalled = Test-ModelInstalled -RootDir $RootDir -Id $id
        if ($isInstalled -and -not $IncludeInstalled) { continue }
        $ggufs = @($groups[$key])
        $sourceFiles = @($ggufs | ForEach-Object { [pscustomobject]@{ Path = $_.FullName; Name = $_.Name } })
        $obj = New-OtherModelObject -Id $id -FolderName $id -SourceRoot $otherRoot -Ggufs $ggufs -SourceFiles $sourceFiles -SharedDir $sharedDir
        if ($obj) { if ($isInstalled) { $obj | Add-Member -NotePropertyName Installed -NotePropertyValue $true -Force }; $result += ,$obj }
    }
    return @($result)
}

function Set-AllModelsContext {
    # Rewrites --max-context in EVERY run config of every installed model (all build folders),
    # so one -Context value applies to all models, not only the ones selected for this run.
    param([string]$RootDir, [int]$ContextTokens)
    $modelsDir = Join-Path $RootDir 'Strata-data\models'
    if (-not (Test-Path -LiteralPath $modelsDir)) { return 0 }
    $builds = @(Get-ChildItem -LiteralPath $RootDir -Directory -Filter 'Strata-*-avx-*' -ErrorAction SilentlyContinue)
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $changed = 0
    foreach ($d in @(Get-ChildItem -LiteralPath $modelsDir -Directory | Where-Object { $_.Name -ne '_shared' })) {
        foreach ($cf in @($builds | ForEach-Object { Join-Path $_.FullName ($d.Name + '.json') } | Where-Object { Test-Path -LiteralPath $_ })) {
            try {
                $j = Get-Content -LiteralPath $cf -Raw -Encoding UTF8 | ConvertFrom-Json
                foreach ($key in @('args', 'args_written')) {
                    if (-not $j.PSObject.Properties[$key]) { continue }
                    $a = @($j.$key)
                    $i = [Array]::IndexOf($a, '--max-context')
                    if ($i -ge 0 -and ($i + 1) -lt $a.Count) { $a[$i + 1] = [string]$ContextTokens } else { $a += @('--max-context', [string]$ContextTokens) }
                    $j.$key = $a
                }
                [IO.File]::WriteAllText($cf, ($j | ConvertTo-Json -Depth 10), $utf8)
                $changed++
            } catch { Write-Log ('Context rewrite failed for {0}: {1}' -f $cf, $_.Exception.Message) }
        }
    }
    return $changed
}

function Get-CurrentContext([string]$RootDir) {
    # --max-context of the newest run config of any installed model; 0 = none yet
    $modelsDir = Join-Path $RootDir 'Strata-data\models'
    if (-not (Test-Path -LiteralPath $modelsDir)) { return 0 }
    $builds = @(Get-ChildItem -LiteralPath $RootDir -Directory -Filter 'Strata-*-avx-*' -ErrorAction SilentlyContinue)
    $configs = foreach ($d in @(Get-ChildItem -LiteralPath $modelsDir -Directory | Where-Object { $_.Name -ne '_shared' })) {
        foreach ($b in $builds) {
            $f = Join-Path $b.FullName ($d.Name + '.json')
            if (Test-Path -LiteralPath $f) { Get-Item -LiteralPath $f }
        }
    }
    foreach ($f in @($configs | Sort-Object LastWriteTime -Descending)) {
        try {
            $a = @((Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json).args)
            $i = [Array]::IndexOf($a, '--max-context')
            if ($i -ge 0 -and ($i + 1) -lt $a.Count) { return [int]$a[$i + 1] }
        } catch { }
    }
    return 0
}

function Format-TokenCount([int]$Tokens) {
    if ($Tokens % 1048576 -eq 0) { return ([string]($Tokens / 1048576)) + 'M' }
    return ([string][math]::Round($Tokens / 1024)) + 'K'
}

function Select-ContextSize([int]$Default) {
    $values = @(65536, 131072, 196608, 262144, 393216, 524288, 655360, 786432, 917504, 1048576)
    $ramText = ''
    try { $ramText = ' This PC has {0} GB of RAM.' -f [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB) } catch { }
    Write-Host ''
    Write-Host '  Context window (tokens), used by all installed models:' -ForegroundColor Cyan
    Write-Host ''
    for ($i = 0; $i -lt $values.Count; $i++) {
        $color = if ($values[$i] -eq $Default) { 'Green' } else { 'White' }
        Write-Host ('    [{0}] {1}' -f ($i + 1), (Format-TokenCount $values[$i])) -ForegroundColor $color
    }
    Write-Host '    [C] Custom (8192 - 1048576)' -ForegroundColor White
    Write-Host ''
    Write-Host ('  Recommended (estimates).' + $ramText) -ForegroundColor Gray
    Write-Host ''
    foreach ($line in @('16 GB RAM          64K', '24 GB RAM          128K', '32 GB RAM          256K - 512K',
                        '48 GB RAM          512K - 768K', '64 GB RAM or more  up to 1M')) {
        Write-Host ('    ' + $line) -ForegroundColor DarkGray
    }
    Write-Host ''
    Write-Wrapped 'Too large a context makes Windows swap to disk and the model gets much slower. It can be changed later in the tray menu [CONTEXT].' 2 'Yellow'
    Write-Host ''
    while ($true) {
        $in = ([string](Read-Host ('  Choice [Enter = {0}]' -f (Format-TokenCount $Default)))).Trim()
        if (-not $in) { return $Default }
        if ($in -match '^\d{1,2}$' -and [int]$in -ge 1 -and [int]$in -le $values.Count) { return $values[[int]$in - 1] }
        if ($in -ieq 'C') {
            $t = ([string](Read-Host '  Tokens (8192 - 1048576)')).Trim()
            if ($t -match '^\d{4,7}$' -and [int]$t -ge 8192 -and [int]$t -le 1048576) { return [int]$t }
        }
        Write-Host '  Invalid choice.' -ForegroundColor Red
    }
}

function Resolve-ModelSelection {
    param([array]$Models, [string]$Selector, [double]$FreeGb = -1, [string]$Drive = '')
    if (-not $Selector) {
        if ($Auto) {
            Write-Host " Auto mode: selecting the default model (No. 1: $($Models[0].Title))." -ForegroundColor Cyan
            return @($Models[0])
        }
        Write-Host '      Number | Model | Author | Date | (Installed models are green)' -ForegroundColor Yellow
        Write-Host '      Quantization | Download size | Parameters | Context (Max)' -ForegroundColor DarkGray
        Write-Host ''
        foreach ($m in $Models) {
            $lineColor = if (Test-ModelInstalled -RootDir $Root -Id $m.Id) { 'Green' } else { 'White' }
            $prefix = '  [{0}] ' -f $m.No
            # the quantization in brackets is left out here: it opens the next line
            $head = $prefix + ($m.Title -replace '\s*\([^()]*\)\s*$', '')
            $by = (@($m.Publisher, $m.Date) | Where-Object { $_ }) -join ' | '
            if (-not $by) { Write-Host $head -ForegroundColor $lineColor }
            elseif (($head.Length + 3 + $by.Length) -le (Get-ConsoleWidth)) { Write-Host ($head + ' | ' + $by) -ForegroundColor $lineColor }
            else {
                # too long for one line: author and date go under the title
                Write-Host $head -ForegroundColor $lineColor
                Write-Host ((' ' * $prefix.Length) + $by) -ForegroundColor $lineColor
            }
            $parts = @($m.Quant, $m.Size, $m.Params, $m.Context) | Where-Object { $_ }
            Write-Wrapped ($parts -join ' | ') $prefix.Length 'Gray'
            Write-Host ''
        }
        Write-Wrapped 'Each model is about 30 GB to download. The free space of the install drive is checked after your choice.' 2 'Yellow'
        Write-Host ''
        while ($true) {
            $selected = @()
            $valid = $true
            # Write-Host + ReadLine (instead of Read-Host) so the line ends in exactly one colon:
            # some hosts append their own prompt punctuation to Read-Host, giving "all::"
            # v2026.12.0002: the prompt is split over two short lines so it never wraps;
            # only the last line ends with the colon and swallows the typed answer
            Write-Host '  Model numbers (1, 2, 5 or 1-8), [A] all models, [O] scan _other folder,' -ForegroundColor Cyan # v2026.12.0002
            Write-Host '  [R] reinstall all installed models, [S] skip the models:' -ForegroundColor Cyan -NoNewline # v2026.12.0002
            $line = [Console]::ReadLine()
            if ($null -eq $line) { throw 'No input available (the console is closed or redirected). Use -Model to select the models.' }
            $answer = ([string]$line).Trim()
            $skipModels = $false
            $reinstallPick = $false
            if ([string]::IsNullOrWhiteSpace($answer)) {
                # no default: an empty answer is not a choice
                Write-Host '  Type numbers (e.g. 1, 2, 5 or a range like 1-8), A, O, R or S.' -ForegroundColor Red # v2026.12.0002
                Write-Host '' # v2026.12.0002: blank line before the prompt appears again
                continue
            }
            if ($answer -match '^(skip|s)$') {
                # [S] skip: Strata AVX is prepared without models; models are added by running the installer again
                $skipModels = $true
                $selected = @()
                Write-Host ''
                Write-Host '  No models now: only Strata AVX (engine, tools, tray menu) is prepared.' -ForegroundColor Yellow
                Write-Host '  Add models later: run this installer again or use "Configure Strata AVX" in the tray menu.' -ForegroundColor Yellow
            } elseif ($answer -match '^(other|_other|o)$') { # v2026.12.0002: R3 new [O] option
                # v2026.12.0002 (R3): scan models\_other - model folders that are already on disk
                # v2026.12.0002: models that are already installed are listed for information only
                $allOthers = @(Get-OtherModels -RootDir $Root -IncludeInstalled)
                $otherModels = @($allOthers | Where-Object { -not ($_.PSObject.Properties['Installed'] -and $_.Installed) })
                foreach ($io in @($allOthers | Where-Object { $_.PSObject.Properties['Installed'] -and $_.Installed })) {
                    Write-Host ('  Already installed: ' + $io.Title) -ForegroundColor DarkGray # v2026.12.0002: the trailing note is dropped
                }
                if ($otherModels.Count -eq 0) {
                    if (@($allOthers).Count -gt 0) {
                        Write-Host '  Nothing new to install from _other: everything has been installed.' -ForegroundColor Yellow # v2026.12.0002: shorter wording
                        Write-Host '' # v2026.12.0002: one blank line before the prompt appears again
                    } else {
                        Write-Host '  No usable models found in Strata-data\models\_other (model folders or -0000N-of- shard files).' -ForegroundColor Red
                    }
                    continue
                }
                Write-Host ''
                Write-Host '  Models in _other (already on disk, no download):' -ForegroundColor Yellow
                for ($i = 0; $i -lt $otherModels.Count; $i++) {
                    $om = $otherModels[$i]
                    Write-Host ('  [{0}] {1}  ({2}, {3})' -f ($i + 1), $om.Title, $om.Quant, $om.Size) -ForegroundColor White
                    # v2026.12.0002: PLE and mmproj on their own lines, one fact per line
                    if ($om.PleName) { Write-Host ('      PLE: ' + $om.PleName) -ForegroundColor DarkGray }
                    if ($om.MmprojPath) { Write-Host ('      mmproj: ' + (Split-Path $om.MmprojPath -Leaf) + ' (' + $om.MmprojSource + ')') -ForegroundColor DarkGray }
                    elseif ($om.NeedsMmproj) { Write-Host '      will download mmproj into _shared' -ForegroundColor DarkGray }
                }
                Write-Host ''
                Write-Host '  Number(s) to install, [A] for all from _other:' -ForegroundColor Cyan -NoNewline
                $otherLine = [Console]::ReadLine()
                if ($null -eq $otherLine) { throw 'No input available (the console is closed or redirected). Use -Model other to select the models.' }
                $otherAnswer = ([string]$otherLine).Trim()
                if ($otherAnswer -match '^(all|a|\*)$') {
                    $selected = $otherModels
                } else {
                    $valid = $true; $selected = @()
                    foreach ($token in ($otherAnswer -split '[,;]')) {
                        $token = $token.Trim()
                        if (-not $token) { continue }
                        if ($token -match '^\d+$' -and [int]$token -ge 1 -and [int]$token -le $otherModels.Count) { $selected += $otherModels[[int]$token - 1] }
                        else { $valid = $false; break }
                    }
                    if (-not $valid -or $selected.Count -eq 0) { Write-Host '  Invalid selection.' -ForegroundColor Red; continue }
                }
                $reinstallPick = $true # v2026.12.0002: R3 the files are on disk, the free-space check is skipped
            } elseif ($answer -match '^(all|a|\*)$') {
                $selected = @($Models | Where-Object { $_.Id -notmatch '^(?i)deepseek-v4' }) # v2026.12.0009: DeepSeek only by its number
            } elseif ($answer -match '^(r|reinstall)$') {
                # [R] reinstall: every model of the list that is already installed is set up again
                # (the files on disk are re-verified, the trunk view and the expert pack are rebuilt)
                $already = @($Models | Where-Object { Test-ModelInstalled -RootDir $Root -Id $_.Id })
                if ($already.Count -eq 0) {
                    Write-Host '  No installed model found in the list - installing every model instead.' -ForegroundColor Yellow
                    $selected = @($Models | Where-Object { $_.Id -notmatch '^(?i)deepseek-v4' })
                } else {
                    $reinstallPick = $true
                    $selected = $already
                    # one model per line, so the list stays readable (it can hold up to nine titles)
                    Write-Host ''
                    Write-Host '  Reinstall:' -ForegroundColor Yellow
                    foreach ($a in $already) { Write-Host ('  - ' + $a.Title) -ForegroundColor Yellow }
                }
            } else {
                foreach ($token in ($answer -split '[,;]')) {
                    $token = $token.Trim()
                    if (-not $token) { continue }
                    # v2026.12.0002: a range like 1-8 selects every model with a number in between
                    if ($token -match '^(\d+)\s*-\s*(\d+)$') {
                        $from = [int]$Matches[1]; $to = [int]$Matches[2]
                        if ($from -gt $to) { $t = $from; $from = $to; $to = $t }
                        foreach ($n in $from..$to) {
                            $hit = $Models | Where-Object { $_.No.ToString() -eq [string]$n } | Select-Object -First 1
                            if ($hit) { $selected += $hit }
                        }
                        continue
                    }
                    $hit = $Models | Where-Object { ($_.No.ToString() -eq $token) -or ($_.Id -ieq $token) }
                    if ($hit) { $selected += $hit } else { $valid = $false; break }
                }
            }
            if (-not $valid -or ($selected.Count -eq 0 -and -not $skipModels)) {
                Write-Host '  Invalid selection. Type numbers (1, 2, 5 or 1-8), A, O, R or S.' -ForegroundColor Red # v2026.12.0002
                Write-Host '' # v2026.12.0002: blank line before the prompt appears again
                continue
            }
            # free space for what was chosen: 18 GB for CUDA and the engine plus the downloads
            # (a reinstall only re-verifies the files that are on disk)
            if ($FreeGb -ge 0 -and -not $Force) {
                $sum = 0.0
                if (-not $reinstallPick) { foreach ($sm in $selected) { $sum += (ConvertTo-Gb $sm.Size) } } # v2026.12.0002: invariant parser, unit aware
                $need = 18 + $sum
                if ($need -gt $FreeGb) {
                    Write-Host ''
                    Write-Host ('  Not enough space: needs ~{0:N0} GB, only {1:N0} GB free on {2}.' -f $need, $FreeGb, $Drive) -ForegroundColor Red
                    Write-Host '  Choose fewer models (or [S]), or press Ctrl+C and start again with another install folder.' -ForegroundColor Yellow
                    Write-Host ''
                    $valid = $false
                    continue
                }
            }
            if ($reinstallPick) { $script:Reinstall = $true }
            if ($skipModels) { $script:SkipModels = $true }
            break
        }
        return @($selected | Sort-Object No, Id -Unique) # v2026.12.0002: R3 _other models share No = 0, Id keeps them apart
    }
    # -Model parameter
    $selected = @()
    if ($Selector -match '^(all|both|\*)$') { return @($Models | Where-Object { $_.Id -notmatch '^(?i)deepseek-v4' }) } # v2026.12.0009: DeepSeek only on request
    # v2026.12.0002 (R4): -Model other installs the model folders found in models\_other
    if ($Selector -match '^(other|_other)$') {
        $otherModels = @(Get-OtherModels -RootDir $Root)
        if ($otherModels.Count -eq 0) { throw "No usable models found in $Root\Strata-data\models\_other (model folders or -0000N-of- shard files)." }
        return $otherModels
    }
    foreach ($token in ($Selector -split '[,;]')) {
        $token = $token.Trim()
        if (-not $token) { continue }
        $hit = $Models | Where-Object { ($_.No.ToString() -eq $token) -or ($_.Id -ieq $token) }
        if (-not $hit) { throw "Model '$token' is not in the database (available: $(($Models | ForEach-Object { $_.Id }) -join ', '))." }
        $selected += $hit
    }
    return @($selected | Sort-Object No -Unique)
}

# =============================================
# CUSTOM MODELS FROM A HUGGING FACE URL
# =============================================
function Resolve-CustomModel {
    # Accepts https://huggingface.co/<repo>, .../tree/main/<folder> or a direct .../<file>.gguf URL.
    param([Parameter(Mandatory)][string]$Url)
    $u = ($Url.Trim() -replace '/tree/main/', '/' -replace '/blob/main/', '/' -replace '/resolve/main/', '/')
    if ($u -notmatch '^https://huggingface\.co/(?<repo>[^/?#]+/[^/?#]+)/?(?<rest>.*)$') {
        throw "Unsupported Hugging Face URL: $Url (expected https://huggingface.co/<repo>, or .../<folder>/<file>.gguf)."
    }
    $repo = $matches['repo']; $rest = $matches['rest'].Trim('/')
    if ($rest -and $rest -notmatch '\.gguf$') { throw ("'$rest' is not a .gguf file. Point the URL at a folder or a .gguf file.") }
    $leaf   = if ($rest) { Split-Path $rest -Leaf } else { '' }
    $folder = if ($rest -and -not $leaf) { $rest } elseif ($leaf) { Split-Path $rest -Parent } else { '' }
    $apiUrl = "https://huggingface.co/api/models/$repo/tree/main"
    if ($folder) { $apiUrl += '/' + $folder }
    try { $items = @((Invoke-RestMethod -Uri $apiUrl -UseBasicParsing)) } catch { throw ("Cannot read the file list of $repo from Hugging Face ($($_.Exception.Message)).") }
    $ggufs = @($items | Where-Object { $_.type -eq 'file' -and $_.path -match '\.gguf$' })
    if ($leaf) {
        $hit = @($ggufs | Where-Object { $_.path -eq $rest })
        if ($hit.Count -eq 0) { throw ("'$rest' not found in $repo.") }
        $ggufs = $hit
    } else {
        $ggufs = @($ggufs | Where-Object { $_.path -notmatch '(^|/)mmproj' })
        if ($ggufs.Count -eq 0) { throw ("No .gguf files in $repo/$folder. Point the URL at the folder (or file) that holds the model.") }
    }
    $totalBytes = [int64](($ggufs | Measure-Object -Property size -Sum).Sum)
    $slug = ((($repo + $(if ($folder) { '-' + $folder } else { '' }))) -replace '[^A-Za-z0-9._-]+', '-').Trim('-').ToLower()
    return [pscustomobject]@{
        No = 0; Title = ($repo + $(if ($folder) { (' / ' + $folder) } else { '' })); Id = ('hf-' + $slug)
        Quant = 'custom'; Size = (Format-Size ([double]$totalBytes)); Params = 'n/a'; Context = 'n/a'
        Publisher = ($repo.Split('/')[0]); Date = ''
        Files = @($ggufs | ForEach-Object { "https://huggingface.co/$repo/resolve/main/$($_.path)" })
    }
}

# =============================================
# HUGGING FACE HELPERS
# =============================================
function Get-HfEntryByUrl {
    param([Parameter(Mandatory)][string]$Url)
    # https://huggingface.co/<repo>/resolve/main/<path>
    if ($Url -notmatch '^https://huggingface\.co/(?<repo>[^/]+/[^/]+)/resolve/main/(?<path>.+)$') {
        throw "Unsupported Hugging Face URL: $Url"
    }
    $repo = $matches['repo']; $path = $matches['path']
    $folder = Split-Path $path -Parent
    if ($folder -eq '.') { $folder = '' }
    $apiUrl = "https://huggingface.co/api/models/$repo/tree/main"
    if ($folder) { $apiUrl += "/$folder" }
    try { $items = Invoke-RestMethod -Uri $apiUrl -UseBasicParsing } catch { throw ("Cannot read the file list of $repo/$folder from Hugging Face ($($_.Exception.Message)).") }
    $leaf = Split-Path $path -Leaf
    $hit = @(@($items) | Where-Object { $_.type -eq 'file' -and $_.path -eq $path })
    if ($hit.Count -eq 0) { throw ("File '$path' not found in $repo.") }
    $e = $hit[0]
    $sha = $null; $size = [int64]$e.size
    if ($e.lfs) { $sha = [string]$e.lfs.oid; $size = [int64]$e.lfs.size }
    return [pscustomobject]@{ Repo = $repo; Name = $leaf; Size = $size; Sha = $sha; Url = $Url }
}
function Test-FileVerified($Path, $Entry) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    if ((Get-Item -LiteralPath $Path).Length -ne $Entry.Size) { return $false }
    if (-not $Entry.Sha) { return $true }
    $marker = "$Path.sha256ok"
    if ((Test-Path -LiteralPath $marker) -and ((Get-Content -LiteralPath $marker -Raw).Trim() -eq $Entry.Sha)) { return $true }
    Write-Status info 'Verify' ('{0}: SHA-256 of the existing file ...' -f $Entry.Name)
    $hash = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($hash -ne $Entry.Sha.ToLowerInvariant()) {
        # Strata pins an older revision of some files than Hugging Face 'main' now serves (same size, new bytes): keep the file you have.
        Write-Status warn 'Verify' ('{0}: SHA-256 differs from the current Hugging Face file (re-uploaded since). Keeping your file.' -f $Entry.Name)
        return $true
    }
    Set-Content -LiteralPath $marker -Value $Entry.Sha -Encoding ASCII
    return $true
}
function Get-RemoteFile {
    param([Parameter(Mandatory)]$Entry, [Parameter(Mandatory)][string]$Dest)
    if (Test-FileVerified $Dest $Entry) {
        Write-Status pass 'File' ('{0} - Already there and verified ({1})' -f $Entry.Name, (Format-Size $Entry.Size))
        return
    }
    New-Item -ItemType Directory -Force -Path (Split-Path $Dest -Parent) | Out-Null
    $part = "$Dest.part"
    $curl = Join-Path $env:SystemRoot 'System32\curl.exe'
    if (-not (Test-Path -LiteralPath $curl)) { throw 'curl.exe is missing (it ships with Windows 10 1803 and newer).' }
    Write-Status info 'Download' ('{0} ({1}); resumable: run the script again after an interruption' -f $Entry.Name, (Format-Size $Entry.Size))
    $ok = $false
    for ($attempt = 1; $attempt -le 6 -and -not $ok; $attempt++) {
        if ((Test-Path -LiteralPath $part) -and (Get-Item -LiteralPath $part).Length -eq $Entry.Size) { $ok = $true; break }
        & $curl -L --fail -C - -# --connect-timeout 30 -o $part $Entry.Url
        if ($LASTEXITCODE -eq 0 -and (Test-Path -LiteralPath $part) -and ((Get-Item -LiteralPath $part).Length -eq $Entry.Size)) { $ok = $true }
        elseif ($attempt -lt 6) { Write-Status warn 'Download' ("$($Entry.Name): interrupted (curl exit code $LASTEXITCODE), retrying ($attempt/6) ..."); Start-Sleep -Seconds 5 }
    }
    if (-not $ok) { throw ("Download of $($Entry.Name) did not finish. Run this script again to resume.") }
    if ($Entry.Sha) {
        Write-Status info 'Verify' ('{0}: SHA-256 ...' -f $Entry.Name)
        $hash = (Get-FileHash -LiteralPath $part -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($hash -ne $Entry.Sha.ToLowerInvariant()) {
            Remove-Item -LiteralPath $part -Force
            throw ("SHA-256 of $($Entry.Name) does not match Hugging Face. The partial file was deleted; run this script again.")
        }
    }
    Move-Item -LiteralPath $part -Destination $Dest -Force
    if ($Entry.Sha) { Set-Content -LiteralPath "$Dest.sha256ok" -Value $Entry.Sha -Encoding ASCII }
    Write-Status pass 'File' ('{0} - downloaded and verified' -f $Entry.Name)
}
function Link-File([string]$Source, [string]$Dest) {
    if ((Test-Path -LiteralPath $Dest) -and ((Get-Item -LiteralPath $Dest).Length -eq (Get-Item -LiteralPath $Source).Length)) { return }
    New-Item -ItemType Directory -Force -Path (Split-Path $Dest -Parent) | Out-Null
    try { New-Item -ItemType HardLink -Path $Dest -Target $Source | Out-Null }
    catch { Copy-Item -LiteralPath $Source -Destination $Dest }
    if (Test-Path -LiteralPath "$Source.sha256ok") { Copy-Item -LiteralPath "$Source.sha256ok" -Destination "$Dest.sha256ok" -Force }
}

# =============================================
# LAUNCHER SOURCE (written to the build folder)
# =============================================
$LauncherSource = @'
# Strata AVX launcher: starts the Strata server for one model and shows a clean, colour-coded status.
# Written by strata-avx-installer.ps1. Usage: launch.ps1 -Config <run-config.json> -Title <name> [-Version <v>] [-FilesDir <dir>] [-Web On|Off] [-Port 8080] [-NoOpen]
param(
    [string]$Config = '',
    [string]$Title = 'Strata',
    [string]$Version = '',
    [string]$FilesDir = '',
    [string]$Web = '',
    [int]$Port = 8080,
    [switch]$NoOpen
)
$ErrorActionPreference = 'Continue'

try {
    [console]::WindowWidth = 75
    [console]::WindowHeight = 50
    [console]::BufferWidth = [console]::WindowWidth
} catch { }
try { $Host.UI.RawUI.BackgroundColor = 'Black' } catch { }

$script:TextWidth = 73
$script:ReadyBox = $null
$script:Ready = $false
$script:TaskDone = $true
$script:LiveText = ''

function Split-Wrapped([string]$Text, [int]$Width) {
    if ($Width -lt 20) { $Width = 20 }
    $out = New-Object System.Collections.ArrayList
    $line = ''
    foreach ($word in ($Text -split '\s+')) {
        if (-not $word) { continue }
        while ($word.Length -gt $Width) {
            if ($line) { [void]$out.Add($line); $line = '' }
            [void]$out.Add($word.Substring(0, $Width))
            $word = $word.Substring($Width)
        }
        if ($line -and (($line.Length + 1 + $word.Length) -gt $Width)) { [void]$out.Add($line); $line = $word }
        elseif ($line) { $line = $line + ' ' + $word }
        else { $line = $word }
    }
    if ($line -or $out.Count -eq 0) { [void]$out.Add($line) }
    return , @($out.ToArray())
}
function Format-Capital([string]$Text) {
    if (-not $Text) { return $Text }
    return $Text.Substring(0, 1).ToUpper() + $Text.Substring(1)
}

# ---- banner (same look as the installer)
function Write-BannerRow([string]$Text = '', [string]$Fg = 'Gray') {
    $inner = 71
    if ($Text.Length -gt $inner) { $Text = $Text.Substring(0, $inner) }
    $left = [int][math]::Floor(($inner - $Text.Length) / 2)
    $t = ((' ' * $left) + $Text).PadRight($inner)
    Write-Host '**' -NoNewline -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host $t -NoNewline -ForegroundColor $Fg -BackgroundColor DarkBlue
    Write-Host '**' -ForegroundColor Gray -BackgroundColor DarkBlue
}
function Show-Header {
    Clear-Host
    Write-Host ('/' + ('*' * 73)) -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-BannerRow 'STRATA AVX - LOCAL LLM ON YOUR OWN PC' 'White'
    Write-BannerRow ('-' * 69) 'Gray'
    Write-BannerRow
    if ($Version) { Write-BannerRow ('Tool Version: ' + $Version) 'Yellow' }
    Write-BannerRow 'Author: Marcin Grygiel / GitHub.com/FirstEverTech' 'Green'
    Write-BannerRow
    Write-BannerRow $Title 'White'
    Write-BannerRow 'Local, private, on your own PC. Nothing leaves it.' 'Gray'
    Write-BannerRow
    Write-Host (('*' * 73) + '/') -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-Host ''
}

# ---- tagged lines: " [TAG]  text", the text wraps under itself
function Write-Tag([string]$Tag, [string]$Color, [string]$Text, [string]$TextColor = 'White') {
    $lines = Split-Wrapped (Format-Capital $Text) ($script:TextWidth - 8)
    Write-Host (' ' + ('[' + $Tag + ']').PadRight(8)) -ForegroundColor $Color -NoNewline
    Write-Host $lines[0] -ForegroundColor $TextColor
    for ($i = 1; $i -lt $lines.Count; $i++) { Write-Host ((' ' * 9) + $lines[$i]) -ForegroundColor $TextColor }
}
function Write-Plain([string]$Text, [string]$Color = 'Gray') {
    Write-Host (' ' + $Text) -ForegroundColor $Color
}

function Show-Live([string]$Text) {
    $Text = Format-Capital $Text
    $max = $script:TextWidth - 8
    if ($Text.Length -gt $max) { $Text = $Text.Substring(0, $max) }
    Write-Host ("`r " + '[ .. ]'.PadRight(8)) -ForegroundColor Cyan -NoNewline
    Write-Host $Text.PadRight($max) -ForegroundColor White -NoNewline
    $script:LiveText = $Text
}
function Stop-Live {
    if ($script:LiveText) {
        Write-Host ("`r" + (' ' * ($script:TextWidth + 1)) + "`r") -NoNewline
        Write-Tag ' .. ' 'Cyan' $script:LiveText
        $script:LiveText = ''
    }
}

# ---- READY box (redrawn on top of every new task)
function Write-BoxLine([string]$Label, [string]$LabelColor, [string]$Value, [string]$ValueColor = 'White') {
    Write-Host (' ' + ('[' + $Label + ']').PadRight(12)) -ForegroundColor $LabelColor -NoNewline
    Write-Host $Value -ForegroundColor $ValueColor
}
function Show-ReadyBox {
    $b = $script:ReadyBox
    $bar = ' ' + ('=' * 73)
    Write-Host $bar -ForegroundColor Green
    Write-BoxLine 'MODEL' 'Green' $Title 'White'
    Write-Host ''
    Write-BoxLine 'CHAT' 'Gray' ($b.Base + '/') 'Cyan'
    Write-BoxLine 'API' 'Gray' ($b.Base + '/v1') 'Cyan'
    Write-BoxLine 'CONTEXT' 'Gray' ('{0} tokens' -f $b.Ctx) 'White'
    $imgText = $b.Img
    if ($imgText -in @('on', 'off')) { $imgText = Format-Capital $imgText }
    Write-BoxLine 'IMAGES' 'Gray' $imgText 'White'
    if ($Web -eq 'On') { Write-BoxLine 'WEB' 'Gray' 'On (fetches pages by address)' 'White' }
    else { Write-BoxLine 'WEB' 'Gray' 'Off' 'DarkGray' }
    if ($FilesDir) { Write-BoxLine 'FILES' 'Gray' ($FilesDir + ' (read and write)') 'White' }
    else { Write-BoxLine 'FILES' 'Gray' 'Off' 'DarkGray' }
    Write-Host ''
    Write-BoxLine 'EXIT' 'Gray' 'Close this window (or press Ctrl+C) to stop the model.' 'DarkGray'
    Write-Host $bar -ForegroundColor Green
    Write-Host ''
}

# ---- one request: lines of the current task only; the screen is cleared when the next one starts
function Shorten-Task([string]$Text) {
    $t = Format-Capital $Text
    $t = $t -replace 'tok/s', 't/s'
    if ($t.Length -gt $script:TextWidth) { $t = $t -replace ' tokens', ' t' }
    if ($t.Length -gt $script:TextWidth) { $t = $t.Substring(0, $script:TextWidth) }
    return $t
}
function Show-TaskLine([string]$Plain) {
    if ($script:TaskDone) {
        Show-Header
        Show-ReadyBox
        $script:TaskDone = $false
    }
    if ($Plain -match '^(?i)done:\s*(.*?)(?:,\s*(expert cache.*))?$') {
        Write-Plain (Shorten-Task ('done: ' + $Matches[1])) 'Green'
        if ($Matches[2]) { Write-Plain (Shorten-Task $Matches[2]) 'Cyan' }
        $script:TaskDone = $true
        return
    }
    Write-Plain (Shorten-Task $Plain) 'Gray'
}

function Show-ServerLine([string]$Raw) {
    $line = $Raw.Trim()
    if (-not $line) { return }
    $plain = $line -replace '^\[strata\]\s*', ''

    if ($script:Ready) {
        if ($line -match '^open http\S+ in a browser') { return }
        Show-TaskLine $plain
        return
    }

    if ($plain -match '^experts loaded:\s*([\d.]+) GiB at ([\d.]+) GiB/s \((\d+) s') {
        Show-Live ('Experts into RAM: {0} GiB at {1} GiB/s ({2} s)' -f $Matches[1], $Matches[2], $Matches[3])
        return
    }
    Stop-Live

    if ($plain -match '^loading the vision encoder') { Write-Tag 'STEP' 'Cyan' 'Loading the picture reader'; return }
    if ($plain -match '^loading the model') { Write-Tag 'STEP' 'Cyan' 'Loading the model'; return }
    if ($plain -match 'draft layer is not complete') { Write-Tag 'NOTE' 'DarkYellow' 'Draft layer (MTP) not installed: running without drafting' 'Gray'; return }
    if ($plain -match '^starting the engine') { Write-Tag 'STEP' 'Cyan' 'Starting the engine'; return }
    if ($plain -match '^loading the experts into RAM \(about ([\d.]+) GB\)') {
        Write-Tag 'STEP' 'Cyan' ('Loading the experts into RAM (about {0} GB)' -f $Matches[1])
        Write-Tag 'NOTE' 'DarkYellow' 'The PC can be slow for a moment while this runs.' 'Gray'
        return
    }
    if ($plain -match 'still starting') { Show-Live $plain; return }
    if ($plain -match 'YOUR PC CAN BE SLOW' -or $plain -match "^Please wait and don't close") { return }
    if ($plain -match "^filling the GPU's expert cache \((\d+) experts, ([\d.]+) GiB of VRAM\)") {
        Write-Tag 'STEP' 'Cyan' ('Filling the GPU expert cache: {0} experts, {1} GiB VRAM' -f $Matches[1], $Matches[2])
        return
    }
    if ($plain -match '^almost ready') { Write-Tag 'STEP' 'Cyan' 'Almost ready'; return }
    if ($plain -match '^thinking level:\s*(\w+)') { Write-Tag 'INFO' 'Gray' ('Thinking level: ' + (Format-Capital $Matches[1])) 'Gray'; return }
    if ($plain -match '^starting \d+ MCP servers') { return }
    if ($plain -match "^MCP server '([^']+)':\s*(\d+) tools") { Write-Tag 'TOOL' 'Gray' ('{0}: {1} tools' -f $Matches[1], $Matches[2]) 'Gray'; return }
    if ($line -match '^ready:\s*(http\S+?)/v1\s*\(.*context (\d+) tokens(?:, images ([^,)\s]+))?') {
        $img = $Matches[3]
        if (-not $img) { $img = 'n/a' }
        $script:ReadyBox = @{ Base = $Matches[1]; Ctx = $Matches[2]; Img = $img }
        Write-Host ''
        Show-ReadyBox
        $script:Ready = $true
        $script:TaskDone = $true
        return
    }
    if ($line -match '^open http\S+ in a browser') { return }
    if ($line -match '(?i)traceback|error|failed|exit code|cannot|could not') { Write-Tag 'FAIL' 'Red' $plain 'Red'; return }
    # other engine notes: wrapped, indented under the tag column
    $wrapped = Split-Wrapped (Format-Capital $plain) ($script:TextWidth - 8)
    foreach ($w in $wrapped) { Write-Host ((' ' * 9) + $w) -ForegroundColor DarkGray }
}

if ($MyInvocation.InvocationName -eq '.') { return }

if (-not $Config -or -not (Test-Path -LiteralPath $Config)) {
    Write-Host ('Run config not found: ' + $Config) -ForegroundColor Red
    Read-Host 'Press Enter to close'
    exit 1
}
$root = $PSScriptRoot
$py = Join-Path $root 'terminal\.venv\Scripts\python.exe'
$server = Join-Path $root 'terminal\serve\server.py'
foreach ($f in @($py, $server)) {
    if (-not (Test-Path -LiteralPath $f)) {
        Write-Host ('Missing file: ' + $f + ' - run the installer again.') -ForegroundColor Red
        Read-Host 'Press Enter to close'
        exit 1
    }
}

try { $Host.UI.RawUI.WindowTitle = $Title } catch { }
Show-Header
Write-Tag 'CONF' 'Gray' $Config 'Gray'
Write-Tag 'PORT' 'Gray' ([string]$Port) 'Gray'
Write-Host ''

$env:PYTHONUTF8 = '1'
$env:PYTHONUNBUFFERED = '1'
$serverArgs = '"{0}" --engine strata --config "{1}" --port {2}' -f $server, $Config, $Port
if (-not $NoOpen) { $serverArgs += ' --open' }

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $env:ComSpec
$psi.Arguments = '/d /s /c ""' + $py + '" ' + $serverArgs + ' 2>&1"'
$psi.WorkingDirectory = $root
$psi.UseShellExecute = $false
$psi.RedirectStandardOutput = $true
$psi.CreateNoWindow = $true
$psi.StandardOutputEncoding = [System.Text.Encoding]::UTF8

# The server tree (cmd -> python -> engine) lives in a job object that is killed when this window closes
# (X button, Ctrl+C, crash): nothing is left running in the background.
$job = [IntPtr]::Zero
try {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class StrataJob {
    [StructLayout(LayoutKind.Sequential)] struct BasicLimits { public long PerProcessUserTimeLimit; public long PerJobUserTimeLimit; public uint LimitFlags; public UIntPtr MinimumWorkingSetSize; public UIntPtr MaximumWorkingSetSize; public uint ActiveProcessLimit; public UIntPtr Affinity; public uint PriorityClass; public uint SchedulingClass; }
    [StructLayout(LayoutKind.Sequential)] struct IoCounters { public ulong A, B, C, D, E, F; }
    [StructLayout(LayoutKind.Sequential)] struct ExtendedLimits { public BasicLimits Basic; public IoCounters Io; public UIntPtr ProcessMemoryLimit; public UIntPtr JobMemoryLimit; public UIntPtr PeakProcessMemoryUsed; public UIntPtr PeakJobMemoryUsed; }
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern IntPtr CreateJobObject(IntPtr attributes, string name);
    [DllImport("kernel32.dll")] static extern bool SetInformationJobObject(IntPtr job, int infoClass, IntPtr info, uint size);
    [DllImport("kernel32.dll")] static extern bool AssignProcessToJobObject(IntPtr job, IntPtr process);
    public static IntPtr Create() {
        IntPtr job = CreateJobObject(IntPtr.Zero, null);
        if (job == IntPtr.Zero) return IntPtr.Zero;
        ExtendedLimits limits = new ExtendedLimits();
        limits.Basic.LimitFlags = 0x2000;
        int size = Marshal.SizeOf(typeof(ExtendedLimits));
        IntPtr mem = Marshal.AllocHGlobal(size);
        try {
            Marshal.StructureToPtr(limits, mem, false);
            if (!SetInformationJobObject(job, 9, mem, (uint)size)) return IntPtr.Zero;
        } finally { Marshal.FreeHGlobal(mem); }
        return job;
    }
    public static bool Assign(IntPtr job, IntPtr process) { return AssignProcessToJobObject(job, process); }
}
"@
    $job = [StrataJob]::Create()
} catch { $job = [IntPtr]::Zero }

# Ctrl+C is read as a key, so this script (not the console) decides how the server is stopped
$ctrlC = $false
try { [Console]::TreatControlCAsInput = $true; $ctrlC = $true } catch { }

# v2026.12.0002: watchdog - after an unexpected stop the server is started again (up to 3 times)
$watchdogRestarts = 0
while ($true) {
    $p = [System.Diagnostics.Process]::Start($psi)
    if ($job -ne [IntPtr]::Zero) { try { [void][StrataJob]::Assign($job, $p.Handle) } catch { } }
    $stopRequested = $false
    try {
        $pending = $p.StandardOutput.ReadLineAsync()
        while ($true) {
            if ($pending.Wait(150)) {
                $l = $pending.Result
                if ($null -eq $l) { break }
                Show-ServerLine $l
                $pending = $p.StandardOutput.ReadLineAsync()
            }
            if ($ctrlC) {
                try {
                    while ([Console]::KeyAvailable) {
                        $k = [Console]::ReadKey($true)
                        if ($k.Key -eq [ConsoleKey]::C -and ($k.Modifiers -band [ConsoleModifiers]::Control)) { $stopRequested = $true }
                    }
                } catch { }
                if ($stopRequested) { break }
            }
        }
        if (-not $stopRequested) { $p.WaitForExit() }
    } finally {
        if (-not $p.HasExited) { & taskkill.exe /PID $p.Id /T /F 2>&1 | Out-Null }
    }
    if ($stopRequested) {
        Stop-Live
        Write-Host ''
        Write-Tag 'STOP' 'Yellow' 'The server was stopped (Ctrl+C).' 'White'
        exit 0
    }
    if ($p.ExitCode -ne 0 -and $watchdogRestarts -lt 3) {
        # v2026.12.0002: the server died unexpectedly - start it again
        $watchdogRestarts++
        Stop-Live
        Write-Host ''
        Write-Tag 'WATCHDOG' 'Yellow' ('The server stopped unexpectedly (exit code {0}). Restarting ({1}/3) ...' -f $p.ExitCode, $watchdogRestarts) 'White'
        Start-Sleep -Seconds 5
        continue
    }
    break
}
Stop-Live
Write-Host ''
Write-Tag 'STOP' 'Yellow' ('The server has stopped (exit code {0}).' -f $p.ExitCode) 'White'
Read-Host 'Press Enter to close'
'@

# =============================================
# TRAY MENU + BENCHMARK (written to the data folder)
# =============================================
$TraySource = @'
# strata-tray.ps1 - notification-area menu of the Strata AVX Installer.
# Written by strata-avx-installer.ps1. Usage: strata-tray.ps1 -Manifest <tray.json>
param([Parameter(Mandatory = $true)][string]$Manifest)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:TrayDir   = Split-Path -Parent $Manifest
$script:LogFile   = Join-Path $script:TrayDir 'tray.log'
$script:CmdFile   = Join-Path $script:TrayDir 'tray.cmd'
$script:StateFile = Join-Path $script:TrayDir 'tray-state.json'
$script:MutexName = 'Local\FirstEverTech.StrataAVXInstaller.Tray'
$script:RunKey    = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$script:RunName   = 'StrataAVXInstallerTray'
$script:PsExe     = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$script:TrayExit  = $false
$script:Starting  = ''
$script:UpCache   = $false
# v2026.12.0004: update check for the "Update Strata AVX" menu entry
$script:UpdVerUrl  = 'https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/src/strata-avx-installer.ver'
$script:UpdTagsUrl = 'https://api.github.com/repos/Niko1221/Strata/tags?per_page=100&page='
$script:UpdJob     = $null
$script:UpdNext    = Get-Date
$script:UpdToolNew = $false
$script:MiUpdate   = $null

# "About / Support this project" dialog: service name (shown in the list, no links there)
# -> donation page opened by the [Donate] button once a service is picked
$script:SupportLinks = [ordered]@{
    'Patreon'         = 'https://tinyurl.com/fet-patron'
    'PayPal Donation' = 'https://tinyurl.com/fet-paypal'
    'Buy Me a Coffee' = 'https://tinyurl.com/fet-coffee'
    'GitHub Sponsors' = 'https://tinyurl.com/fet-github'
}

function Write-Log([string]$Text) {
    try {
        if ((Test-Path -LiteralPath $script:LogFile) -and ((Get-Item -LiteralPath $script:LogFile).Length -gt 200KB)) {
            Remove-Item -LiteralPath $script:LogFile -Force
        }
        Add-Content -LiteralPath $script:LogFile -Value ('{0}  {1}' -f (Get-Date).ToString('yyyy-MM-dd HH:mm:ss'), $Text) -Encoding UTF8
    } catch { }
}

function Read-Manifest {
    return (Get-Content -LiteralPath $Manifest -Raw -Encoding UTF8 | ConvertFrom-Json)
}

# v2026.12.0002: fill in the missing Hugging Face page links of the manifest from the model database
function Repair-SiteLinks {
    try {
        $missing = @($script:M.models | Where-Object { -not ($_.PSObject.Properties['site'] -and [string]$_.site) })
        if ($missing.Count -eq 0) { return }
        # the database lives in the installer repository; $script:M.installer -> <root>\files\<script>
        $dbUrl = ''
        try {
            $inst = [string]$script:M.installer
            if ($inst) {
                $filesDir = Split-Path -Parent $inst
                $root = Split-Path -Parent $filesDir
                $dbUrl = 'https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/data/gguf-llms-latest.md'
            }
        } catch { }
        if (-not $dbUrl) { return }
        $req = [System.Net.WebRequest]::Create($dbUrl)
        $req.Timeout = 10000
        $resp = $req.GetResponse()
        $txt = ''
        try { $sr = New-Object System.IO.StreamReader($resp.GetResponseStream()); $txt = $sr.ReadToEnd() } finally { $resp.Close() }
        # id -> the page link of the Model column; shortened to the repository when only file links exist
        $siteById = @{}
        foreach ($line in ($txt -split "`r?`n")) {
            $m = [regex]::Match($line, '\|\s*\[(?<title>[^\]]+)\]\((?<site>https://huggingface\.co/[^)]+)\)\s*\|\s*(?<id>[A-Za-z0-9._-]+)\s*\|')
            if ($m.Success) { $siteById[$m.Groups['id'].Value] = $m.Groups['site'].Value }
        }
        $changed = $false
        foreach ($mm in $script:M.models) {
            if ($siteById.ContainsKey([string]$mm.id) -and [string]$siteById[[string]$mm.id]) {
                $mm | Add-Member -NotePropertyName site -NotePropertyValue ([string]$siteById[[string]$mm.id]) -Force
                $changed = $true
            }
        }
        if ($changed) {
            [IO.File]::WriteAllText($Manifest, (ConvertTo-Json -InputObject $script:M -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
            Write-Log 'Missing Hugging Face page links were filled in from the model database.'
        }
    } catch { Write-Log ('Site link repair failed: {0}' -f $_.Exception.Message) }
}

# ---------------------------------------------------------------- autostart (HKCU Run)
function Get-AutostartCommand {
    return ('"{0}" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{1}" -Manifest "{2}"' -f $script:PsExe, $PSCommandPath, $Manifest)
}
function Set-Autostart    { Set-ItemProperty -Path $script:RunKey -Name $script:RunName -Value (Get-AutostartCommand) -Type String }
function Remove-Autostart { Remove-ItemProperty -Path $script:RunKey -Name $script:RunName -ErrorAction SilentlyContinue }
function Test-AutostartEnabled {
    try {
        $v = (Get-ItemProperty -Path $script:RunKey -Name $script:RunName -ErrorAction Stop).$($script:RunName)
        return (-not [string]::IsNullOrWhiteSpace($v))
    } catch { return $false }
}

# ---------------------------------------------------------------- server state
function Test-Port([int]$Port) {
    $c = New-Object System.Net.Sockets.TcpClient
    try {
        $ar = $c.BeginConnect('127.0.0.1', $Port, $null, $null)
        return ($ar.AsyncWaitHandle.WaitOne(300) -and $c.Connected)
    } catch { return $false } finally { $c.Close() }
}

function Get-ServerInfo([int]$Port) {
    # Up = something listens; Ready = /v1/models answered with a model id
    $r = @{ Up = $false; Ready = $false; Id = ''; Context = 0; Port = $Port }
    if (-not (Test-Port $Port)) { return $r }
    $r.Up = $true
    try {
        $req = [System.Net.WebRequest]::Create(('http://127.0.0.1:{0}/v1/models' -f $Port))
        $req.Timeout = 2000
        $resp = $req.GetResponse()
        $txt = ''
        try { $sr = New-Object System.IO.StreamReader($resp.GetResponseStream()); $txt = $sr.ReadToEnd() } finally { $resp.Close() }
        $e = @(($txt | ConvertFrom-Json).data)[0]
        if ($e -and $e.id) {
            $r.Ready = $true
            $r.Id = [string]$e.id
            if ($e.context_length) { $r.Context = [int]$e.context_length } elseif ($e.max_model_len) { $r.Context = [int]$e.max_model_len }
        }
    } catch { }
    return $r
}

function Get-Ports {
    $p = @()
    foreach ($m in @($script:M.models)) { if ($m.port -and ($p -notcontains [int]$m.port)) { $p += [int]$m.port } }
    if ($p.Count -eq 0) { $p = @(8080) }
    return $p
}

function Get-LauncherProcesses {
    $out = @()
    try {
        $launchers = @(@($script:M.models) | ForEach-Object { ([string]$_.launcher).ToLower() } | Where-Object { $_ })
        foreach ($p in (Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe'" -ErrorAction Stop)) {
            if ($p.ProcessId -eq $PID) { continue }
            $cl = ([string]$p.CommandLine).ToLower()
            foreach ($l in $launchers) { if ($cl.Contains($l)) { $out += $p; break } }
        }
    } catch { }
    return $out
}

function Get-ModelState {
    # Ready (model answers), Loading (launcher window exists, server not ready), or none.
    $s = @{ Ready = $false; Loading = $false; Info = $null; Entry = $null }
    foreach ($port in (Get-Ports)) {
        $i = Get-ServerInfo $port
        if ($i.Ready) {
            $s.Ready = $true; $s.Info = $i
            foreach ($m in @($script:M.models)) { if ([string]$m.modelName -eq $i.Id -and [int]$m.port -eq $port) { $s.Entry = $m; break } }
            return $s
        }
        if ($i.Up) { $s.Loading = $true }
    }
    if ((Get-LauncherProcesses).Count -gt 0) { $s.Loading = $true }
    return $s
}

function Get-EngineMetrics([int]$Port) { # v2026.12.0002: one /metrics read per menu refresh
    # The engine's own JSON (the same source the Strata monitor page uses); $null when the
    # endpoint is missing (older engine builds) - the menu then shows plain values.
    try {
        $req = [System.Net.WebRequest]::Create(('http://127.0.0.1:{0}/metrics' -f $Port))
        $req.Timeout = 3000
        $resp = $req.GetResponse()
        $txt = ''
        try { $sr = New-Object System.IO.StreamReader($resp.GetResponseStream()); $txt = $sr.ReadToEnd() } finally { $resp.Close() }
        return $txt | ConvertFrom-Json
    } catch { return $null }
}

function Get-ContextFromMetrics($j) { # v2026.12.0002: used context % and window size from the /metrics JSON
    try {
        $max = 0
        if ($j.engine -and $j.engine.max_context) { $max = [int]$j.engine.max_context }
        if ($max -le 0 -and $j.engine -and $j.engine.context) { $max = [int]$j.engine.context }
        if ($max -le 0) { return $null }
        $used = -1
        if ($j.live -and $j.live.prompt_tokens) { $used = [int]$j.live.prompt_tokens } # request being processed now
        elseif ($j.requests -and @($j.requests).Count -gt 0) {
            $r0 = @($j.requests)[0] # the newest finished request
            $used = [int]$r0.prompt_tokens + [int]$r0.output_tokens
        }
        if ($used -lt 0) { return $null }
        return @{ Pct = [int][math]::Round(100 * $used / $max); Max = $max }
    } catch { return $null }
}

function Get-ModelMemoryBytes { # v2026.12.0002: RAM used by the engine processes (kept for the tray tooling)
    try {
        $bytes = [int64]0
        foreach ($p in @(Get-CimInstance Win32_Process -Filter "Name = 'strata.exe' OR Name = 'strata-vision.exe'" -ErrorAction Stop)) { $bytes += [int64]$p.WorkingSetSize }
        return $bytes
    } catch { return -1 }
}

function Get-ModelMemoryText { # v2026.12.0002: RAM use of the engine processes (kept for the tray tooling)
    try {
        $bytes = [int64]0
        foreach ($p in @(Get-CimInstance Win32_Process -Filter "Name = 'strata.exe' OR Name = 'strata-vision.exe'" -ErrorAction Stop)) { $bytes += [int64]$p.WorkingSetSize }
        if ($bytes -gt 0) { return ('{0:N1} GB' -f ($bytes / 1GB)) }
    } catch { }
    return 'N/A'
}

function Get-FreeRamGb { # v2026.12.0002: free RAM of this PC (kept for the tray tooling)
    try {
        return [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 1)
    } catch { return -1 }
}

function New-StatusBitmap([System.Drawing.Color]$Color) { # v2026.12.0002: the small colored dot in front of the menu tags
    $bmp = New-Object System.Drawing.Bitmap(12, 12)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.FillEllipse((New-Object System.Drawing.SolidBrush($Color)), 1, 1, 10, 10)
    $g.Dispose()
    return $bmp
}

function Stop-Model {
    foreach ($p in (Get-LauncherProcesses)) {
        try { Start-Process -FilePath 'taskkill.exe' -ArgumentList @('/PID', [string]$p.ProcessId, '/T', '/F') -WindowStyle Hidden -Wait } catch { }
    }
    $deadline = (Get-Date).AddSeconds(25)
    while ((Get-Date) -lt $deadline) {
        $anyUp = $false
        foreach ($port in (Get-Ports)) { if (Test-Port $port) { $anyUp = $true } }
        if (-not $anyUp) { break }
        Start-Sleep -Milliseconds 300
        [System.Windows.Forms.Application]::DoEvents()
    }
    foreach ($port in (Get-Ports)) {
        if (Test-Port $port) {
            try {
                foreach ($c in (Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction Stop)) {
                    Start-Process -FilePath 'taskkill.exe' -ArgumentList @('/PID', [string]$c.OwningProcess, '/T', '/F') -WindowStyle Hidden -Wait
                }
            } catch { }
        }
    }
    $script:Starting = ''
    $script:UpCache = $false
    Write-Log 'Model stopped.'
}

function Start-Model($m) {
    $st = Get-ModelState
    if ($st.Ready -and $st.Entry -and [string]$st.Entry.id -eq [string]$m.id) {
        try { Start-Process ('http://127.0.0.1:{0}/' -f $m.port) } catch { }
        return
    }
    if ($st.Ready -or $st.Loading) { Stop-Model }
    $argLine = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Config "{1}" -Title "{2}" -Version "{3}" -FilesDir "{4}" -Web "{5}" -Port {6}' -f `
        $m.launcher, $m.config, $m.title, $script:M.version, $m.filesDir, $(if ($m.web) { 'On' } else { 'Off' }), $m.port
    Start-Process -FilePath $script:PsExe -ArgumentList $argLine -WorkingDirectory $m.buildDir
    $script:Starting = [string]$m.title
    $script:UpCache = $false
    Write-Log ('Starting model: {0}' -f $m.title)
    $script:TrayIcon.ShowBalloonTip(5000, 'Strata AVX Installer', ('Starting {0}. Loading takes a few minutes.' -f $m.title), [System.Windows.Forms.ToolTipIcon]::Info)
}

function Start-Benchmark($st) {
    if (-not $st.Ready) { return }
    $py = ''; $script_ = ''
    if ($st.Entry) { $py = [string]$st.Entry.python; $script_ = [string]$st.Entry.benchmark }
    if (-not $py) { $py = [string]@($script:M.models)[0].python }
    if (-not $script_) { $script_ = [string]@($script:M.models)[0].benchmark }
    if (-not (Test-Path -LiteralPath $py) -or -not (Test-Path -LiteralPath $script_)) {
        $script:TrayIcon.ShowBalloonTip(5000, 'Strata AVX Installer', 'The benchmark script or Python was not found. Run the installer again.', [System.Windows.Forms.ToolTipIcon]::Warning)
        return
    }
    # refresh hardware.json so the benchmark records this model and the Strata version
    try {
        $benchDir = Split-Path -Parent $script_
        $hjPath = Join-Path $benchDir 'hardware.json'
        $hj = $null
        if (Test-Path -LiteralPath $hjPath) { try { $hj = Get-Content -LiteralPath $hjPath -Raw | ConvertFrom-Json } catch { } }
        if (-not $hj) { $hj = New-Object PSObject }
        if (-not $hj.PSObject.Properties['sw']) { Add-Member -InputObject $hj -NotePropertyName sw -NotePropertyValue (New-Object PSObject) }
        if (-not $hj.PSObject.Properties['model']) { Add-Member -InputObject $hj -NotePropertyName model -NotePropertyValue (New-Object PSObject) }
        $hj.model | Add-Member -NotePropertyName id -NotePropertyValue ([string]$st.Info.Id) -Force
        if ($st.Info.Context -gt 0) { $hj.model | Add-Member -NotePropertyName context -NotePropertyValue ([int]$st.Info.Context) -Force }
        $bm = $st.Entry
        if ($bm) {
            $buildName = Split-Path -Leaf ([string]$bm.buildDir)
            if ($buildName -match '^Strata-(.+?)-avx-(?:cuda|hip)-') { $hj.sw | Add-Member -NotePropertyName strata -NotePropertyValue $Matches[1] -Force }
            if ($bm.quant) { $hj.model | Add-Member -NotePropertyName quant -NotePropertyValue ([string]$bm.quant) -Force }
        }
        $hj | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $hjPath -Encoding UTF8
    } catch { Write-Log ('hardware.json update failed: {0}' -f $_.Exception.Message) }
    $argLine = ('-NoProfile -ExecutionPolicy Bypass -NoExit -Command "& ''{0}'' ''{1}'' --port {2}"' -f $py, $script_, $st.Info.Port)
    Start-Process -FilePath $script:PsExe -ArgumentList $argLine -WorkingDirectory (Split-Path -Parent $script_)
    Write-Log 'Benchmark started.'
}

# v2026.12.0008: LLM IQ test (<root>\Strata-data\files\strata-iq-test.ps1, refreshed from the repository on every start)
function Get-IqScriptPath { return (Join-Path (Split-Path -Parent $script:TrayDir) 'files\strata-iq-test.ps1') }
function Get-IqVersion {
    try {
        $m = [regex]::Match((Get-Content -LiteralPath (Get-IqScriptPath) -Raw), "(?m)^\`$script:IqVersion\s*=\s*'([^']+)'")
        if ($m.Success) { return $m.Groups[1].Value }
    } catch { }
    return ''
}
function Start-IqTest {
    $path = Get-IqScriptPath
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $url = 'https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/src/strata-iq-test.ps1?t=' + (Get-Date -Format 'yyyyMMddHHmmss')
        $text = [string](Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 8 -ErrorAction Stop).Content
        if ($text.Contains('$script:IqVersion')) {
            [IO.File]::WriteAllText($path, ($text.TrimStart([char]0xFEFF) -replace "`r?`n", "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
        }
    } catch { Write-Log ('IQ test update not available: {0}' -f $_.Exception.Message) }
    if (-not (Test-Path -LiteralPath $path)) {
        $script:TrayIcon.ShowBalloonTip(5000, 'Strata AVX Installer', 'The IQ test script was not found. Run the installer again.', [System.Windows.Forms.ToolTipIcon]::Warning)
        return
    }
    $root = Split-Path -Parent (Split-Path -Parent $script:TrayDir)
    $argLine = ('-NoProfile -ExecutionPolicy Bypass -NoExit -Command "& ''{0}'' -Root ''{1}''"' -f $path.Replace("'", "''"), $root.Replace("'", "''"))
    Start-Process -FilePath $script:PsExe -ArgumentList $argLine -WorkingDirectory (Split-Path -Parent $path)
    Write-Log 'IQ test started.'
}

function Format-Context([int]$Tokens) {
    # 131072 -> '128K', 1048576 -> '1M'
    if ($Tokens -le 0) { return 'N/A' }
    if ($Tokens % 1048576 -eq 0) { return ([string]($Tokens / 1048576)) + 'M' }
    return ([string][math]::Round($Tokens / 1024)) + 'K'
}

function Set-AllConfigsContext([int]$ContextTokens) {
    # Rewrites --max-context in EVERY run config of every installed model (all build folders).
    $dataDir = Split-Path -Parent $script:TrayDir
    $modelsRoot = Join-Path $dataDir 'models'
    if (-not (Test-Path -LiteralPath $modelsRoot)) { return 0 }
    $rootDir = Split-Path -Parent $dataDir
    $builds = @(Get-ChildItem -LiteralPath $rootDir -Directory -Filter 'Strata-*-avx-*' -ErrorAction SilentlyContinue)
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $changed = 0
    foreach ($d in @(Get-ChildItem -LiteralPath $modelsRoot -Directory | Where-Object { $_.Name -ne '_shared' })) {
        foreach ($cf in @($builds | ForEach-Object { Join-Path $_.FullName ($d.Name + '.json') } | Where-Object { Test-Path -LiteralPath $_ })) {
            try {
                $j = Get-Content -LiteralPath $cf -Raw -Encoding UTF8 | ConvertFrom-Json
                foreach ($key in @('args', 'args_written')) {
                    if (-not $j.PSObject.Properties[$key]) { continue }
                    $a = @($j.$key)
                    $i = [Array]::IndexOf($a, '--max-context')
                    if ($i -ge 0 -and ($i + 1) -lt $a.Count) { $a[$i + 1] = [string]$ContextTokens } else { $a += @('--max-context', [string]$ContextTokens) }
                    $j.$key = $a
                }
                [IO.File]::WriteAllText($cf, ($j | ConvertTo-Json -Depth 10), $utf8)
                $changed++
            } catch { Write-Log ('Context rewrite failed for {0}: {1}' -f $cf, $_.Exception.Message) }
        }
    }
    foreach ($m in @($script:M.models | Where-Object { [string]$_.id -match '^(nemochonk|muse-glimmer)' })) { # v2026.12.0005: ncx and strata-glimmer take --ctx
        try {
            $j = Get-Content -LiteralPath ([string]$m.config) -Raw -Encoding UTF8 | ConvertFrom-Json
            $a = @($j.args)
            $i = [Array]::IndexOf($a, '--ctx')
            if ($i -ge 0 -and ($i + 1) -lt $a.Count) { $a[$i + 1] = [string]$ContextTokens } else { $a += @('--ctx', [string]$ContextTokens) }
            $j.args = $a
            [IO.File]::WriteAllText([string]$m.config, ($j | ConvertTo-Json -Depth 10), $utf8)
            $changed++
        } catch { Write-Log ('Context rewrite failed for {0}: {1}' -f $m.id, $_.Exception.Message) }
    }
    foreach ($m in @($script:M.models | Where-Object { [string]$_.id -match '^deepseek-v4' })) { # v2026.12.0009: strata-dsv41 takes --max-context
        try {
            $j = Get-Content -LiteralPath ([string]$m.config) -Raw -Encoding UTF8 | ConvertFrom-Json
            $n = $ContextTokens
            # cards up to 17 GB: the range of the upstream plan is 32K..256K
            if ($j.PSObject.Properties['dsv41_tight'] -and $j.dsv41_tight) { $n = [math]::Max(32768, [math]::Min($n, 262144)) }
            $a = @($j.args)
            $i = [Array]::IndexOf($a, '--max-context')
            if ($i -ge 0 -and ($i + 1) -lt $a.Count) { $a[$i + 1] = [string]$n } else { $a += @('--max-context', [string]$n) }
            $j.args = $a
            [IO.File]::WriteAllText([string]$m.config, ($j | ConvertTo-Json -Depth 10), $utf8)
            $changed++
        } catch { Write-Log ('Context rewrite failed for {0}: {1}' -f $m.id, $_.Exception.Message) }
    }
    return $changed
}

function Get-ConfiguredContext {
    # --max-context of the first run config found in the menu manifest
    foreach ($m in @($script:M.models)) {
        try {
            $j = Get-Content -LiteralPath ([string]$m.config) -Raw -Encoding UTF8 | ConvertFrom-Json
            $a = @($j.args)
            $i = [Array]::IndexOf($a, '--max-context')
            if ($i -lt 0) { $i = [Array]::IndexOf($a, '--ctx') }
            if ($i -ge 0 -and ($i + 1) -lt $a.Count) { return [int]$a[$i + 1] }
        } catch { }
    }
    return 131072
}

# picture input of strata-glimmer is the --mmproj argument; switched off, its path is parked in glimmer_mmproj_off
function Set-GlimmerImages($j, [bool]$On) {
    $from = if ($On) { 'glimmer_mmproj_off' } else { 'glimmer_mmproj' }
    if (-not $j.PSObject.Properties[$from]) { return }
    $path = [string]$j.$from
    $a = @($j.args); $new = @()
    for ($k = 0; $k -lt $a.Count; $k++) {
        if ($a[$k] -eq '--mmproj' -or $a[$k] -eq '--vision-mode') { $k++; continue }
        $new += $a[$k]
    }
    if ($On) {
        $device = if ($j.PSObject.Properties['glimmer_vision_device']) { [string]$j.glimmer_vision_device } else { 'cpu' }
        $new += @('--mmproj', $path, '--vision-mode', $device)
    }
    $j.args = $new
    $to = if ($On) { 'glimmer_mmproj' } else { 'glimmer_mmproj_off' }
    $j | Add-Member -NotePropertyName $to -NotePropertyValue $path -Force
    $j.PSObject.Properties.Remove($from)
}

# v2026.12.0002: [IMAGES] / [WEB] / [FILES] menu toggles - the feature is switched off or on for
# ALL models; the removed parts are parked in *_off keys of the run config, so switching back
# restores them exactly, and a running model is closed and started again.
function Get-AllModelConfigs {
    # every existing run config path of the menu manifest, without duplicates
    $seen = @{}
    foreach ($m in @($script:M.models)) {
        $c = [string]$m.config
        if ($c -and (Test-Path -LiteralPath $c) -and -not $seen.ContainsKey($c)) { $seen[$c] = $true; $c }
    }
    return @($seen.Keys)
}

function Test-ModelFeatureOn($j, [string]$Feature) {
    # is the feature present in this run config?
    if ($Feature -eq 'images') { return [bool]($j.PSObject.Properties['vision'] -or $j.PSObject.Properties['nemochonk_vision'] -or $j.PSObject.Properties['glimmer_mmproj'] -or
        ($j.PSObject.Properties['dsv41_mmproj'] -and -not ($j.PSObject.Properties['ui_vision_enabled'] -and $j.ui_vision_enabled -eq $false))) }
    $mc = $j.mcp_servers
    if (-not $mc) { return $false }
    if ($Feature -eq 'web') { return [bool]$mc.PSObject.Properties['web'] }
    return [bool]$mc.PSObject.Properties['files']
}

function Toggle-ModelFeature {
    param([Parameter(Mandatory)][string]$Feature)
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $cfgs = @(Get-AllModelConfigs)
    if ($cfgs.Count -eq 0) {
        $script:TrayIcon.ShowBalloonTip(4000, 'Strata AVX Installer', 'No run config was found; run the installer again.', [System.Windows.Forms.ToolTipIcon]::Warning)
        return
    }
    $on = $false
    foreach ($c in $cfgs) {
        try { if (Test-ModelFeatureOn (Get-Content -LiteralPath $c -Raw -Encoding UTF8 | ConvertFrom-Json) $Feature) { $on = $true; break } } catch { }
    }
    $what = @{ images = 'Images (Picture Input)'; web = 'Web (Fetch Pages by Address)'; files = 'Files (Read and Write Local Files)' }[$Feature] # v2026.12.0002: capitalized feature names
    $action = if ($on) { 'Turn off' } else { 'Turn on' } # v2026.12.0002: capitalized for the title and the message
    $answer = [System.Windows.Forms.MessageBox]::Show(
        ("$action {0} for ALL models?`nA running model is closed and started again." -f $what),
        ("$action " + $what),
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    foreach ($c in $cfgs) {
        try {
            $j = Get-Content -LiteralPath $c -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($Feature -eq 'images' -and $j.PSObject.Properties['dsv41_mmproj']) {
                # v2026.12.0009: serve drops --mmproj while ui_vision_enabled is false
                $j | Add-Member -NotePropertyName ui_vision_enabled -NotePropertyValue (-not $on) -Force
            } elseif ($Feature -eq 'images' -and ($j.PSObject.Properties['glimmer_mmproj'] -or $j.PSObject.Properties['glimmer_mmproj_off'])) {
                Set-GlimmerImages $j (-not $on) # v2026.12.0007
            } elseif ($Feature -eq 'images' -and ($j.PSObject.Properties['nemochonk_vision'] -or $j.PSObject.Properties['nemochonk_vision_off'])) {
                # v2026.12.0005: NemoChonk - serve adds --vision only while the key nemochonk_vision exists
                $from = if ($on) { 'nemochonk_vision' } else { 'nemochonk_vision_off' }
                $to = if ($on) { 'nemochonk_vision_off' } else { 'nemochonk_vision' }
                if ($j.PSObject.Properties[$from]) {
                    $j | Add-Member -NotePropertyName $to -NotePropertyValue $j.$from -Force
                    $j.PSObject.Properties.Remove($from)
                }
            } elseif ($Feature -eq 'images') {
                if ($on) {
                    # park the vision section (and the --vision argument) in the config, then drop it
                    if ($j.PSObject.Properties['vision']) {
                        $j | Add-Member -NotePropertyName vision_off -NotePropertyValue $j.vision -Force
                        $j.PSObject.Properties.Remove('vision')
                        foreach ($key in @('args', 'args_written')) {
                            if (-not $j.PSObject.Properties[$key]) { continue }
                            $a = @($j.$key)
                            $vi = [Array]::IndexOf($a, '--vision')
                            if ($vi -ge 0 -and ($vi + 1) -lt $a.Count) {
                                if ($key -eq 'args') { $j | Add-Member -NotePropertyName vision_arg_off -NotePropertyValue (@($a[$vi], $a[$vi + 1])) -Force }
                                $newA = @()
                                for ($k = 0; $k -lt $a.Count; $k++) { if ($k -eq $vi -or $k -eq ($vi + 1)) { continue }; $newA += $a[$k] }
                                $j.$key = $newA
                            }
                        }
                    }
                } elseif ($j.PSObject.Properties['vision_off']) {
                    $j | Add-Member -NotePropertyName vision -NotePropertyValue $j.vision_off -Force
                    $j.PSObject.Properties.Remove('vision_off')
                    if ($j.PSObject.Properties['vision_arg_off']) {
                        foreach ($key in @('args', 'args_written')) {
                            if ($j.PSObject.Properties[$key]) { $j.$key = @(@($j.$key) + @($j.vision_arg_off)) }
                        }
                        $j.PSObject.Properties.Remove('vision_arg_off')
                    }
                }
            } else {
                $note = 'mcp_off_' + $Feature
                if ($on) {
                    $mc = $j.mcp_servers
                    if ($mc -and $mc.PSObject.Properties[$Feature]) {
                        $j | Add-Member -NotePropertyName $note -NotePropertyValue $mc.$Feature -Force
                        $mc.PSObject.Properties.Remove($Feature)
                    }
                } elseif ($j.PSObject.Properties[$note]) {
                    if (-not $j.PSObject.Properties['mcp_servers']) { $j | Add-Member -NotePropertyName mcp_servers -NotePropertyValue (New-Object PSObject) }
                    $j.mcp_servers | Add-Member -NotePropertyName $Feature -NotePropertyValue $j.$note -Force
                    $j.PSObject.Properties.Remove($note)
                }
            }
            [IO.File]::WriteAllText($c, ($j | ConvertTo-Json -Depth 10), $utf8)
        } catch { Write-Log ("Toggle failed for {0}: {1}" -f $c, $_.Exception.Message) }
    }
    # keep the manifest entries in sync (used by the launcher and the menu display)
    foreach ($m in @($script:M.models)) {
        try {
            $j2 = Get-Content -LiteralPath ([string]$m.config) -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($Feature -eq 'images') { $m.images = Test-ModelFeatureOn $j2 'images' }
            elseif ($Feature -eq 'web') { $m.web = [bool]($j2.mcp_servers -and $j2.mcp_servers.PSObject.Properties['web']) }
            elseif ($Feature -eq 'files') {
                $mc = $j2.mcp_servers
                if ($mc -and $mc.PSObject.Properties['files']) { $m.filesDir = Join-Path (Split-Path -Parent $script:TrayDir) 'files' }
                else { $m.filesDir = '' }
            }
        } catch { }
    }
    $st = Get-ModelState
    if ($st.Ready -or $st.Loading) {
        $reload = if ($st.Entry) { $st.Entry } else { $null }
        Stop-Model
        if ($reload) { Start-Model $reload }
    }
    Write-Log ("{0}: {1} for all models." -f $what, $action)
    $script:TrayIcon.ShowBalloonTip(4000, 'Strata AVX Installer', ("{0}: {1} for all models." -f $what, $action), [System.Windows.Forms.ToolTipIcon]::Info)
}

function Update-ContextDialog {
    # enables the custom field and shows the RAM cost of the selected size
    $custom = ($cmb.SelectedIndex -eq $values.Count)
    $num.Enabled = $custom
    if (-not $custom -and $cmb.SelectedIndex -ge 0) { $num.Value = $values[$cmb.SelectedIndex] }
    # int8 K/V cache: 10,560 bytes per token
    $kv.Text = 'K/V cache of this size: about {0:N1} GB of RAM' -f ([double]$num.Value * 10560 / 1GB)
}

function Show-ContextChooser {
    # Tray menu on [CONTEXT]: pick a size or type one; a running model is closed, the context of ALL
    # models changes, and the model that was running before is loaded again.
    $values = @(65536, 131072, 196608, 262144, 393216, 524288, 655360, 786432, 917504, 1048576)
    $current = Get-ConfiguredContext
    $ramText = ''
    try { $ramText = ' - this PC has {0} GB' -f [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB) } catch { }

    # same client size as "Remove installed models"
    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Context size - all models'
    $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.MaximizeBox = $false
    $form.ClientSize = New-Object System.Drawing.Size(400, 308)

    $lblSize = New-Object System.Windows.Forms.Label
    $lblSize.Text = 'Context size:'; $lblSize.AutoSize = $true; $lblSize.Location = New-Object System.Drawing.Point(12, 15)
    $cmb = New-Object System.Windows.Forms.ComboBox
    $cmb.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $cmb.Location = New-Object System.Drawing.Point(112, 12)
    $cmb.Size = New-Object System.Drawing.Size(276, 21)
    $cmb.MaxDropDownItems = 11
    foreach ($v in $values) { [void]$cmb.Items.Add(('{0}  ({1:N0} tokens)' -f (Format-Context $v), $v)) }
    [void]$cmb.Items.Add('Custom ...')

    $lblCustom = New-Object System.Windows.Forms.Label
    $lblCustom.Text = 'Custom tokens:'; $lblCustom.AutoSize = $true; $lblCustom.Location = New-Object System.Drawing.Point(12, 46)
    $num = New-Object System.Windows.Forms.NumericUpDown
    $num.Location = New-Object System.Drawing.Point(112, 43)
    $num.Size = New-Object System.Drawing.Size(110, 21)
    $num.Minimum = 8192; $num.Maximum = 1048576; $num.Increment = 1024
    $num.Value = [math]::Max(8192, [math]::Min(1048576, $current))
    $lblRange = New-Object System.Windows.Forms.Label
    $lblRange.Text = '8192 - 1048576 (1M)'; $lblRange.AutoSize = $true; $lblRange.Location = New-Object System.Drawing.Point(232, 46)

    $kv = New-Object System.Windows.Forms.Label
    $kv.AutoSize = $true; $kv.Location = New-Object System.Drawing.Point(12, 76)

    $grp = New-Object System.Windows.Forms.GroupBox
    $grp.Text = 'Recommended (estimates){0}' -f $ramText
    $grp.Location = New-Object System.Drawing.Point(12, 100)
    $grp.Size = New-Object System.Drawing.Size(376, 104)
    $tbl = New-Object System.Windows.Forms.Label
    $tbl.Font = New-Object System.Drawing.Font('Consolas', 9)
    $tbl.Location = New-Object System.Drawing.Point(12, 20)
    $tbl.Size = New-Object System.Drawing.Size(356, 78)
    $tbl.Text = (@('16 GB RAM          64K', '24 GB RAM          128K', '32 GB RAM          256K - 512K',
                   '48 GB RAM          512K - 768K', '64 GB RAM or more  up to 1M') -join "`r`n")
    [void]$grp.Controls.Add($tbl)

    $warn = New-Object System.Windows.Forms.Label
    $warn.Location = New-Object System.Drawing.Point(12, 214)
    $warn.Size = New-Object System.Drawing.Size(376, 44)
    $warn.Text = 'Too large a context makes Windows swap to disk and the model gets much slower. The size applies to ALL models; a running model is closed and reloaded.'

    $ok = New-Object System.Windows.Forms.Button
    $ok.Text = 'Apply'; $ok.Size = New-Object System.Drawing.Size(90, 28); $ok.Location = New-Object System.Drawing.Point(12, 268)
    $ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $cancel = New-Object System.Windows.Forms.Button
    $cancel.Text = 'Cancel'; $cancel.Size = New-Object System.Drawing.Size(90, 28); $cancel.Location = New-Object System.Drawing.Point(112, 268)
    $cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $form.AcceptButton = $ok; $form.CancelButton = $cancel
    foreach ($c in @($lblSize, $cmb, $lblCustom, $num, $lblRange, $kv, $grp, $warn, $ok, $cancel)) { [void]$form.Controls.Add($c) }

    $index = [Array]::IndexOf($values, $current)
    $cmb.SelectedIndex = if ($index -ge 0) { $index } else { $values.Count }
    Update-ContextDialog
    $cmb.Add_SelectedIndexChanged({ Update-ContextDialog })
    $num.Add_ValueChanged({ Update-ContextDialog })

    $r = $form.ShowDialog()
    $tokens = [int]$num.Value
    $form.Dispose()
    if ($r -ne [System.Windows.Forms.DialogResult]::OK -or $tokens -eq $current) { return }
    $st = Get-ModelState
    $reload = if ($st.Ready -and $st.Entry) { $st.Entry } else { $null }
    if ($st.Ready -or $st.Loading) { Stop-Model }
    Set-AllConfigsContext $tokens | Out-Null
    Write-Log ('Context set to {0} tokens for all models.' -f $tokens)
    $script:TrayIcon.ShowBalloonTip(4000, 'Strata AVX Installer', ('Context: {0} for all models.' -f (Format-Context $tokens)), [System.Windows.Forms.ToolTipIcon]::Info)
    if ($reload) { Start-Model $reload }
}

function Show-SupportDialog {
    # Tray menu "About / Support this project": Strata icon on top, info text and a list of
    # the support services (names only; the [Donate] button stays grey until one is picked).
    # Same client size and button layout as "Remove installed models" / "Context size - all models".
    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'About / Support this project'
    $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.MaximizeBox = $false
    $form.ClientSize = New-Object System.Drawing.Size(400, 308)

    # icon centred at the top, version lines right below it (left-aligned under the icon column)
    $icoPath = [string]$script:M.icon
    if (-not $icoPath -or -not (Test-Path -LiteralPath $icoPath)) { $icoPath = 'C:\AI\Strata-data\icons\strata.ico' }
    $pic = New-Object System.Windows.Forms.PictureBox
    $pic.Size = New-Object System.Drawing.Size(32, 32)
    $pic.Location = New-Object System.Drawing.Point(184, 8)   # (400 - 32) / 2 = centred
    $pic.SizeMode = [System.Windows.Forms.PictureBoxSizeMode]::Zoom
    $ico = New-IconObject $icoPath
    if ($ico) { try { $pic.Image = $ico.ToBitmap() } catch { } }

    # three explicit lines (building them inside an array with -f swallowed the other lines)
    $strataVer = if ($script:M.PSObject.Properties['strataTag'] -and [string]$script:M.strataTag) { ([string]$script:M.strataTag).TrimStart('v') } else { 'unknown' }
    $engineVer = if ($script:M.PSObject.Properties['engine'] -and [string]$script:M.engine) { ([string]$script:M.engine).TrimStart('v') } else { '' }
    $engineTxt = if ($engineVer) { 'v' + $engineVer } else { 'N/A' }
    $verLine1 = 'Strata AVX Installer v' + [string]$script:M.version
    $verLine2 = 'Based on Strata v' + $strataVer + ' - Engine ' + $engineTxt
    $verLine3 = 'Author: Marcin Grygiel aka First Ever'
    # AutoSize with TextAlign: the three lines are centred as a block in the whole dialog width
    $verLbl = New-Object System.Windows.Forms.Label
    $verLbl.AutoSize = $true
    $verLbl.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
    $verLbl.Text = ($verLine1 + "`r`n" + $verLine2 + "`r`n" + $verLine3)
    $form.Controls.Add($verLbl)
    # recentre after AutoSize has measured the block: left edge = (400 - width) / 2, top at 44
    $verLbl.Location = New-Object System.Drawing.Point([math]::Max(0, (400 - $verLbl.Width) / 2), 44)

    # info text in a framed box, the same pattern as the "Recommended" table of "Context size"
    $grp = New-Object System.Windows.Forms.GroupBox
    $grp.Text = 'About this project'
    $grp.Location = New-Object System.Drawing.Point(12, 92)
    $grp.Size = New-Object System.Drawing.Size(376, 142)
    $info = New-Object System.Windows.Forms.Label
    $info.Location = New-Object System.Drawing.Point(12, 20)
    $info.Size = New-Object System.Drawing.Size(352, 112)
    $info.Text = ("Strata AVX Installer builds the Strata engine on your own PC`r`n" +
                  "for AVX CPUs and deploys large GGUF models fully offline -`r`n" +
                  "private, local, with nothing leaving your machine.`r`n`r`n" +
                  "The GGUF model database is continuously updated for accurate`r`n" +
                  "model recognition across modern and legacy hardware.`r`n`r`n" +
                  "If this tool saved you time or brought a private AI assistant`r`n" +
                  "to older hardware, please consider supporting development.")
    [void]$grp.Controls.Add($info)

    # "Support on:" row: the list is centred in the window (centre at 200 px) and both neighbours
    # sit 10 px away from it - label ends at 97, Donate starts at 303, so the gaps are equal
    $lblSup = New-Object System.Windows.Forms.Label
    $lblSup.Text = 'Support on:'; $lblSup.TextAlign = [System.Drawing.ContentAlignment]::MiddleRight
    $lblSup.Location = New-Object System.Drawing.Point(12, 240); $lblSup.Size = New-Object System.Drawing.Size(85, 21)
    $cmb = New-Object System.Windows.Forms.ComboBox
    $cmb.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $cmb.Location = New-Object System.Drawing.Point(107, 237)
    $cmb.Size = New-Object System.Drawing.Size(186, 21)   # centred: (400 - 186) / 2 = 107
    # the list shows the service names only; the addresses stay in $script:SupportLinks
    foreach ($k in @($script:SupportLinks.Keys | Sort-Object)) { [void]$cmb.Items.Add($k) }
    $donate = New-Object System.Windows.Forms.Button
    $donate.Text = 'Donate'; $donate.Size = New-Object System.Drawing.Size(85, 25); $donate.Location = New-Object System.Drawing.Point(303, 236)   # 10 px right of the centred list
    $donate.Enabled = $false   # grey until a support service is picked in the list
    $cmb.Add_SelectedIndexChanged({ $donate.Enabled = ($cmb.SelectedIndex -ge 0) })
    # Buy Me a Coffee is preselected, so [Donate] is ready right away
    $coffeeIdx = $cmb.Items.IndexOf('Buy Me a Coffee')
    if ($coffeeIdx -ge 0) { $cmb.SelectedIndex = $coffeeIdx; $donate.Enabled = $true }
    $donate.Add_Click({
        $i = $cmb.SelectedIndex
        if ($i -ge 0) { try { Start-Process ([string]$script:SupportLinks[$cmb.Items[$i]]) } catch { } }
    })

    # bottom row: four site buttons 85x28, evenly spaced, the last one ends 12 px from the right edge
    $b1 = New-Object System.Windows.Forms.Button
    $b1.Text = 'Strata AVX'; $b1.Size = New-Object System.Drawing.Size(85, 28); $b1.Location = New-Object System.Drawing.Point(12, 268)
    $b1.Add_Click({ try { Start-Process 'https://github.com/FirstEverTech/Strata-AVX-Installer' } catch { } })
    $b2 = New-Object System.Windows.Forms.Button
    $b2.Text = 'GitHub'; $b2.Size = New-Object System.Drawing.Size(85, 28); $b2.Location = New-Object System.Drawing.Point(109, 268)
    $b2.Add_Click({ try { Start-Process 'https://github.com/FirstEverTech' } catch { } })
    $b3 = New-Object System.Windows.Forms.Button
    $b3.Text = 'Website'; $b3.Size = New-Object System.Drawing.Size(85, 28); $b3.Location = New-Object System.Drawing.Point(206, 268)
    $b3.Add_Click({ try { Start-Process 'https://www.firstever.tech' } catch { } })
    $b4 = New-Object System.Windows.Forms.Button
    $b4.Text = 'LinkedIn'; $b4.Size = New-Object System.Drawing.Size(85, 28); $b4.Location = New-Object System.Drawing.Point(303, 268)
    $b4.Add_Click({ try { Start-Process 'https://www.linkedin.com/in/marcin-grygiel' } catch { } })

    foreach ($c in @($pic, $verLbl, $grp, $lblSup, $cmb, $donate, $b1, $b2, $b3, $b4)) { [void]$form.Controls.Add($c) }
    [void]$form.ShowDialog()
    $form.Dispose()
}

function Remove-InstalledModels($menuItems) {
    # Lists the model folders under <root>\Strata-data\models and deletes the selected ones:
    # model folder, expert pack, run config, log, desktop shortcut; hides the menu entry.
    $dataDir = Split-Path -Parent $script:TrayDir
    $modelsRoot = Join-Path $dataDir 'models'
    if (-not (Test-Path -LiteralPath $modelsRoot)) { return }
    $installed = @(Get-ChildItem -LiteralPath $modelsRoot -Directory | Where-Object { $_.Name -ne '_shared' -and $_.Name -ne '_other' } | Sort-Object Name | ForEach-Object { $_.Name })
    # v2026.12.0002: model folders inside _other are listed one by one (_other\<name>); the _other folder itself stays
    $installed += @(Get-ChildItem -LiteralPath (Join-Path $modelsRoot '_other') -Directory -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object { '_other\' + $_.Name })
    $installed += @($script:M.models | Where-Object { [string]$_.id -match '^(nemochonk|muse-glimmer|deepseek-v4)' } | ForEach-Object { [string]$_.id }) # v2026.12.0005
    if ($installed.Count -eq 0) {
        $script:TrayIcon.ShowBalloonTip(4000, 'Strata AVX Installer', 'No models are installed.', [System.Windows.Forms.ToolTipIcon]::Info)
        return
    }
    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Remove installed models'
    $form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.MaximizeBox = $false
    $h = 220   # fixed: the same window size as "Context size"
    # client area (without title bar and borders): the buttons end at $h + 76, 12 px above the bottom edge
    $form.ClientSize = New-Object System.Drawing.Size(400, ($h + 88))
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = 'Check the models to remove (their files are deleted from disk):'
    $lbl.AutoSize = $true
    $lbl.Location = New-Object System.Drawing.Point(12, 12)
    $cl = New-Object System.Windows.Forms.CheckedListBox
    $cl.CheckOnClick = $true
    $cl.Location = New-Object System.Drawing.Point(12, 38)
    $cl.Size = New-Object System.Drawing.Size(376, $h)
    foreach ($i in $installed) { [void]$cl.Items.Add($i) }
    $ok = New-Object System.Windows.Forms.Button
    $ok.Text = 'Remove'; $ok.Size = New-Object System.Drawing.Size(90, 28); $ok.Location = New-Object System.Drawing.Point(12, ($h + 48))
    $ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $cancel = New-Object System.Windows.Forms.Button
    $cancel.Text = 'Cancel'; $cancel.Size = New-Object System.Drawing.Size(90, 28); $cancel.Location = New-Object System.Drawing.Point(112, ($h + 48))
    $cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $form.AcceptButton = $ok
    [void]$form.Controls.Add($lbl); [void]$form.Controls.Add($cl); [void]$form.Controls.Add($ok); [void]$form.Controls.Add($cancel)
    $r = $form.ShowDialog()
    $checked = @()
    if ($r -eq [System.Windows.Forms.DialogResult]::OK) {
        for ($i = 0; $i -lt $installed.Count; $i++) { if ($cl.GetItemChecked($i)) { $checked += $installed[$i] } }
    }
    $form.Dispose()
    if ($checked.Count -eq 0) { return }
    $answer = [System.Windows.Forms.MessageBox]::Show(
        ('Remove {0} model(s)? The model files, expert packs, configs and shortcuts are deleted.' -f $checked.Count),
        'Confirm removal',
        [System.Windows.Forms.MessageBoxButtons]::YesNo,
        [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    $desktop = [Environment]::GetFolderPath('Desktop')
    foreach ($entry in $checked) {
        # v2026.12.0002: '_other\<name>' removes that model folder (and its prepared install, when
        # there is one); the (empty) _other folder itself stays
        $id = $entry
        $removePaths = @((Join-Path $modelsRoot $id), (Join-Path (Join-Path $dataDir 'packs') $id))
        if ($id -like 'nemochonk-*-gsq-rco') { $removePaths = @(Join-Path $dataDir 'nemochonk') } # v2026.12.0005: the engine build stays
        if ($id -like 'muse-glimmer-*-gsq-rco') { $removePaths = @(Join-Path $dataDir 'glimmer') } # v2026.12.0007
        if ($id -like 'deepseek-v4*') { $removePaths = @(Join-Path $dataDir 'deepseek41') } # v2026.12.0009
        if ($id -like '_other\*') {
            $id = $id.Substring('_other\'.Length)
            $removePaths = @((Join-Path $modelsRoot ('_other\' + $id)), (Join-Path (Join-Path $dataDir 'packs') $id))
        }
        try {
            foreach ($p in $removePaths) {
                if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force }
            }
            foreach ($m in @($script:M.models)) {
                if ([string]$m.id -ne $id) { continue }
                if ($m.config -and (Test-Path -LiteralPath ([string]$m.config))) { Remove-Item -LiteralPath ([string]$m.config) -Force }
                $log = if ($m.config) { [System.IO.Path]::ChangeExtension([string]$m.config, '.log') } else { '' }
                if ($log -and (Test-Path -LiteralPath $log)) { Remove-Item -LiteralPath $log -Force }
                if ($m.title) {
                    try { Get-ChildItem -LiteralPath $desktop -Filter '*.lnk' | Where-Object { $_.Name -like ('*' + $m.title + '*') } | Remove-Item -Force } catch { }
                }
                foreach ($mi in @($menuItems)) { if ([string]$mi.Tag.id -eq $id) { $mi.Visible = $false } }
            }
            Write-Log ('Removed model: {0}' -f $id)
        } catch { Write-Log ('Remove failed for {0}: {1}' -f $id, $_.Exception.Message) }
    }
    # drop the removed entries from the manifest so a later tray restart does not resurrect them
    try {
        $keep = @($script:M.models | Where-Object { $checked -notcontains [string]$_.id })
        $script:M.models = $keep
        [IO.File]::WriteAllText($Manifest, (ConvertTo-Json -InputObject $script:M -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
    } catch { }
}

function New-IconObject([string]$Path, [int]$Size = 0) {
    try {
        if ($Path -and (Test-Path -LiteralPath $Path)) {
            if ($Size -gt 0) { return (New-Object System.Drawing.Icon($Path, $Size, $Size)) }
            return (New-Object System.Drawing.Icon($Path))
        }
    } catch { }
    return $null
}

# ---------------------------------------------------------------- main
# v2026.12.0004: background update check (the menu is never blocked). Installer: .ver file; Strata: release tags,
# only in the "latest" mode (a pinned or high-performance choice is not a reason to update).
function Get-SavedStrataMode {
    try {
        $f = Join-Path (Split-Path -Parent $script:TrayDir) 'installer-settings.json'
        if (Test-Path -LiteralPath $f) {
            $m = [string](Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json).strataMode
            if ($m) { return $m }
        }
    } catch { }
    return 'latest'
}

function Start-UpdateCheck {
    try {
        $mode = Get-SavedStrataMode
        $ps = [powershell]::Create()
        $code = {
            param($VerUrl, $TagsUrl, $Mode)
            $r = [pscustomobject]@{ Ok = $false; Tool = ''; Strata = '' }
            try {
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                $h = @{ 'User-Agent' = 'Strata-AVX-Installer-Tray' }
                $t = (Invoke-WebRequest -Uri ($VerUrl + '?t=' + (Get-Date -Format 'yyyyMMddHHmmss')) -UseBasicParsing -TimeoutSec 15 -Headers $h -ErrorAction Stop).Content
                if ($t -is [byte[]]) { $t = [Text.Encoding]::UTF8.GetString($t) }
                $r.Tool = ([string]$t).Trim()
                $okStrata = $true
                if ($Mode -eq 'latest') {
                    $okStrata = $false
                    $best = $null
                    for ($p = 1; $p -le 5; $p++) {
                        $json = [string](Invoke-WebRequest -Uri ($TagsUrl + $p) -UseBasicParsing -TimeoutSec 15 -Headers $h -ErrorAction Stop).Content
                        $items = ConvertFrom-Json $json
                        foreach ($it in $items) {
                            if ([string]$it.name -match '^v(\d+\.\d+\.\d+(?:\.\d+)?)$') {
                                $v = [version]$Matches[1]
                                if ($null -eq $best -or $v -gt $best) { $best = $v }
                            }
                        }
                        if (@($items).Count -lt 100) { break }
                    }
                    if ($best) { $r.Strata = $best.ToString(); $okStrata = $true }
                }
                $r.Ok = (($r.Tool -ne '') -and $okStrata)
            } catch { }
            return $r
        }
        [void]$ps.AddScript($code.ToString()).AddArgument($script:UpdVerUrl).AddArgument($script:UpdTagsUrl).AddArgument($mode)
        $script:UpdJob = [pscustomobject]@{ Ps = $ps; Handle = $ps.BeginInvoke() }
    } catch {
        $script:UpdJob = $null
        $script:UpdNext = (Get-Date).AddMinutes(30)
        Write-Log ('Update check could not start: {0}' -f $_.Exception.Message)
    }
}

function Complete-UpdateCheck {
    $job = $script:UpdJob
    if (-not $job -or -not $job.Handle.IsCompleted) { return }
    $script:UpdJob = $null
    $res = $null
    try { $res = @($job.Ps.EndInvoke($job.Handle)) | Select-Object -Last 1 } catch { Write-Log ('Update check failed: {0}' -f $_.Exception.Message) }
    try { $job.Ps.Dispose() } catch { }
    if (-not $res -or -not $res.Ok) { $script:UpdNext = (Get-Date).AddMinutes(5); return } # no network yet after logon: try again soon
    $script:UpdNext = (Get-Date).AddHours(6)
    $notes = @()
    $script:UpdToolNew = $false
    try {
        $cur = [version](([string]$script:M.version) -replace '[^0-9.]', '')
        if ([version](([string]$res.Tool) -replace '[^0-9.]', '') -gt $cur) {
            $script:UpdToolNew = $true
            $notes += ('Installer {0} (installed {1})' -f $res.Tool, $script:M.version)
        }
    } catch { }
    try {
        if ($res.Strata -and (([string]$script:M.strataTag) -match '(\d+\.\d+\.\d+(?:\.\d+)?)')) {
            $inst = $Matches[1]
            if ([version]$res.Strata -gt [version]$inst) { $notes += ('Strata {0} (installed {1})' -f $res.Strata, $inst) }
        }
    } catch { }
    if ($script:MiUpdate) {
        if ($notes.Count -gt 0) {
            $script:MiUpdate.Text = 'Update Strata AVX (Update Available)'
            $script:MiUpdate.ToolTipText = ($notes -join "`n")
        } else {
            $script:MiUpdate.Text = 'Update Strata AVX'
            $script:MiUpdate.ToolTipText = ''
        }
    }
    Write-Log ('Update check: {0}' -f $(if ($notes.Count -gt 0) { $notes -join '; ' } else { 'up to date' }))
}

function Invoke-TrayMode {
    $created = $false
    $script:TrayMutex = New-Object System.Threading.Mutex($true, $script:MutexName, [ref]$created)
    if (-not $created) { return }

    $script:M = Read-Manifest
    Repair-SiteLinks # v2026.12.0002: manifest entries without a site link get it from the database
    try { Remove-Item -LiteralPath $script:CmdFile -Force -ErrorAction SilentlyContinue } catch { }
    try { (@{ Pid = $PID } | ConvertTo-Json) | Set-Content -LiteralPath $script:StateFile -Encoding UTF8 } catch { }
    Write-Log ('Tray started (PID {0}).' -f $PID)

    $script:TrayIcon = New-Object System.Windows.Forms.NotifyIcon
    $ic = New-IconObject ([string]$script:M.icon)
    if ($ic) { $script:TrayIcon.Icon = $ic } else { $script:TrayIcon.Icon = [System.Drawing.SystemIcons]::Application }
    $script:TrayIcon.Text = 'Strata AVX - Not loaded'

    $mono = New-Object System.Drawing.Font('Consolas', 9)
    $menu = New-Object System.Windows.Forms.ContextMenuStrip
    function New-MenuItem([string]$Text) { return (New-Object System.Windows.Forms.ToolStripMenuItem $Text) }
    function New-MenuSep { return (New-Object System.Windows.Forms.ToolStripSeparator) }

    # v2026.12.0002: three-line header - title, one version line, database date line
    $dbDate = if ($script:M.PSObject.Properties['dbDate'] -and [string]$script:M.dbDate) { ([string]$script:M.dbDate).Trim() } else { '2026-12-14' }
    # v2026.12.0002: bold title line with the tool version (the custom two-font renderer was
    # removed: it crashed the tray; a ToolStripMenuItem has a single font, so the whole line is bold)
    $ti = New-IconObject ([string]$script:M.icon) 16
    $miTitle = New-MenuItem ('Strata AVX Installer v' + $script:M.version) # v2026.12.0002: title wording
    try { $miTitle.Font = New-Object System.Drawing.Font($miTitle.Font, [System.Drawing.FontStyle]::Bold) } catch { }
    if ($ti) { try { $miTitle.Image = $ti.ToBitmap() } catch { } }
    $miTitle.Add_Click({ try { Start-Process ([string]$script:M.projectUrl) } catch { } })
    $strataVerText = if ($script:M.strataTag) { ([string]$script:M.strataTag).TrimStart('v') } else { '(version unknown)' }
    $enginePart = if ($script:M.PSObject.Properties['engine'] -and [string]$script:M.engine) { ' - Engine v' + ([string]$script:M.engine).TrimStart('v') } else { '' }
    $miBase = New-MenuItem ('Based on Strata v{0}{1}' -f $strataVerText, $enginePart) # v2026.12.0002: the Strata version only
    $miBase.Add_Click({ try { Start-Process ([string]$script:M.strataUrl) } catch { } })
    $miDb = New-MenuItem ('GGUF LLMs Database: ' + $dbDate) # v2026.12.0002: database date on its own line
    $miDb.Add_Click({ try { Start-Process 'https://github.com/FirstEverTech/Strata-AVX-Installer/edit/main/data/gguf-llms-latest.md' } catch { } }) # v2026.12.0002: opens the database in the repository
    [void]$menu.Items.Add($miTitle)
    [void]$menu.Items.Add($miBase)
    [void]$menu.Items.Add($miDb)
    [void]$menu.Items.Add((New-MenuSep))

    $modelItems = @()
    # installed models first by their number (smallest on top), then the letter-tagged ones
    # that are not on the database list (A, B, C ... in install order)
    $modelSorted = @(@($script:M.models) | Where-Object { $_.tag -match '^\d+$' } | Sort-Object { [int]$_.tag }) +
                     @(@($script:M.models) | Where-Object { -not ($_.tag -match '^\d+$') } | Sort-Object { [string]$_.tag })
    foreach ($m in $modelSorted) {
        if (-not (Test-Path -LiteralPath ([string]$m.config))) { continue }
        $tagPrefix = if ($m.tag) { '[' + [string]$m.tag + '] ' } else { '' }
        $mi = New-MenuItem ($tagPrefix + [string]$m.title)
        $mi.Tag = $m
        $mic = New-IconObject ([string]$m.icon) 16
        if (-not $mic) { $mic = New-IconObject ([string]$script:M.hfIcon) 16 }
        if ($mic) { try { $mi.Image = $mic.ToBitmap() } catch { } }
        $mi.Add_Click({ param($sender, $e) try { Start-Model $sender.Tag } catch { Write-Log ('Start failed: {0}' -f $_.Exception.Message) } })
        [void]$menu.Items.Add($mi)
        $modelItems += $mi
    }
    if ($modelItems.Count -eq 0) {
        $none = New-MenuItem 'No models installed'
        $none.Enabled = $false
        [void]$menu.Items.Add($none)
    }
    $miTrend = New-MenuItem 'Trending LLMs on Hugging Face'
    $thic = New-IconObject ([string]$script:M.hfIcon) 16
    if ($thic) { try { $miTrend.Image = $thic.ToBitmap() } catch { } }
    $miTrend.Add_Click({ try { Start-Process 'https://huggingface.co/models?library=gguf&sort=trending' } catch { } })
    [void]$menu.Items.Add($miTrend)
    [void]$menu.Items.Add((New-MenuSep))

    $tags = @('[MODEL]', '[CHAT]', '[API]', '[CONTEXT]', '[IMAGES]', '[WEB]', '[FILES]', '[MONITOR]', '[SPEED]')
    $info = @{}
    foreach ($t in $tags) {
        $i = New-MenuItem ('{0,-12}N/A' -f $t)
        $i.Font = $mono
        # v2026.12.0002: [CONTEXT] and the feature items stay clickable: [CONTEXT] opens the context
        # chooser (128K ... 1M); [IMAGES], [WEB] and [FILES] turn that feature off or on for all models
        $i.Enabled = ($t -in @('[CONTEXT]', '[IMAGES]', '[WEB]', '[FILES]'))
        $info[$t] = $i
        [void]$menu.Items.Add($i)
    }
    [void]$menu.Items.Add((New-MenuSep))

    $miStop   = New-MenuItem 'Stop running LLM model'
    # v2026.12.0002: the version comes from the manifest (read from strata_benchmark.py by the installer); no version known: no number
    $benchLabel = 'Run LLM Benchmark'
    if ($script:M.PSObject.Properties['benchVersion'] -and [string]$script:M.benchVersion) { $benchLabel += ' v' + ([string]$script:M.benchVersion).TrimStart('v') }
    $miBench  = New-MenuItem $benchLabel
    # v2026.12.0008: LLM IQ test, both test entries with their own icons
    $iqLabel = 'Run LLM IQ Test'
    $iqVer = Get-IqVersion
    if (-not $iqVer) { $iqVer = '1.0.0' }
    $miIq = New-MenuItem ($iqLabel + ' v' + $iqVer)
    foreach ($pair in @(@($miBench, 'benchIcon'), @($miIq, 'iqIcon'))) {
        if (-not $script:M.PSObject.Properties[$pair[1]]) { continue }
        $pic = New-IconObject ([string]$script:M.($pair[1])) 16
        if ($pic) { try { $pair[0].Image = $pic.ToBitmap() } catch { } }
    }
    $miIq.Enabled = ($modelItems.Count -gt 0)
    $miRemove = New-MenuItem 'Remove installed model(s)' # v2026.12.0002: shorter label
    $miStop.Enabled = $false; $miBench.Enabled = $false
    [void]$menu.Items.Add($miStop)
    [void]$menu.Items.Add($miRemove)
    [void]$menu.Items.Add((New-MenuSep))
    [void]$menu.Items.Add($miBench)
    [void]$menu.Items.Add($miIq)
    [void]$menu.Items.Add((New-MenuSep))
    $miConfig = New-MenuItem 'Configure Strata AVX'
    $miConfig.Add_Click({
        try {
            $inst = [string]$script:M.installer
            if ($inst -and (Test-Path -LiteralPath $inst)) {
                Start-Process -FilePath $script:PsExe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $inst))
            } else {
                $script:TrayIcon.ShowBalloonTip(5000, 'Strata AVX Installer', 'The installer script was not found; run it from its folder.', [System.Windows.Forms.ToolTipIcon]::Warning)
            }
        } catch { Write-Log ('Configure failed: {0}' -f $_.Exception.Message) }
    })
    [void]$menu.Items.Add($miConfig)
    $miUpdate = New-MenuItem 'Update Strata AVX'
    $miUpdate.Add_Click({
        try {
            if ($script:UpdToolNew -and [string]$script:M.releaseUrl) { Start-Process ([string]$script:M.releaseUrl); return } # v2026.12.0004: a newer installer is taken from its release page (-Update keeps the installed installer)
            $inst = [string]$script:M.installer
            if ($inst -and (Test-Path -LiteralPath $inst)) {
                # <root>\Strata-data\tray -> <root>; a trailing backslash is doubled so it does not escape the quote
                $root = Split-Path -Parent (Split-Path -Parent $script:TrayDir)
                $rootArg = $root -replace '\\$', '\\'
                Start-Process -FilePath $script:PsExe -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ('"{0}"' -f $inst), '-Update', '-Root', ('"{0}"' -f $rootArg))
            } else {
                $script:TrayIcon.ShowBalloonTip(5000, 'Strata AVX Installer', 'The installer script was not found; run it from its folder.', [System.Windows.Forms.ToolTipIcon]::Warning)
            }
        } catch { Write-Log ('Update failed: {0}' -f $_.Exception.Message) }
    })
    [void]$menu.Items.Add($miUpdate)
    $script:MiUpdate = $miUpdate
    $miSupport = New-MenuItem 'About / Support this project'
    $miSupport.Add_Click({ try { Show-SupportDialog } catch { Write-Log ('Support dialog failed: {0}' -f $_.Exception.Message) } })
    [void]$menu.Items.Add($miSupport)
    [void]$menu.Items.Add((New-MenuSep))
    $miStartup = New-MenuItem 'Startup with Windows (ON)'
    $miExit = New-MenuItem 'Exit'
    [void]$menu.Items.Add($miStartup)
    [void]$menu.Items.Add($miExit)
    $script:TrayIcon.ContextMenuStrip = $menu

    $script:Menu = @{ Info = $info; Stop = $miStop; Bench = $miBench; Iq = $miIq; Startup = $miStartup; Models = $modelItems }

    $refresh = {
        try {
            $st = Get-ModelState
            $script:LastState = $st
            $inf = $script:Menu.Info
            $r = $st.Ready
            # v2026.12.0002: one /metrics read feeds [CONTEXT], [MON] and [SPEED]
            $eng = $null
            if ($st.Info -and $st.Info.Port) { $eng = Get-EngineMetrics $st.Info.Port }
            $monText = 'N/A'; $monColor = [System.Drawing.Color]::White
            $speedText = 'N/A'; $speedColor = [System.Drawing.Color]::White
            if ($eng) {
                $hw = $eng.hardware
                if ($hw) {
                    $cpuP = [double]$hw.cpu
                    $ramP = if ($hw.ram_total) { [int](100 * $hw.ram_used / $hw.ram_total) } else { 0 }
                    $vP = if ($hw.gpu_mem_total) { [int](100 * $hw.gpu_mem_used / $hw.gpu_mem_total) } else { 0 }
                    $monText = ('CPU {0}% | MEM {1}% | VRAM {2}%' -f [int]$cpuP, $ramP, $vP) # v2026.12.0002: CPU / MEM / VRAM labels
                    $worst = [math]::Max($cpuP, [math]::Max($ramP, $vP)) # the busiest value decides the dot
                    $monColor = if ($worst -lt 50) { [System.Drawing.Color]::ForestGreen } elseif ($worst -lt 80) { [System.Drawing.Color]::DarkOrange } else { [System.Drawing.Color]::Firebrick }
                }
                # decode / prefill speed: the live request when there is one, else the newest finished one
                $dec = $null; $pre = $null
                if ($eng.live -and $eng.live.tok_s) { $dec = [double]$eng.live.tok_s }
                if ($eng.live -and $eng.live.prefill_tok_s_mean -gt 0) { $pre = [double]$eng.live.prefill_tok_s_mean }
                $r0 = @($eng.requests | Where-Object { $_ }) | Select-Object -First 1
                if ($null -eq $dec -and $r0 -and $r0.decode_tok_s) { $dec = [double]$r0.decode_tok_s }
                if ($null -eq $pre -and $r0 -and $r0.prompt_ms -gt 0) { $pre = [math]::Round(1000 * $r0.prompt_total / $r0.prompt_ms) }
                if ($null -ne $dec -or $null -ne $pre) {
                    $decTxt = if ($null -ne $dec) { '{0:N1}' -f $dec } else { 'n/a' }
                    $preTxt = if ($null -ne $pre) { '{0:N0}' -f $pre } else { 'n/a' }
                    $speedText = ('Dec: {0} t/s | Pre: {1} t/s' -f $decTxt, $preTxt) # v2026.12.0002: decode | prefill labels
                    if ($null -ne $dec) { $speedColor = if ($dec -ge 100) { [System.Drawing.Color]::ForestGreen } elseif ($dec -ge 50) { [System.Drawing.Color]::DarkOrange } else { [System.Drawing.Color]::Firebrick } }
                }
            }
            foreach ($t in @($inf.Keys)) { if ($t -notin @('[CONTEXT]', '[IMAGES]', '[WEB]', '[FILES]')) { $inf[$t].Enabled = $r } }
            if ($r) {
                $port = $st.Info.Port
                $e = $st.Entry
                $name = if ($e) { [string]$e.title } else { [string]$st.Info.Id }
                $ctx = Format-Context $st.Info.Context
                # v2026.12.0002: "384K (80% used)" from /metrics, with the 75/90 status colors
                $ctxUsed = if ($eng) { Get-ContextFromMetrics $eng } else { $null }
                if ($ctxUsed) { $ctx = '{0} ({1}% used)' -f (Format-Context $ctxUsed.Max), $ctxUsed.Pct }
                $ctxDot = if (-not $ctxUsed) { [System.Drawing.Color]::ForestGreen }
                          elseif ($ctxUsed.Pct -lt 75) { [System.Drawing.Color]::ForestGreen }
                          elseif ($ctxUsed.Pct -lt 90) { [System.Drawing.Color]::DarkOrange }
                          else { [System.Drawing.Color]::Firebrick }
                $img = if ($e) { if ($e.images) { 'On' } else { 'Off' } } else { 'N/A' }
                $web = if ($e) { if ($e.web) { 'On (fetches pages by address)' } else { 'Off' } } else { 'N/A' }
                $fil = if ($e) { if ($e.filesDir) { '{0} (R/W)' -f $e.filesDir } else { 'Off' } } else { 'N/A' } # v2026.12.0002: shorter label
                $v = @{ '[MODEL]' = $name; '[CHAT]' = ('http://127.0.0.1:{0}/' -f $port); '[API]' = ('http://127.0.0.1:{0}/v1' -f $port)
                        '[CONTEXT]' = $ctx; '[IMAGES]' = $img; '[WEB]' = $web; '[FILES]' = $fil; '[MONITOR]' = $monText; '[SPEED]' = $speedText }
            } else {
                $m0 = if ($st.Loading) { if ($script:Starting) { 'Loading: {0}' -f $script:Starting } else { 'Loading ...' } } else { 'Not Loaded' }
                $ctxDot = [System.Drawing.Color]::White # v2026.12.0002: no model loaded
                $v = @{ '[MODEL]' = $m0; '[CHAT]' = 'N/A'; '[API]' = 'N/A'; '[CONTEXT]' = 'N/A'; '[IMAGES]' = 'N/A'; '[WEB]' = 'N/A'; '[FILES]' = 'N/A'; '[MONITOR]' = $monText; '[SPEED]' = $speedText }
            }
            foreach ($t in @($inf.Keys)) { $inf[$t].Text = ('{0,-12}{1}' -f $t, $v[$t]) }
            $script:Menu.Stop.Enabled = ($st.Ready -or $st.Loading)
            $script:Menu.Bench.Enabled = $st.Ready
            $script:Menu.Iq.Enabled = (-not $st.Loading -and @($script:Menu.Models).Count -gt 0) # v2026.12.0008
            foreach ($mi in $script:Menu.Models) {
                $mi.Checked = ($st.Ready -and $st.Entry -and [string]$st.Entry.id -eq [string]$mi.Tag.id)
            }
            $script:Menu.Startup.Text = if (Test-AutostartEnabled) { 'Startup with Windows (ON)' } else { 'Startup with Windows (OFF)' }
            # v2026.12.0002: status dots in front of the tags: green / amber / red
            $gReady = $st.Ready; $gLoading = $st.Loading
            $e = $st.Entry # v2026.12.0002: the running model's manifest entry
            $imgOn = if ($e) { [bool]$e.images } else { $false }
            $webOn = if ($e) { [bool]$e.web } else { $false }
            $filOn = if ($e) { [bool]$e.filesDir } else { $false }
            $tagDots = @{
                '[MODEL]'   = $(if ($gReady) { [System.Drawing.Color]::ForestGreen } elseif ($gLoading) { [System.Drawing.Color]::DarkOrange } else { [System.Drawing.Color]::White })
                '[CHAT]'    = $(if ($gReady) { [System.Drawing.Color]::ForestGreen } else { [System.Drawing.Color]::White })
                '[API]'     = $(if ($gReady) { [System.Drawing.Color]::ForestGreen } else { [System.Drawing.Color]::White })
                '[CONTEXT]' = $ctxDot # v2026.12.0002: green / amber / red by the used context
                '[IMAGES]'  = $(if ($e -and $e.PSObject.Properties['images']) { if ($imgOn) { [System.Drawing.Color]::ForestGreen } else { [System.Drawing.Color]::Firebrick } } else { [System.Drawing.Color]::White })
                '[WEB]'     = $(if ($e -and $e.PSObject.Properties['web']) { if ($webOn) { [System.Drawing.Color]::ForestGreen } else { [System.Drawing.Color]::Firebrick } } else { [System.Drawing.Color]::White })
                '[FILES]'   = $(if ($e -and $e.PSObject.Properties['filesDir']) { if ($filOn) { [System.Drawing.Color]::ForestGreen } else { [System.Drawing.Color]::Firebrick } } else { [System.Drawing.Color]::White })
                '[MONITOR]' = $monColor # v2026.12.0002: the busiest of CPU / RAM / VRAM
                '[SPEED]'   = $(if ($gReady) { $speedColor } else { [System.Drawing.Color]::White }) # v2026.12.0002: decode speed
            }
            foreach ($t in @($inf.Keys)) {
                $txt = ('{0,-12}{1}' -f $t, $v[$t])
                if ($tagDots[$t]) {
                    $mi2 = $inf[$t]
                    $mi2.Image = New-StatusBitmap $tagDots[$t]
                    $mi2.Text = (' {0}' -f $txt)
                } else {
                    $inf[$t].Image = $null
                    $inf[$t].Text = ('   {0}' -f $txt)
                }
            }
        } catch { Write-Log ('Menu refresh failed: {0}' -f $_.Exception.Message) }
    }
    $menu.Add_Opening($refresh)

    $info['[CHAT]'].Add_Click({ try { if ($script:LastState.Ready) { Start-Process ('http://127.0.0.1:{0}/' -f $script:LastState.Info.Port) } } catch { } })
    # v2026.12.0002: [MODEL] opens the model's Hugging Face page; without a saved link an HF search
    $info['[MODEL]'].Add_Click({
        try {
            $e = $script:LastState.Entry
            $url = ''
            if ($e) {
                if ($e.PSObject.Properties['site'] -and [string]$e.site) { $url = [string]$e.site }
                elseif ([string]$e.id) { $url = 'https://huggingface.co/models?search=' + [uri]::EscapeDataString([string]$e.id) } # v2026.12.0002: models outside the list: search by the model id (the file-name prefix), not by the title
            }
            if ($url) { Start-Process $url }
        } catch { }
    })
    $info['[API]'].Add_Click({
        try {
            if ($script:LastState.Ready) {
                [System.Windows.Forms.Clipboard]::SetText(('http://127.0.0.1:{0}/v1' -f $script:LastState.Info.Port))
                $script:TrayIcon.ShowBalloonTip(2000, 'Strata AVX Installer', 'The API address was copied to the clipboard.', [System.Windows.Forms.ToolTipIcon]::Info)
            }
        } catch { }
    })
    $info['[CONTEXT]'].Add_Click({ try { Show-ContextChooser } catch { Write-Log ('Context chooser failed: {0}' -f $_.Exception.Message) } })
    # v2026.12.0002: [IMAGES] / [WEB] / [FILES] toggles (the old "open the files folder" click is
    # replaced by the toggle; the folder itself can still be opened from Explorer)
    $info['[IMAGES]'].Add_Click({ try { Toggle-ModelFeature 'images' } catch { Write-Log ('Images toggle failed: {0}' -f $_.Exception.Message) } })
    $info['[WEB]'].Add_Click({ try { Toggle-ModelFeature 'web' } catch { Write-Log ('Web toggle failed: {0}' -f $_.Exception.Message) } })
    $info['[FILES]'].Add_Click({ try { Toggle-ModelFeature 'files' } catch { Write-Log ('Files toggle failed: {0}' -f $_.Exception.Message) } })
    # v2026.12.0002: [MONITOR] shows the resource use; a click opens the Task Manager
    $info['[MONITOR]'].Add_Click({ try { Start-Process 'taskmgr.exe' } catch { Write-Log ('Task Manager failed to open: {0}' -f $_.Exception.Message) } })
    # v2026.12.0002: [SPEED] click opens the Strata monitor page
    $info['[SPEED]'].Add_Click({ try { if ($script:LastState -and $script:LastState.Ready -and $script:LastState.Info -and $script:LastState.Info.Port) { Start-Process ('http://127.0.0.1:{0}/#monitor' -f $script:LastState.Info.Port) } } catch { Write-Log ('Monitor page failed to open: {0}' -f $_.Exception.Message) } })
    # v2026.12.0002: the title's click handler is set next to the menu header (above); nothing to do here
    $miStop.Add_Click({ try { Stop-Model } catch { Write-Log ('Stop failed: {0}' -f $_.Exception.Message) } })
    $miBench.Add_Click({ try { Start-Benchmark (Get-ModelState) } catch { Write-Log ('Benchmark failed: {0}' -f $_.Exception.Message) } })
    $miIq.Add_Click({ try { Start-IqTest } catch { Write-Log ('IQ test failed: {0}' -f $_.Exception.Message) } })
    $miRemove.Add_Click({ try { Remove-InstalledModels $script:Menu.Models } catch { Write-Log ('Remove failed: {0}' -f $_.Exception.Message) } })
    $miStartup.Add_Click({
        try {
            if (Test-AutostartEnabled) { Remove-Autostart; Write-Log 'Startup with Windows: OFF.' } else { Set-Autostart; Write-Log 'Startup with Windows: ON.' }
        } catch { Write-Log ('Startup toggle failed: {0}' -f $_.Exception.Message) }
    })
    $miExit.Add_Click({ try { $script:TrayExit = $true; [System.Windows.Forms.Application]::Exit() } catch { } })

    # left click opens the same menu as the right click
    $script:TrayIcon.Add_MouseClick({
        param($sender, $e)
        if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
            try {
                $mth = [System.Windows.Forms.NotifyIcon].GetMethod('ShowContextMenu', [System.Reflection.BindingFlags]'Instance,NonPublic')
                [void]$mth.Invoke($script:TrayIcon, $null)
            } catch { }
        }
    })
    $script:TrayIcon.Visible = $true

    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 2000
    $timer.Add_Tick({
        try {
            Complete-UpdateCheck
            if (-not $script:UpdJob -and (Get-Date) -ge $script:UpdNext) {
                Start-UpdateCheck
                if ($script:UpdJob) { $script:UpdNext = (Get-Date).AddHours(6) }
            }
            if (Test-Path -LiteralPath $script:CmdFile) {
                $cmd = ''
                try { $cmd = (Get-Content -LiteralPath $script:CmdFile -Raw -ErrorAction Stop).Trim().ToLower() } catch { }
                Remove-Item -LiteralPath $script:CmdFile -Force -ErrorAction SilentlyContinue
                if ($cmd -eq 'stop') { $script:TrayExit = $true; [System.Windows.Forms.Application]::Exit(); return }
            }
            $up = $false
            foreach ($port in (Get-Ports)) { if (Test-Port $port) { $up = $true } }
            if ($up -and -not $script:UpCache) {
                $st = Get-ModelState
                if ($st.Ready) {
                    $script:UpCache = $true
                    $name = if ($st.Entry) { [string]$st.Entry.title } else { [string]$st.Info.Id }
                    $tip = 'Strata AVX - {0}' -f $name
                    if ($tip.Length -gt 63) { $tip = $tip.Substring(0, 63) }
                    $script:TrayIcon.Text = $tip
                    if ($script:Starting) {
                        $script:TrayIcon.ShowBalloonTip(5000, 'Strata AVX Installer', ('{0} is ready.' -f $name), [System.Windows.Forms.ToolTipIcon]::Info)
                        $script:Starting = ''
                    }
                } else {
                    # v2026.12.0002: the server answers but the model is still loading
                    $script:TrayIcon.Text = 'Strata AVX - Loading'
                }
            } elseif (-not $up -and $script:UpCache) {
                $script:UpCache = $false
                $script:TrayIcon.Text = 'Strata AVX - Not loaded'
            }
        } catch { Write-Log ('Tick error: {0}' -f $_.Exception.Message) }
    })
    $timer.Start()

    try {
        [System.Windows.Forms.Application]::Run()
    } finally {
        $timer.Stop(); $timer.Dispose()
        $script:TrayIcon.Visible = $false
        $script:TrayIcon.Dispose()
        try { (@{ Pid = 0 } | ConvertTo-Json) | Set-Content -LiteralPath $script:StateFile -Encoding UTF8 } catch { }
        Write-Log 'Tray stopped.'
        try { $script:TrayMutex.ReleaseMutex() } catch { }
        $script:TrayMutex.Dispose()
    }
}

try { Invoke-TrayMode } catch { Write-Log ('Fatal: {0}' -f $_.Exception.Message) }
'@

$BenchmarkSource = @'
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
        # (C:\AI\Strata-<version>-avx-cuda-<cuda> or ...-avx-hip-<gfx>) that sits next to the data folder
        best = None
        try:
            for d in os.listdir(os.path.dirname(os.path.dirname(HERE))):
                mm = re.match(r"^Strata-(\d[\d.]*)-avx-(?:cuda|hip)-", d)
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
'@

$script:TrayMutexName = 'Local\FirstEverTech.StrataAVXInstaller.Tray'

function Test-StrataTrayRunning {
    $m = $null
    try {
        if ([System.Threading.Mutex]::TryOpenExisting($script:TrayMutexName, [ref]$m)) { $m.Dispose(); return $true }
    } catch { }
    return $false
}

function Stop-StrataTray([string]$TrayDir) {
    if (-not (Test-StrataTrayRunning)) { return }
    try { Set-Content -LiteralPath (Join-Path $TrayDir 'tray.cmd') -Value 'stop' -Encoding ASCII } catch { }
    for ($i = 0; $i -lt 20; $i++) {
        Start-Sleep -Milliseconds 500
        if (-not (Test-StrataTrayRunning)) { return }
    }
    try {
        $st = Get-Content -LiteralPath (Join-Path $TrayDir 'tray-state.json') -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($st.Pid) { Stop-Process -Id ([int]$st.Pid) -Force -ErrorAction Stop }
    } catch { }
    Start-Sleep -Seconds 1
}

function Install-StrataTray {
    # Writes the tray script and its manifest, (re)starts the tray without elevation. Returns @{ Started; Autostart }.
    param([string]$TrayDir, [string]$IconPath, $Entries, [string]$StrataTag = '', [string]$EngineVersion = '', [string]$HfIcon = '', [hashtable]$DbNoMap = @{}, [string]$NewBuildDir = '', [string]$BenchVersion = '') # v2026.12.0002: re-point kept entries to the new build; v2026.12.0002: benchmark version for the menu label
    New-Item -ItemType Directory -Force -Path $TrayDir | Out-Null
    $manifestPath = Join-Path $TrayDir 'tray.json'
    $scriptPath   = Join-Path $TrayDir 'strata-tray.ps1'
    $firstTime    = -not (Test-Path -LiteralPath $manifestPath)
    $utf8 = New-Object System.Text.UTF8Encoding($false)

    Stop-StrataTray $TrayDir

    # models of earlier runs stay in the menu while their run config exists
    $models = @($Entries)
    if (-not $firstTime) {
        try {
            $old = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($o in @($old.models)) {
                if (-not $o) { continue }
                if (@($Entries | Where-Object { $_.id -eq $o.id }).Count -gt 0) { continue }
                # v2026.12.0002: the previous build folder may be deleted after -Update; point the
                # kept entries at the same files in the new build folder before the path check
                if ($NewBuildDir -and $o.config -and [string]$o.config) {
                    $oLeaf = Split-Path -Leaf ([string]$o.config)
                    $oNewCfg = Join-Path $NewBuildDir $oLeaf
                    if (Test-Path -LiteralPath $oNewCfg) {
                        $o | Add-Member -NotePropertyName config -NotePropertyValue $oNewCfg -Force
                        $o | Add-Member -NotePropertyName launcher -NotePropertyValue (Join-Path $NewBuildDir 'launch.ps1') -Force
                        $o | Add-Member -NotePropertyName buildDir -NotePropertyValue $NewBuildDir -Force
                    }
                }
                if (Test-Path -LiteralPath ([string]$o.config)) {
                    if ([string]$o.id -like 'nemochonk*') { $o | Add-Member -NotePropertyName title -NotePropertyValue $NemoTitle -Force } # v2026.12.0007: renamed
                    if ([string]$o.id -like 'muse-glimmer*') { $o | Add-Member -NotePropertyName title -NotePropertyValue $GlimmerTitle -Force } # v2026.12.0008: renamed
                    $newIcon = Resolve-ModelIcon $o # v2026.12.0005: entries of earlier runs get the current icon
                    if ($newIcon) { $o | Add-Member -NotePropertyName icon -NotePropertyValue $newIcon -Force }
                    $models += $o
                }
            }
        } catch { }
    }
    # every menu entry carries a tag: keep the tags already given, and fill in the missing ones
    # (models kept from earlier runs): database models get their list number, the others the
    # first free letter (A, B, C ...); letters never collide with the numbers
    $usedTags = @()
    foreach ($m in $models) { if ($m -and $m.tag) { $usedTags += [string]$m.tag } }
    foreach ($m in $models) {
        if (-not $m -or [string]$m.tag) { continue }
        $tag = ''
        $dbNo = if ($DbNoMap) { [string]$DbNoMap[[string]$m.id] } else { '' }
        if ($dbNo -and ($usedTags -notcontains $dbNo)) { $tag = $dbNo }
        if (-not $tag) {
            for ($li = 0; $li -lt 52; $li++) {
                $cand = if ($li -lt 26) { [string][char](65 + $li) } else { 'A' + [string][char](65 + $li - 26) }
                if ($usedTags -notcontains $cand) { $tag = $cand; break }
            }
            if (-not $tag) { $tag = 'Z9' }
        }
        $m | Add-Member -NotePropertyName tag -NotePropertyValue $tag -Force
        $usedTags += $tag
    }

    $strataTag = [string]$StrataTag
    if (-not $strataTag) { try { $strataTag = [string](Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json).strataTag } catch { } }
    $strataUrl = 'https://github.com/Niko1221/Strata/releases/latest'
    if ($strataTag -match '^v\d') { $strataUrl = 'https://github.com/Niko1221/Strata/releases/tag/' + $strataTag }
    # engine version for the "Based on Strata" menu entry; kept from the previous manifest when unknown
    $engineVer = [string]$EngineVersion
    if (-not $engineVer) {
        try {
            $oldMan = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($oldMan.PSObject.Properties['engine']) { $engineVer = [string]$oldMan.engine }
        } catch { }
    }
    # v2026.12.0002: benchmark version for the menu label; kept from the previous manifest when unknown
    $benchVer = [string]$BenchVersion
    if (-not $benchVer) {
        try {
            $oldMan2 = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($oldMan2.PSObject.Properties['benchVersion']) { $benchVer = [string]$oldMan2.benchVersion }
        } catch { }
    }
    $manifest = [ordered]@{
        version    = $ScriptVersion
        dbDate     = $DbDate # v2026.12.0002: the model database date shown in the tray menu
        projectUrl = $repoBase
        releaseUrl = ($repoBase + '/releases/latest')
        strataTag  = $strataTag
        strataUrl  = $strataUrl
        engine     = $engineVer
        benchVersion = $benchVer # v2026.12.0002
        installer  = $PSCommandPath
        icon       = $(if ($IconPath) { $IconPath } else { '' })
        hfIcon     = $(if ($HfIcon) { $HfIcon } else { '' })
        benchIcon  = [string](Get-IconFile 'stopwatch') # v2026.12.0008
        iqIcon     = [string](Get-IconFile 'brain') # v2026.12.0008
        models     = $models
    }
    [IO.File]::WriteAllText($manifestPath, (ConvertTo-Json -InputObject $manifest -Depth 6), $utf8)
    [IO.File]::WriteAllText($scriptPath, $TraySource, $utf8)

    # Startup with Windows: ON on the first installation only (a later choice in the menu is kept)
    $runKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
    $runName = 'StrataAVXInstallerTray'
    $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $cmdLine = ('"{0}" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{1}" -Manifest "{2}"' -f $ps, $scriptPath, $manifestPath)
    if ($firstTime) { Set-ItemProperty -Path $runKey -Name $runName -Value $cmdLine -Type String }
    $autostart = $false
    try { $autostart = -not [string]::IsNullOrWhiteSpace((Get-ItemProperty -Path $runKey -Name $runName -ErrorAction Stop).$runName) } catch { }

    # shortcuts: one in the tray folder (used to start the tray without elevation), one in the Start menu, one on the desktop
    $ws = New-Object -ComObject WScript.Shell
    $lnkArgs = ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" -Manifest "{1}"' -f $scriptPath, $manifestPath)
    $lnkPaths = @((Join-Path $TrayDir 'Strata AVX Tray.lnk'))
    $startMenu = Join-Path ([Environment]::GetFolderPath('Programs')) 'Strata AVX Tray.lnk'
    $lnkPaths += $startMenu
    # the same shortcut (and icon) on the desktop, unless shortcuts are switched off
    if (-not $NoShortcuts) { $lnkPaths += (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Strata AVX Tray.lnk') }
    foreach ($lp in $lnkPaths) {
        try {
            $l = $ws.CreateShortcut($lp)
            $l.TargetPath = $ps
            $l.Arguments = $lnkArgs
            $l.WorkingDirectory = $TrayDir
            $l.WindowStyle = 7
            if ($IconPath) { $l.IconLocation = ($IconPath + ',0') }
            $l.Description = 'Strata AVX Installer - notification-area menu'
            $l.Save()
        } catch { }
    }

    # the installer runs elevated: explorer starts the shortcut with the normal user token, like a double click
    Start-Process -FilePath 'explorer.exe' -ArgumentList ('"{0}"' -f $lnkPaths[0])
    $started = $false
    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Milliseconds 500
        if (Test-StrataTrayRunning) { $started = $true; break }
    }
    return @{ Started = $started; Autostart = $autostart }
}

# =============================================
# UPDATE MODE (-Update)
# =============================================
function Get-ConfigArg($Config, [string]$Name) {
    if (-not $Config) { return '' }
    $a = @($Config.args)
    $i = [Array]::IndexOf($a, $Name)
    if ($i -ge 0 -and ($i + 1) -lt $a.Count) { return [string]$a[$i + 1] }
    return ''
}

function Get-InstalledModels([string]$RootDir) {
    # Prepared models (trunk view and expert pack exist). Title, port, context and file roles come from the
    # newest run config of an earlier build, so models that left the list and custom models are kept too.
    $dataDir = Join-Path $RootDir 'Strata-data'
    $modelsDir = Join-Path $dataDir 'models'
    if (-not (Test-Path -LiteralPath $modelsDir)) { return @() }
    $trayModels = @()
    try { $trayModels = @((Get-Content -LiteralPath (Join-Path $dataDir 'tray\tray.json') -Raw -Encoding UTF8 | ConvertFrom-Json).models) } catch { }
    $trayIds = @($trayModels | ForEach-Object { [string]$_.id })
    $builds = @(Get-ChildItem -LiteralPath $RootDir -Directory -Filter 'Strata-*-avx-*' -ErrorAction SilentlyContinue)

    $result = @()
    foreach ($d in @(Get-ChildItem -LiteralPath $modelsDir -Directory | Where-Object { $_.Name -ne '_shared' } | Sort-Object Name)) {
        $id = $d.Name
        if (-not (Test-Path -LiteralPath (Join-Path $d.FullName ('trunk40-' + $id + '.gguf')))) { continue }
        if (-not (Test-Path -LiteralPath (Join-Path $dataDir ('packs\' + $id + '\native_experts.txt')))) { continue }
        $cfg = $null
        $cfgFile = $builds | ForEach-Object { Join-Path $_.FullName ($id + '.json') } | Where-Object { Test-Path -LiteralPath $_ } |
            Sort-Object { (Get-Item -LiteralPath $_).LastWriteTime } -Descending | Select-Object -First 1
        if ($cfgFile) { try { $cfg = Get-Content -LiteralPath $cfgFile -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }
        $old = $trayModels | Where-Object { [string]$_.id -eq $id } | Select-Object -First 1
        $title = if ($cfg -and $cfg.shape_title) { [string]$cfg.shape_title } elseif ($old -and $old.title) { [string]$old.title } else { $id }
        $ple = Get-ConfigArg $cfg '--ple-gguf'
        $mmproj = Get-ConfigArg $cfg '--vision'
        $order = [Array]::IndexOf([object[]]$trayIds, $id)
        if ($order -lt 0) { $order = 1000 }
        $result += [pscustomobject]@{
            No = $order; Title = $title; Id = $id; Quant = $(if ($old -and $old.quant) { [string]$old.quant } else { 'custom' })
            Tag = $(if ($old -and $old.tag) { [string]$old.tag } else { '' })
            Size = '0 GB'; Params = 'n/a'; Context = 'n/a'; Publisher = ''; Date = ''; Files = @()
            Local = $true
            PleName = $(if ($ple) { Split-Path $ple -Leaf } else { '' })
            MmprojName = $(if ($mmproj) { Split-Path $mmproj -Leaf } else { '' })
            MaxContext = Get-ConfigArg $cfg '--max-context'
            Port = $(if ($cfg -and $cfg.port) { [int]$cfg.port } else { 0 })
        }
    }
    return @($result | Sort-Object No, Id)
}

function Remove-OldBuildFolders([string]$RootDir, [string]$CurrentDir, [string]$NemoDir = '', [string]$GliDir = '', [string]$DsDir = '') {
    # Asks once, then deletes every other build folder, its running processes and shortcuts that point to it.
    $old = @(Get-ChildItem -LiteralPath $RootDir -Directory -ErrorAction SilentlyContinue |
        Where-Object {
            ($CurrentDir -and $_.Name -match '^Strata-\d+(\.\d+)+-avx-(cuda-\d+(\.\d+)+|hip-gfx[0-9a-f]+)$' -and $_.FullName -ne $CurrentDir) -or
            ($NemoDir -and $_.Name -match '^NemoChonk-\d+(\.\d+)+-avx-cuda-\d+(\.\d+)+$' -and $_.FullName -ne $NemoDir) -or
            ($GliDir -and $_.Name -match '^Glimmer-\d+(\.\d+)+-avx-cuda-\d+(\.\d+)+$' -and $_.FullName -ne $GliDir) -or
            ($DsDir -and $_.Name -match '^DeepSeek-\d+(\.\d+)+-avx-cuda-\d+(\.\d+)+$' -and $_.FullName -ne $DsDir)
        })
    if ($old.Count -eq 0) { return }
    Write-Host ''
    Write-Host '  Previous version(s):' -ForegroundColor Yellow
    Write-Host ''
    foreach ($d in $old) {
        $bytes = (Get-ChildItem -LiteralPath $d.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host ('  {0}  ({1})' -f $d.FullName, (Format-Size ([double]$bytes))) -ForegroundColor White
    }
    do { $answer = ([string](Read-Host '  Delete the previous version(s)? (Y/N)')).Trim().ToUpper() } while ($answer -ne 'Y' -and $answer -ne 'N')
    if ($answer -ne 'Y') { return }

    $desktop = [Environment]::GetFolderPath('Desktop')
    $ws = New-Object -ComObject WScript.Shell
    $ic = [StringComparison]::OrdinalIgnoreCase
    foreach ($d in $old) {
        $prefix = $d.FullName + '\'
        # a model still running from the old folder would lock its files
        try {
            $procs = Get-CimInstance Win32_Process -ErrorAction Stop | Where-Object {
                $_.ProcessId -ne $PID -and
                @('powershell.exe', 'cmd.exe', 'python.exe', 'strata.exe', 'strata-vision.exe', 'strata-nemochonk.exe', 'strata-glimmer.exe') -contains $_.Name -and
                (([string]$_.CommandLine).IndexOf($prefix, $ic) -ge 0 -or ([string]$_.ExecutablePath).StartsWith($prefix, $ic))
            }
            foreach ($p in @($procs)) { Start-Process -FilePath 'taskkill.exe' -ArgumentList @('/PID', [string]$p.ProcessId, '/T', '/F') -WindowStyle Hidden -Wait }
            if ($procs) { Start-Sleep -Seconds 2 }
        } catch { }
        try {
            Remove-Item -LiteralPath $d.FullName -Recurse -Force
            Write-Status pass 'Removed' $d.FullName
        } catch {
            Write-Status warn 'Removed' ('{0} could not be deleted completely: {1}' -f $d.FullName, $_.Exception.Message)
            continue
        }
        try {
            foreach ($l in @(Get-ChildItem -LiteralPath $desktop -Filter '*.lnk')) {
                if (([string]$ws.CreateShortcut($l.FullName).Arguments).IndexOf($prefix, $ic) -ge 0) { Remove-Item -LiteralPath $l.FullName -Force }
            }
        } catch { }
    }
}

# =============================================
# FINAL CREDITS (Universal Intel style)
# =============================================
function Write-ColorLine {
    param([string]$Line)
    $validColors = [Enum]::GetNames([ConsoleColor])
    $currentFg = $Host.UI.RawUI.ForegroundColor
    $currentBg = $Host.UI.RawUI.BackgroundColor
    $segments = @()
    $position = 0
    $length = $Line.Length
    while ($position -lt $length) {
        $openBracket = $Line.IndexOf('[', $position)
        if ($openBracket -eq -1) {
            $text = $Line.Substring($position)
            if ($text) { $segments += [PSCustomObject]@{ Text = $text; Foreground = $currentFg; Background = $currentBg } }
            break
        }
        if ($openBracket -gt $position) {
            $text = $Line.Substring($position, $openBracket - $position)
            if ($text) { $segments += [PSCustomObject]@{ Text = $text; Foreground = $currentFg; Background = $currentBg } }
        }
        $closeBracket = $Line.IndexOf(']', $openBracket)
        if ($closeBracket -eq -1) {
            $text = $Line.Substring($openBracket)
            if ($text) { $segments += [PSCustomObject]@{ Text = $text; Foreground = $currentFg; Background = $currentBg } }
            break
        }
        $tagContent = $Line.Substring($openBracket + 1, $closeBracket - $openBracket - 1)
        $parts = $tagContent -split ','
        $newFg = $null; $newBg = $null
        if ($parts.Count -eq 1 -and $validColors -contains $parts[0]) { $newFg = [ConsoleColor]$parts[0] }
        elseif ($parts.Count -eq 2 -and $validColors -contains $parts[0] -and $validColors -contains $parts[1]) {
            $newFg = [ConsoleColor]$parts[0]; $newBg = [ConsoleColor]$parts[1]
        }
        if ($newFg -ne $null) {
            if ($newBg -ne $null) { $currentBg = $newBg }
            $currentFg = $newFg
            $position = $closeBracket + 1
        } else {
            $text = $Line.Substring($openBracket, $closeBracket - $openBracket + 1)
            $segments += [PSCustomObject]@{ Text = $text; Foreground = $currentFg; Background = $currentBg }
            $position = $closeBracket + 1
        }
    }
    foreach ($seg in $segments) {
        Write-Host $seg.Text -NoNewline -ForegroundColor $seg.Foreground -BackgroundColor $seg.Background
    }
    Write-Host ""
}

function Get-KeyAndUrlFromLine {
    param([string]$Line)
    $validColors = [Enum]::GetNames([ConsoleColor])
    $colorPattern = '\[(?:' + (($validColors | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')(?:,(?:' + (($validColors | ForEach-Object { [regex]::Escape($_) }) -join '|') + '))?\]'
    $cleanLine = $Line -replace $colorPattern, ''
    if ($cleanLine -match 'press \[([A-Za-z0-9])\]') {
        $key = $matches[1]
        if ($cleanLine -match '(https?://)?([a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(?:/[^\s]*)?)') {
            $urlCandidate = $matches[0]
            if ($urlCandidate -notmatch '^https?://') { $urlCandidate = "https://$urlCandidate" }
            return @{ Key = $key; Url = $urlCandidate }
        }
    }
    return $null
}

function Show-FinalCredits {
    Show-Header
    Write-Host " THANK YOU FOR USING STRATA AVX INSTALLER" -ForegroundColor Cyan
    Write-Host " ==========================================" -ForegroundColor Cyan
    Write-Host ""

    $keyActions = @{}
    $cacheBuster = "?t=$(Get-Date -Format 'yyyyMMddHHmmss')"
    try {
        $content = Get-RemoteText -Url ($creditsUrl + $cacheBuster)
    } catch { $content = $null }
    if (-not $content) {
        $content = @(
            "[Magenta]",
            "[Magenta] SUPPORT THIS PROJECT",
            "[Magenta] ====================",
            "",
            " This project is maintained in my free time.",
            " Your support ensures regular updates and compatibility.",
            "",
            " [Green] - PayPal Donation:[Yellow] tinyurl.com/fet-paypal[Gray] - press [Black,Gray][P][Gray,Black] key",
            " [Green] - Buy Me a Coffee:[Yellow] tinyurl.com/fet-coffee[Gray] - press [Black,Gray][C][Gray,Black] key",
            " [Green] - GitHub Sponsors:[Yellow] tinyurl.com/fet-github[Gray] - press [Black,Gray][G][Gray,Black] key",
            "",
            " [Green] - Giving it a STAR on GitHub",
            " [Green] - Reporting issues or suggesting features"
        ) -join "`n"
    }

    foreach ($line in ($content -split "`r?`n")) {
        Write-ColorLine $line
        $keyInfo = Get-KeyAndUrlFromLine -Line $line
        if ($keyInfo) {
            $keyActions[$keyInfo.Key.ToUpper()] = $keyInfo.Url
        }
    }

    if ($Auto) { return }

    Write-Host " Press " -NoNewline -ForegroundColor Gray
    $keys = @($keyActions.Keys | Sort-Object)
    Write-Host (($keys -join ', ')) -NoNewline -ForegroundColor Yellow
    Write-Host " = links, other key = Exit." -ForegroundColor Gray

    $key = $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    $pressed = $key.Character.ToString()
    if ($keyActions.ContainsKey($pressed) -and $keyActions[$pressed]) {
        Start-Process $keyActions[$pressed]
        Clear-Host
        Write-Host "`n Thank you for using Strata AVX Installer!`n" -ForegroundColor Cyan
        exit
    } else {
        Clear-Host
        Write-Host "`n Thank you for using Strata AVX Installer!`n" -ForegroundColor Cyan
        exit
    }
}

function Show-FinalSummary {
    $duration = (Get-Date) - $script:ScriptStartTime
    if ($script:InstallationErrors.Count -gt 0) {
        Write-Host "`n Completed with $($script:InstallationErrors.Count) error(s)." -ForegroundColor Red
        Write-Host " See $logFile for details." -ForegroundColor Red
    } else {
        Write-Host "`n Operation completed successfully." -ForegroundColor Green
    }
    Write-Log "Script execution completed in $([math]::Round($duration.TotalMinutes, 2)) minutes with $($script:InstallationErrors.Count) errors"
}

# =============================================
# MAIN
# =============================================
# =============================================
# NEMOCHONK (-Model nemochonk): v2026.12.0005
# NemoChonk-Nano-95B-A7B GSQ-RCO IQ2_XXS on the ncx engine of Strata, compiled on this PC.
# The model file table and the engine arguments come from the Python modules of the cloned Strata sources.
# =============================================
$NemoStrataTag = 'v0.2.42'
$NemoBuild     = 'GSQ-RCO-IQ2_XXS'
$NemoId        = 'nemochonk-nano-95b-gsq-rco'   # the ID of the model list
$NemoTitle     = 'Mistral 5 Nano (NemoChonk) 95B (IQ2_XXS)' # v2026.12.0007
$NemoModelFile = 'NemoChonk-Nano-95B-A7B-Preview-GSQ-RCO-IQ2_XXS.gguf'

# v2026.12.0005: icons and the benchmark script are shared by the Qwen4 and the NemoChonk path
$script:IconDir = ''
$IconBase = 'https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/assets/'
$IconAliases = @{ hy = 'tencent'; hunyuan = 'tencent'; inkling = 'thinkingmachines'; muse = 'meta' }

function Get-IconFile([string]$Name) {
    if (-not $script:IconDir) { return $null }
    New-Item -ItemType Directory -Force -Path $script:IconDir | Out-Null
    $target = Join-Path $script:IconDir ($Name + '.ico')
    if (Test-Path -LiteralPath $target) { return $target }
    try {
        Invoke-WebRequest -Uri ($IconBase + $Name + '.ico') -OutFile $target -UseBasicParsing -TimeoutSec 20 -ErrorAction Stop
        if ((Get-Item -LiteralPath $target).Length -lt 100) { Remove-Item -LiteralPath $target -Force; return $null }
        return $target
    } catch { Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue; return $null }
}

# icon: assets/<vendor>.ico from the repository, else hugging-face.ico (strata.ico is reserved for the tray)
function Resolve-ModelIcon($Def) {
    $icon = $null
    $all = ('{0} {1}' -f $Def.id, $Def.title)
    if ($all -match '(?i)nemochonk') { $icon = Get-IconFile 'mistral' }
    elseif ($all -match '(?i)qwen') { $icon = Get-IconFile 'qwen' }
    else {
        foreach ($src in @($Def.id, $Def.title)) {
            $key = ([regex]::Match(([string]$src).ToLower(), '^[a-z]+')).Value
            if (-not $key) { continue }
            if ($IconAliases.ContainsKey($key)) { $key = $IconAliases[$key] }
            $icon = Get-IconFile $key
            if ($icon) { break }
        }
    }
    if (-not $icon) { $icon = Get-IconFile 'hugging-face' }
    return $icon
}

function Install-BenchmarkScript([string]$FilesDir) {
    New-Item -ItemType Directory -Force -Path $FilesDir | Out-Null
    $path = Join-Path $FilesDir 'strata_benchmark.py'
    $content = Get-RemoteText -Url $benchmarkUrl
    if ($content) {
        [IO.File]::WriteAllText($path, ($content -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))
        Write-Status pass 'Benchmark' ('{0} (from the repository, editable there)' -f $path)
    } else {
        [IO.File]::WriteAllText($path, ($BenchmarkSource -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))
        Write-Status warn 'Benchmark' ('Repository copy unavailable ({0}): using the built-in copy' -f $script:LastDownloadError)
    }
    $version = ''
    try {
        $text = if ($content) { $content } else { $BenchmarkSource }
        $m = [regex]::Match([string]$text, '(?m)^BENCH_VERSION\s*=\s*"([^"]+)"')
        if ($m.Success) { $version = $m.Groups[1].Value }
    } catch { }
    Install-IqTestScript $FilesDir # v2026.12.0008
    return @{ Path = $path; Version = $version }
}

# v2026.12.0008: the LLM IQ test (src/strata-iq-test.ps1); without the repository the local copy is kept
function Install-IqTestScript([string]$FilesDir) {
    $path = Join-Path $FilesDir 'strata-iq-test.ps1'
    $content = Get-RemoteText -Url $iqTestUrl
    if ($content -and $content.Contains('$script:IqVersion')) {
        [IO.File]::WriteAllText($path, ($content.TrimStart([char]0xFEFF) -replace "`r?`n", "`r`n"), (New-Object System.Text.UTF8Encoding($false)))
        Write-Status pass 'IQ test' ('{0} (from the repository)' -f $path)
    } elseif (Test-Path -LiteralPath $path) {
        Write-Status warn 'IQ test' ('Repository copy unavailable: keeping {0}' -f $path)
    } else {
        Write-Status warn 'IQ test' ('Repository copy unavailable ({0}): the tray downloads it on first use' -f $script:LastDownloadError)
    }
}

# newest NemoChonk run config of any build folder; $null when there is none
function Get-NemoConfig([string]$RootDir) {
    $f = @(Get-ChildItem -Path (Join-Path $RootDir 'NemoChonk-*\nemochonk.json') -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending) | Select-Object -First 1
    if (-not $f) { return $null }
    try { return (Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { return $null }
}

# features switched off in the tray stay off in a new run config (the tray parks them in *_off keys)
function Copy-NemoSwitches($From, $To) {
    if (-not $From.PSObject.Properties['nemochonk_vision'] -and $From.PSObject.Properties['nemochonk_vision_off'] -and $To.PSObject.Properties['nemochonk_vision']) {
        $To | Add-Member -NotePropertyName nemochonk_vision_off -NotePropertyValue $To.nemochonk_vision -Force
        $To.PSObject.Properties.Remove('nemochonk_vision')
    }
    foreach ($n in 'web', 'files') {
        $key = 'mcp_off_' + $n
        if ($From.PSObject.Properties[$key] -and $To.PSObject.Properties['mcp_servers'] -and $To.mcp_servers.PSObject.Properties[$n]) {
            $To | Add-Member -NotePropertyName $key -NotePropertyValue $To.mcp_servers.$n -Force
            $To.mcp_servers.PSObject.Properties.Remove($n)
        }
    }
}

# tray entry of the NemoChonk install ($script:NemoResult is set by Install-NemoChonk)
function New-NemoTrayEntry([string]$MenuTag, [string]$BenchPath) {
    $r = $script:NemoResult
    return [pscustomobject]@{
        tag = $MenuTag
        id = $NemoId; title = $NemoTitle; modelName = $r.ModelName; quant = 'IQ2_XXS'; config = $r.Config; launcher = $r.Launcher; buildDir = $r.BuildDir
        python = $r.Python; port = $r.Port; filesDir = $r.FilesDir; web = $r.Web; images = $r.Images
        icon = (Resolve-ModelIcon ([pscustomobject]@{ id = $NemoId; title = $NemoTitle })); benchmark = $BenchPath
        site = 'https://huggingface.co/ISTA-DASLab/NemoChonk-Nano-95B-A7B-Preview-GSQ-RCO-GGUF'
    }
}

$NemoHelperSource = @'
import json
import sys
from pathlib import Path

spec = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))
sys.path.insert(0, spec["terminal"])
from strata_control import nemochonk_family as fam

if sys.argv[2] == "files":
    sources = json.loads((Path(spec["terminal"]) / "data" / "nemochonk-sources.json").read_text(encoding="utf-8"))
    rows = []
    for name in [fam.build_file(spec["build"]), *fam.TOKENIZER_FILES]:
        is_model = name.endswith(".gguf")
        source = sources["gsqrco_sources" if is_model else "sources"][0]
        size, sha = fam.GSQRCO_FILES[name] if is_model else fam.TOKENIZER_FILES[name]
        rows.append({"Name": name, "Path": name if is_model else fam.TOKENIZER_DIR + "/" + name,
                     "Url": fam.urls_for(name, source)[0], "Size": size, "Sha": sha})
    # picture reader: ncx loads the Vision pack of Strata (a GGUF mmproj is refused, its arch is not nemochonk)
    size, sha = fam.FILES[fam.VISION_FILE]
    rows.append({"Name": fam.VISION_FILE, "Path": fam.VISION_FILE,
                 "Url": fam.urls_for(fam.VISION_FILE, sources["sources"][0])[0], "Size": size, "Sha": sha})
    print(json.dumps(rows))
else:
    model = Path(spec["model"])
    built = fam.build_run_config(model, spec["exe"], [spec["card"]], spec["ram_gib"], ctx=spec["ctx"], mtp=False)
    cfg = {
        "exe": spec["exe"],
        "args": built["args"],
        "cwd": spec["terminal"],
        "tokenizer": str(fam.serve_tokenizer_dir(model.parent / fam.TOKENIZER_DIR)),
        "model_name": fam.model_key(spec["build"]),
        "arch": fam.ARCH,
        "family": fam.FAMILY,
        "shape_title": fam.TITLE,
        "log": spec["log"],
        "lib_dirs": spec["lib_dirs"],
        "port": spec["port"],
        "drafting": "off",
        "gpu": spec["card"]["index"],
        "gpus_asked": True,
        "sampling": {k: fam.SAMPLING_DEFAULTS[k] for k in ("temperature", "top_p", "min_p")},
        "nemochonk_vision": spec["vision"],                 # serve turns these two into --vision / --vision-mode
        "nemochonk_vision_device": spec["vision_device"],
    }
    if spec["mcp_servers"]:
        cfg["mcp_servers"] = spec["mcp_servers"]
        cfg["mcp"] = {"start_timeout_s": 180}
    Path(spec["config"]).write_text(json.dumps(cfg, indent=2), encoding="utf-8")
    print(built["mode"] + ": " + " ".join(built["args"][2:]))
'@

# v2026.12.0006: Strata has no AVX1 kernels for the GGUF IQ codes (IQ1..IQ4, Q4_K, Q8_0); without them every
# CPU expert of NemoChonk runs through the scalar loop. This adds them to the cloned sources.
$NemoAvx1IqSource = @'
// ncx_cpu_expert_iq_avx1.cpp - AVX1 (no AVX2 / FMA / F16C) integer Q8_K CPU expert kernels for GGUF IQ1..Q8_0.
// Derived from ncx_cpu_expert_iq_avx2.cpp: same arithmetic, 256-bit integer ops done as two 128-bit halves.
// Runtime-dispatched only after cpu_has("avx1"). Upstream: Copyright (c) 2026 Niko1221 and the Strata contributors, MIT.
#include "ncx_cpu_expert_impl.hpp"
#include "ncx_cpu_expert_iq.hpp"

#include <immintrin.h>

#include <algorithm>
#include <cmath>

namespace ncx::cpux {
namespace {

struct vi { __m128i lo, hi; };
inline vi v_zero() { return {_mm_setzero_si128(), _mm_setzero_si128()}; }
inline vi v_set1_8(char v) { const __m128i x = _mm_set1_epi8(v); return {x, x}; }
inline vi v_set1_16(short v) { const __m128i x = _mm_set1_epi16(v); return {x, x}; }
inline vi v_set_64(long long a3, long long a2, long long a1, long long a0) { return {_mm_set_epi64x(a1, a0), _mm_set_epi64x(a3, a2)}; }
inline vi v_set_32(int a7, int a6, int a5, int a4, int a3, int a2, int a1, int a0) { return {_mm_set_epi32(a3, a2, a1, a0), _mm_set_epi32(a7, a6, a5, a4)}; }
inline vi v_load(const void* p) { const __m128i* q = static_cast<const __m128i*>(p); return {_mm_load_si128(q), _mm_load_si128(q + 1)}; }
inline vi v_loadu(const void* p) { const __m128i* q = static_cast<const __m128i*>(p); return {_mm_loadu_si128(q), _mm_loadu_si128(q + 1)}; }
inline vi v_and(vi a, vi b) { return {_mm_and_si128(a.lo, b.lo), _mm_and_si128(a.hi, b.hi)}; }
inline vi v_add8(vi a, vi b) { return {_mm_add_epi8(a.lo, b.lo), _mm_add_epi8(a.hi, b.hi)}; }
inline vi v_add32(vi a, vi b) { return {_mm_add_epi32(a.lo, b.lo), _mm_add_epi32(a.hi, b.hi)}; }
inline vi v_srli16_4(vi a) { return {_mm_srli_epi16(a.lo, 4), _mm_srli_epi16(a.hi, 4)}; }
inline vi v_sign8(vi a, vi b) { return {_mm_sign_epi8(a.lo, b.lo), _mm_sign_epi8(a.hi, b.hi)}; }
inline vi v_abs8(vi a) { return {_mm_abs_epi8(a.lo), _mm_abs_epi8(a.hi)}; }
inline vi v_maddubs(vi a, vi b) { return {_mm_maddubs_epi16(a.lo, b.lo), _mm_maddubs_epi16(a.hi, b.hi)}; }
inline vi v_madd16(vi a, vi b) { return {_mm_madd_epi16(a.lo, b.lo), _mm_madd_epi16(a.hi, b.hi)}; }
inline vi v_shuffle8(vi a, vi b) { return {_mm_shuffle_epi8(a.lo, b.lo), _mm_shuffle_epi8(a.hi, b.hi)}; }
inline vi v_cmpeq8(vi a, vi b) { return {_mm_cmpeq_epi8(a.lo, b.lo), _mm_cmpeq_epi8(a.hi, b.hi)}; }
inline vi v_cmpgt8(vi a, vi b) { return {_mm_cmpgt_epi8(a.lo, b.lo), _mm_cmpgt_epi8(a.hi, b.hi)}; }
inline vi v_or(vi a, vi b) { return {_mm_or_si128(a.lo, b.lo), _mm_or_si128(a.hi, b.hi)}; }
inline __m256 v_cvt_ps(vi a) { return _mm256_cvtepi32_ps(_mm256_insertf128_si256(_mm256_castsi128_si256(a.lo), a.hi, 1)); }
inline __m256 v_fmadd(__m256 a, __m256 b, __m256 c) { return _mm256_add_ps(_mm256_mul_ps(a, b), c); }

inline float hsum8_ps(__m256 v) {
    __m128 s = _mm_add_ps(_mm256_castps256_ps128(v), _mm256_extractf128_ps(v, 1));
    s = _mm_add_ps(s, _mm_movehl_ps(s, s));
    s = _mm_add_ss(s, _mm_movehdup_ps(s));
    return _mm_cvtss_f32(s);
}

// Quantize x[0..K) into nsb = K/256 Q8KBlk blocks, recording nz32/nz64 sparsity masks and 8-elem sums.
inline void quantize_q8k_avx1(const float* x, int nsb, Q8KBlk* out) {
    const __m256 sign_mask = _mm256_set1_ps(-0.0f);
    const __m256 v_max = _mm256_set1_ps(127.0f);
    const __m256 v_min = _mm256_set1_ps(-127.0f);
    const __m128i ones16 = _mm_set1_epi16(1);

    for (int s = 0; s < nsb; ++s) {
        const float* xs = x + s * 256;
        __m256 am0 = _mm256_setzero_ps(), am1 = _mm256_setzero_ps();
        for (int i = 0; i < 256; i += 16) {
            am0 = _mm256_max_ps(am0, _mm256_andnot_ps(sign_mask, _mm256_loadu_ps(xs + i)));
            am1 = _mm256_max_ps(am1, _mm256_andnot_ps(sign_mask, _mm256_loadu_ps(xs + i + 8)));
        }
        __m256 am = _mm256_max_ps(am0, am1);
        __m128 a128 = _mm_max_ps(_mm256_castps256_ps128(am), _mm256_extractf128_ps(am, 1));
        a128 = _mm_max_ps(a128, _mm_movehl_ps(a128, a128));
        a128 = _mm_max_ss(a128, _mm_movehdup_ps(a128));
        const float amax = _mm_cvtss_f32(a128);

        Q8KBlk& b = out[s];
        if (amax == 0.0f) {
            b.d = 0.0f;
            b.nz64 = 0;
            b.nz32 = 0;
            std::memset(b.bsums8, 0, sizeof(b.bsums8));
            std::memset(b.qs, 0, sizeof(b.qs));
            continue;
        }
        b.d = amax * (1.0f / 127.0f);
        const __m256 inv = _mm256_set1_ps(127.0f / amax);
        uint8_t nz32 = 0, nz64 = 0;

        for (int ib = 0; ib < 8; ++ib) {
            const float* xb = xs + ib * 32;
            __m128i w16[4];  // 8 x int16 per 8-element slice, natural order
            for (int k = 0; k < 4; ++k) {
                const __m256i q = _mm256_cvtps_epi32(_mm256_max_ps(v_min, _mm256_min_ps(v_max, _mm256_mul_ps(_mm256_loadu_ps(xb + 8 * k), inv))));
                w16[k] = _mm_packs_epi32(_mm256_castsi256_si128(q), _mm256_extractf128_si256(q, 1));
            }
            const __m128i b0 = _mm_packs_epi16(w16[0], w16[1]);
            const __m128i b1 = _mm_packs_epi16(w16[2], w16[3]);
            _mm_store_si128(reinterpret_cast<__m128i*>(b.qs + ib * 32), b0);
            _mm_store_si128(reinterpret_cast<__m128i*>(b.qs + ib * 32 + 16), b1);

            const __m128i any = _mm_or_si128(b0, b1);
            if (!_mm_testz_si128(any, any)) {
                nz32 |= static_cast<uint8_t>(1u << ib);
                nz64 |= static_cast<uint8_t>(1u << (ib >> 1));
            }
            const __m128i s01 = _mm_hadd_epi32(_mm_madd_epi16(w16[0], ones16), _mm_madd_epi16(w16[1], ones16));
            const __m128i s23 = _mm_hadd_epi32(_mm_madd_epi16(w16[2], ones16), _mm_madd_epi16(w16[3], ones16));
            const __m128i s4 = _mm_hadd_epi32(s01, s23);
            const __m128i s4_16 = _mm_packs_epi32(s4, _mm_setzero_si128());
            std::memcpy(b.bsums8 + ib * 4, &s4_16, 8);
        }
        b.nz32 = nz32;
        b.nz64 = nz64;
    }
}

// 32 sign bits from 4 bytes at p -> 32 bytes of -1 (bit set) / +1
inline vi sgn_vec_at(const uint8_t* p) {
    const __m128i w = _mm_set1_epi32(static_cast<int>(iq_u32(p)));
    const vi bits = v_shuffle8({w, w}, {_mm_setr_epi8(0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1),
                                       _mm_setr_epi8(2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3)});
    const __m128i s8 = _mm_setr_epi8(1, 2, 4, 8, 16, 32, 64, static_cast<char>(0x80), 1, 2, 4, 8, 16, 32, 64, static_cast<char>(0x80));
    const vi sel = {s8, s8};
    const vi nz = v_cmpeq8(v_and(bits, sel), sel);
    return v_or(nz, v_set1_8(1));
}

inline void grid_indices_avx1(const uint8_t* q, uint64_t hi, uint16_t* sp) {
    _mm_storeu_si128(reinterpret_cast<__m128i*>(sp),
                     _mm_unpacklo_epi8(_mm_cvtsi64_si128(static_cast<long long>(iq_u64(q))),
                                       _mm_cvtsi64_si128(static_cast<long long>(hi))));
}

// Per-format 32-weight decoder (ib = 0..7 in a 256-weight superblock) -> unsigned mag g, sign vector {-1,+1} sgn, int16 scale sc
template <int CODE> struct IqDec32Avx1;

template <> struct IqDec32Avx1<DC_IQ2_XXS> {
    static constexpr int SBB = 66;
    static constexpr float K = 0.125f;
    static inline void decode(const uint8_t* sb, int ib, vi& g, vi& sgn, vi& sc) {
        const uint8_t* q = sb + 2 + ib * 8;
        const uint32_t w0 = iq_u32(q), w1 = iq_u32(q + 4);
        g = v_set_64(static_cast<long long>(iqtab::iq2xxs_grid[w0 >> 24]),
                              static_cast<long long>(iqtab::iq2xxs_grid[(w0 >> 16) & 255]),
                              static_cast<long long>(iqtab::iq2xxs_grid[(w0 >> 8) & 255]),
                              static_cast<long long>(iqtab::iq2xxs_grid[w0 & 255]));
        sgn = v_set_64(static_cast<long long>(kEvenSignsIq.vec[(w1 >> 21) & 127]),
                                static_cast<long long>(kEvenSignsIq.vec[(w1 >> 14) & 127]),
                                static_cast<long long>(kEvenSignsIq.vec[(w1 >> 7) & 127]),
                                static_cast<long long>(kEvenSignsIq.vec[w1 & 127]));
        sc = v_loadu((kScaleVecsIq.s32[w1 >> 28]));
    }
};

template <> struct IqDec32Avx1<DC_IQ2_XS> {
    static constexpr int SBB = 74;
    static constexpr float K = 0.125f;
    static inline void decode(const uint8_t* sb, int ib, vi& g, vi& sgn, vi& sc) {
        uint16_t v[4];
        std::memcpy(v, sb + 2 + ib * 8, 8);
        g = v_set_64(static_cast<long long>(iqtab::iq2xs_grid[v[3] & 511]),
                              static_cast<long long>(iqtab::iq2xs_grid[v[2] & 511]),
                              static_cast<long long>(iqtab::iq2xs_grid[v[1] & 511]),
                              static_cast<long long>(iqtab::iq2xs_grid[v[0] & 511]));
        sgn = v_set_64(static_cast<long long>(kEvenSignsIq.vec[v[3] >> 9]),
                                static_cast<long long>(kEvenSignsIq.vec[v[2] >> 9]),
                                static_cast<long long>(kEvenSignsIq.vec[v[1] >> 9]),
                                static_cast<long long>(kEvenSignsIq.vec[v[0] >> 9]));
        sc = v_loadu((kScaleVecsIq.s16[sb[66 + ib]]));
    }
};

template <> struct IqDec32Avx1<DC_IQ2_S> {
    static constexpr int SBB = 82;
    static constexpr float K = 0.125f;
    static inline void decode(const uint8_t* sb, int ib, vi& g, vi& sgn, vi& sc) {
        alignas(16) uint16_t sp[8];
        grid_indices_avx1(sb + 2 + ib * 4, kHiSpreadIq.iq2s[sb[66 + ib]], sp);
        g = v_set_64(static_cast<long long>(iqtab::iq2s_grid[sp[3]]),
                              static_cast<long long>(iqtab::iq2s_grid[sp[2]]),
                              static_cast<long long>(iqtab::iq2s_grid[sp[1]]),
                              static_cast<long long>(iqtab::iq2s_grid[sp[0]]));
        sgn = sgn_vec_at(sb + 34 + ib * 4);
        sc = v_loadu((kScaleVecsIq.s16[sb[74 + ib]]));
    }
};

template <> struct IqDec32Avx1<DC_IQ3_XXS> {
    static constexpr int SBB = 98;
    static constexpr float K = 0.25f;
    static inline void decode(const uint8_t* sb, int ib, vi& g, vi& sgn, vi& sc) {
        const uint8_t* q = sb + 2 + ib * 8;
        g = v_set_32(static_cast<int>(iqtab::iq3xxs_grid[q[7]]), static_cast<int>(iqtab::iq3xxs_grid[q[6]]),
                             static_cast<int>(iqtab::iq3xxs_grid[q[5]]), static_cast<int>(iqtab::iq3xxs_grid[q[4]]),
                             static_cast<int>(iqtab::iq3xxs_grid[q[3]]), static_cast<int>(iqtab::iq3xxs_grid[q[2]]),
                             static_cast<int>(iqtab::iq3xxs_grid[q[1]]), static_cast<int>(iqtab::iq3xxs_grid[q[0]]));
        const uint32_t aux = iq_u32(sb + 66 + ib * 4);
        sgn = v_set_64(static_cast<long long>(kEvenSignsIq.vec[(aux >> 21) & 127]),
                                static_cast<long long>(kEvenSignsIq.vec[(aux >> 14) & 127]),
                                static_cast<long long>(kEvenSignsIq.vec[(aux >> 7) & 127]),
                                static_cast<long long>(kEvenSignsIq.vec[aux & 127]));
        sc = v_loadu((kScaleVecsIq.s32[aux >> 28]));
    }
};

template <> struct IqDec32Avx1<DC_IQ3_S> {
    static constexpr int SBB = 110;
    static constexpr float K = 1.0f;
    static inline void decode(const uint8_t* sb, int ib, vi& g, vi& sgn, vi& sc) {
        alignas(16) uint16_t sp[8];
        grid_indices_avx1(sb + 2 + ib * 8, kHiSpreadIq.iq3s[sb[66 + ib]], sp);
        g = v_set_32(static_cast<int>(iqtab::iq3s_grid[sp[7]]), static_cast<int>(iqtab::iq3s_grid[sp[6]]),
                             static_cast<int>(iqtab::iq3s_grid[sp[5]]), static_cast<int>(iqtab::iq3s_grid[sp[4]]),
                             static_cast<int>(iqtab::iq3s_grid[sp[3]]), static_cast<int>(iqtab::iq3s_grid[sp[2]]),
                             static_cast<int>(iqtab::iq3s_grid[sp[1]]), static_cast<int>(iqtab::iq3s_grid[sp[0]]));
        sgn = sgn_vec_at(sb + 74 + ib * 4);
        const uint8_t s = sb[106 + (ib >> 1)];
        const int si = (ib & 1) ? (s >> 4) : (s & 15);
        sc = v_loadu((kScaleVecsIq.s32[si]));
    }
};

template <> struct IqDec32Avx1<DC_IQ4_XS> {
    static constexpr int SBB = 136;
    static constexpr float K = 1.0f;
    static inline void decode(const uint8_t* sb, int ib, vi& g, vi& sgn, vi& sc) {
        const __m128i raw = _mm_loadu_si128(reinterpret_cast<const __m128i*>(sb + 8 + ib * 16));
        const __m128i m0f = _mm_set1_epi8(0x0F);
        const __m128i lo = _mm_and_si128(raw, m0f);
        const __m128i hi = _mm_and_si128(_mm_srli_epi16(raw, 4), m0f);
        const vi nib = {lo, hi};
        const __m128i l16 = _mm_loadu_si128(reinterpret_cast<const __m128i*>(iqtab::kvalues_iq4nl));
        const vi lut = {l16, l16};
        const vi q4 = v_shuffle8(lut, nib);
        g = v_abs8(q4);
        // sgn: -1 where q4 < 0, +1 otherwise
        const vi neg = v_cmpgt8(v_zero(), q4);
        sgn = v_or(neg, v_set1_8(1));
        const uint8_t scl = sb[4 + (ib >> 1)];
        const uint16_t sch = iq_u16(sb + 2);
        const int ls = static_cast<int>(((scl >> (4 * (ib & 1))) & 0x0Fu) | (((sch >> (2 * ib)) & 3u) << 4)) - 32;
        sc = v_set1_16(static_cast<short>(ls));
    }
};

// Generic M-token row dot for IQ2_XXS / IQ2_XS / IQ2_S / IQ3_XXS / IQ3_S / IQ4_XS
template <int CODE, int M>
void rows_iq_std_m_avx1(const uint8_t* base, int nsb, int r0, int nrows, const Q8KBlk* const* qx, float* const* outs) {
    using Dec = IqDec32Avx1<CODE>;
    const size_t rowb = static_cast<size_t>(nsb) * Dec::SBB;
    for (int i = 0; i < nrows; ++i) {
        const uint8_t* rowp = base + static_cast<size_t>(r0 + i) * rowb;
        __m256 accf[M];
        for (int m = 0; m < M; ++m) accf[m] = _mm256_setzero_ps();
        for (int s = 0; s < nsb; ++s) {
            uint8_t any_nz = 0;
            for (int m = 0; m < M; ++m) any_nz |= qx[m][s].nz32;
            if (!any_nz) continue;
            const uint8_t* sb = rowp + static_cast<size_t>(s) * Dec::SBB;
            _mm_prefetch(reinterpret_cast<const char*>(sb + 2048), _MM_HINT_T0);
            vi acci[M];
            for (int m = 0; m < M; ++m) acci[m] = v_zero();
            for (int ib = 0; ib < 8; ++ib) {
                const uint8_t bit = static_cast<uint8_t>(1u << ib);
                if (!(any_nz & bit)) continue;
                vi g, sgn, sc;
                Dec::decode(sb, ib, g, sgn, sc);
                for (int m = 0; m < M; ++m) {
                    if (!(qx[m][s].nz32 & bit)) continue;
                    const vi xv = v_load((qx[m][s].qs + ib * 32));
                    const vi xs = v_sign8(xv, sgn);
                    const vi p16 = v_maddubs(g, xs);
                    acci[m] = v_add32(acci[m], v_madd16(p16, sc));
                }
            }
            const float dx = half_to_float(iq_u16(sb)) * Dec::K;
            for (int m = 0; m < M; ++m) {
                if (!qx[m][s].nz32) continue;
                accf[m] = v_fmadd(_mm256_set1_ps(dx * qx[m][s].d), v_cvt_ps(acci[m]), accf[m]);
            }
        }
        for (int m = 0; m < M; ++m) outs[m][i] = hsum8_ps(accf[m]);
    }
}

// IQ1_S AVX1: w_u8 = iq1s_grid[idx] + 1 in {0,1,2}; exact integer: 8*dot(w_u8, x) - (neg?9:7)*sum32
template <int M>
void rows_iq1s_m_avx1(const uint8_t* base, int nsb, int r0, int nrows, const Q8KBlk* const* qx, float* const* outs) {
    const size_t rowb = static_cast<size_t>(nsb) * 50u;
    const vi one8 = v_set1_8(1);
    for (int i = 0; i < nrows; ++i) {
        const uint8_t* rowp = base + static_cast<size_t>(r0 + i) * rowb;
        __m256 accf[M];
        for (int m = 0; m < M; ++m) accf[m] = _mm256_setzero_ps();
        for (int s = 0; s < nsb; ++s) {
            uint8_t any_nz = 0;
            for (int m = 0; m < M; ++m) any_nz |= qx[m][s].nz32;
            if (!any_nz) continue;
            const uint8_t* sb = rowp + static_cast<size_t>(s) * 50u;
            _mm_prefetch(reinterpret_cast<const char*>(sb + 2048), _MM_HINT_T0);
            const float dx = half_to_float(iq_u16(sb)) * 0.125f;
            const uint8_t* qs = sb + 2;
            const uint8_t* qh = sb + 34;
            vi acci[M];
            int32_t bias[M];
            for (int m = 0; m < M; ++m) { acci[m] = v_zero(); bias[m] = 0; }
            for (int ib = 0; ib < 8; ++ib) {
                const uint8_t bit = static_cast<uint8_t>(1u << ib);
                if (!(any_nz & bit)) continue;
                const uint16_t hw = iq_u16(qh + ib * 2);
                const int scv = 2 * static_cast<int>((hw >> 12) & 7u) + 1;
                const uint32_t i0 = static_cast<uint32_t>(qs[ib * 4 + 0]) | ((static_cast<uint32_t>(hw) & 7u) << 8);
                const uint32_t i1 = static_cast<uint32_t>(qs[ib * 4 + 1]) | (((static_cast<uint32_t>(hw) >> 3) & 7u) << 8);
                const uint32_t i2 = static_cast<uint32_t>(qs[ib * 4 + 2]) | (((static_cast<uint32_t>(hw) >> 6) & 7u) << 8);
                const uint32_t i3 = static_cast<uint32_t>(qs[ib * 4 + 3]) | (((static_cast<uint32_t>(hw) >> 9) & 7u) << 8);
                const vi gv = v_add8(
                    v_set_64(static_cast<long long>(iqtab::iq1s_grid[i3]),
                                      static_cast<long long>(iqtab::iq1s_grid[i2]),
                                      static_cast<long long>(iqtab::iq1s_grid[i1]),
                                      static_cast<long long>(iqtab::iq1s_grid[i0])),
                    one8);
                const vi sc = v_set1_16(static_cast<short>(scv * 8));
                const int cb = scv * ((hw & 0x8000u) ? 9 : 7);
                for (int m = 0; m < M; ++m) {
                    if (!(qx[m][s].nz32 & bit)) continue;
                    const vi xv = v_load((qx[m][s].qs + ib * 32));
                    const vi p16 = v_maddubs(gv, xv);
                    acci[m] = v_add32(acci[m], v_madd16(p16, sc));
                    const int16_t* bs = qx[m][s].bsums8 + ib * 4;
                    bias[m] += cb * (bs[0] + bs[1] + bs[2] + bs[3]);
                }
            }
            for (int m = 0; m < M; ++m) {
                if (!qx[m][s].nz32) continue;
                const float scf = dx * qx[m][s].d;
                accf[m] = v_fmadd(_mm256_set1_ps(scf), v_cvt_ps(acci[m]), accf[m]);
                accf[m] = _mm256_sub_ps(accf[m], _mm256_setr_ps(scf * static_cast<float>(bias[m]), 0, 0, 0, 0, 0, 0, 0));
            }
        }
        for (int m = 0; m < M; ++m) outs[m][i] = hsum8_ps(accf[m]);
    }
}

// IQ1_M AVX1: w_u8 = iq1s_grid[idx] + 1 in {0,1,2}; exact integer: 8*dot(w_u8, x) - (neg?9:7)*sum8
template <int M>
void rows_iq1m_m_avx1(const uint8_t* base, int nsb, int r0, int nrows, const Q8KBlk* const* qx, float* const* outs) {
    const size_t rowb = static_cast<size_t>(nsb) * 56u;
    const vi one8 = v_set1_8(1);
    for (int i = 0; i < nrows; ++i) {
        const uint8_t* rowp = base + static_cast<size_t>(r0 + i) * rowb;
        __m256 accf[M];
        for (int m = 0; m < M; ++m) accf[m] = _mm256_setzero_ps();
        for (int s = 0; s < nsb; ++s) {
            uint8_t any_nz = 0;
            for (int m = 0; m < M; ++m) any_nz |= qx[m][s].nz32;
            if (!any_nz) continue;
            const uint8_t* sb = rowp + static_cast<size_t>(s) * 56u;
            _mm_prefetch(reinterpret_cast<const char*>(sb + 2048), _MM_HINT_T0);
            const uint8_t* qs = sb;
            const uint8_t* qh = sb + 32;
            const uint16_t scw[4] = {iq_u16(sb + 48), iq_u16(sb + 50), iq_u16(sb + 52), iq_u16(sb + 54)};
            const uint16_t db = static_cast<uint16_t>((scw[0] >> 12) | ((scw[1] >> 8) & 0x00F0u) |
                                                      ((scw[2] >> 4) & 0x0F00u) | (scw[3] & 0xF000u));
            const float dx = half_to_float(db) * 0.125f;
            vi acci[M];
            int32_t bias[M];
            for (int m = 0; m < M; ++m) { acci[m] = v_zero(); bias[m] = 0; }
            for (int ib = 0; ib < 8; ++ib) {
                const uint8_t bit = static_cast<uint8_t>(1u << ib);
                if (!(any_nz & bit)) continue;
                const uint16_t sw = scw[ib >> 1];
                const int sh = 6 * (ib & 1);
                const int s0 = 2 * static_cast<int>((sw >> sh) & 7u) + 1;
                const int s1 = 2 * static_cast<int>((sw >> (sh + 3)) & 7u) + 1;
                const uint8_t h0 = qh[ib * 2 + 0], h1 = qh[ib * 2 + 1];
                const uint32_t i0 = static_cast<uint32_t>(qs[ib * 4 + 0]) | ((static_cast<uint32_t>(h0) << 8) & 0x700u);
                const uint32_t i1 = static_cast<uint32_t>(qs[ib * 4 + 1]) | ((static_cast<uint32_t>(h0) << 4) & 0x700u);
                const uint32_t i2 = static_cast<uint32_t>(qs[ib * 4 + 2]) | ((static_cast<uint32_t>(h1) << 8) & 0x700u);
                const uint32_t i3 = static_cast<uint32_t>(qs[ib * 4 + 3]) | ((static_cast<uint32_t>(h1) << 4) & 0x700u);
                const vi gv = v_add8(
                    v_set_64(static_cast<long long>(iqtab::iq1s_grid[i3]),
                                      static_cast<long long>(iqtab::iq1s_grid[i2]),
                                      static_cast<long long>(iqtab::iq1s_grid[i1]),
                                      static_cast<long long>(iqtab::iq1s_grid[i0])),
                    one8);
                const vi sc = {_mm_set1_epi16(static_cast<short>(s0 * 8)), _mm_set1_epi16(static_cast<short>(s1 * 8))};
                const int c0 = s0 * ((h0 & 0x08u) ? 9 : 7);
                const int c1 = s0 * ((h0 & 0x80u) ? 9 : 7);
                const int c2 = s1 * ((h1 & 0x08u) ? 9 : 7);
                const int c3 = s1 * ((h1 & 0x80u) ? 9 : 7);
                for (int m = 0; m < M; ++m) {
                    if (!(qx[m][s].nz32 & bit)) continue;
                    const vi xv = v_load((qx[m][s].qs + ib * 32));
                    const vi p16 = v_maddubs(gv, xv);
                    acci[m] = v_add32(acci[m], v_madd16(p16, sc));
                    const int16_t* bs = qx[m][s].bsums8 + ib * 4;
                    bias[m] += c0 * bs[0] + c1 * bs[1] + c2 * bs[2] + c3 * bs[3];
                }
            }
            for (int m = 0; m < M; ++m) {
                if (!qx[m][s].nz32) continue;
                const float scf = dx * qx[m][s].d;
                accf[m] = v_fmadd(_mm256_set1_ps(scf), v_cvt_ps(acci[m]), accf[m]);
                accf[m] = _mm256_sub_ps(accf[m], _mm256_setr_ps(scf * static_cast<float>(bias[m]), 0, 0, 0, 0, 0, 0, 0));
            }
        }
        for (int m = 0; m < M; ++m) outs[m][i] = hsum8_ps(accf[m]);
    }
}

// Q4_K AVX1
template <int M>
void rows_q4k_m_avx1(const uint8_t* base, int nsb, int r0, int nrows, const Q8KBlk* const* qx, float* const* outs) {
    const size_t rowb = static_cast<size_t>(nsb) * 144u;
    const vi m0f = v_set1_8(0x0F);
    for (int i = 0; i < nrows; ++i) {
        const uint8_t* rowp = base + static_cast<size_t>(r0 + i) * rowb;
        __m256 accf[M];
        for (int m = 0; m < M; ++m) accf[m] = _mm256_setzero_ps();
        for (int s = 0; s < nsb; ++s) {
            uint8_t any_nz = 0;
            for (int m = 0; m < M; ++m) any_nz |= qx[m][s].nz32;
            if (!any_nz) continue;
            const uint8_t* sb = rowp + static_cast<size_t>(s) * 144u;
            const float d = half_to_float(iq_u16(sb));
            const float dmin = half_to_float(iq_u16(sb + 2));
            const uint8_t* sc12 = sb + 4;
            vi acci[M];
            int32_t msum[M];
            for (int m = 0; m < M; ++m) { acci[m] = v_zero(); msum[m] = 0; }
            for (int ib = 0; ib < 8; ++ib) {
                const uint8_t bit = static_cast<uint8_t>(1u << ib);
                if (!(any_nz & bit)) continue;
                uint8_t scv = 0, mnv = 0;
                if (ib < 4) { scv = sc12[ib] & 63u; mnv = sc12[ib + 4] & 63u; }
                else { scv = (sc12[ib + 4] & 0x0Fu) | ((sc12[ib - 4] >> 6) << 4); mnv = (sc12[ib + 4] >> 4) | ((sc12[ib] >> 6) << 4); }
                const vi raw = v_loadu((sb + 16 + ((ib >> 1) << 5)));
                const vi q4 = (ib & 1) ? v_and(v_srli16_4(raw), m0f) : v_and(raw, m0f);
                const vi sc = v_set1_16(static_cast<short>(scv));
                for (int m = 0; m < M; ++m) {
                    if (!(qx[m][s].nz32 & bit)) continue;
                    const vi xv = v_load((qx[m][s].qs + ib * 32));
                    acci[m] = v_add32(acci[m], v_madd16(v_maddubs(q4, xv), sc));
                    const int16_t* bs = qx[m][s].bsums8 + ib * 4;
                    msum[m] += static_cast<int>(mnv) * (bs[0] + bs[1] + bs[2] + bs[3]);
                }
            }
            for (int m = 0; m < M; ++m) {
                if (!qx[m][s].nz32) continue;
                accf[m] = v_fmadd(_mm256_set1_ps(d * qx[m][s].d), v_cvt_ps(acci[m]), accf[m]);
                accf[m] = _mm256_sub_ps(accf[m], _mm256_setr_ps(dmin * qx[m][s].d * static_cast<float>(msum[m]), 0, 0, 0, 0, 0, 0, 0));
            }
        }
        for (int m = 0; m < M; ++m) outs[m][i] = hsum8_ps(accf[m]);
    }
}

// Q8_0 AVX1
template <int M>
void rows_q80_m_avx1(const uint8_t* base, int nsb, int r0, int nrows, const Q8KBlk* const* qx, float* const* outs) {
    const size_t rowb = static_cast<size_t>(nsb) * 272u;
    const vi ones16 = v_set1_16(1);
    for (int i = 0; i < nrows; ++i) {
        const uint8_t* rowp = base + static_cast<size_t>(r0 + i) * rowb;
        __m256 accf[M];
        for (int m = 0; m < M; ++m) accf[m] = _mm256_setzero_ps();
        for (int s = 0; s < nsb; ++s) {
            uint8_t any_nz = 0;
            for (int m = 0; m < M; ++m) any_nz |= qx[m][s].nz32;
            if (!any_nz) continue;
            const uint8_t* sb = rowp + static_cast<size_t>(s) * 272u;
            for (int ib = 0; ib < 8; ++ib) {
                const uint8_t bit = static_cast<uint8_t>(1u << ib);
                if (!(any_nz & bit)) continue;
                const uint8_t* blk = sb + ib * 34;
                const float dw = half_to_float(iq_u16(blk));
                const vi wv = v_loadu((blk + 2));
                const vi wa = v_abs8(wv);
                for (int m = 0; m < M; ++m) {
                    if (!(qx[m][s].nz32 & bit)) continue;
                    const vi xv = v_load((qx[m][s].qs + ib * 32));
                    const vi xs = v_sign8(xv, wv);
                    const vi dp = v_madd16(v_maddubs(wa, xs), ones16);
                    accf[m] = v_fmadd(_mm256_set1_ps(dw * qx[m][s].d), v_cvt_ps(dp), accf[m]);
                }
            }
        }
        for (int m = 0; m < M; ++m) outs[m][i] = hsum8_ps(accf[m]);
    }
}

template <int M>
void dispatch_iq_m_avx1(int code, const uint8_t* base, int nsb, int r0, int nrows, const Q8KBlk* const* qx, float* const* outs) {
    switch (code) {
        case DC_IQ1_S:   rows_iq1s_m_avx1<M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_IQ1_M:   rows_iq1m_m_avx1<M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_IQ2_XXS: rows_iq_std_m_avx1<DC_IQ2_XXS, M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_IQ2_XS:  rows_iq_std_m_avx1<DC_IQ2_XS, M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_IQ2_S:   rows_iq_std_m_avx1<DC_IQ2_S, M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_IQ3_XXS: rows_iq_std_m_avx1<DC_IQ3_XXS, M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_IQ3_S:   rows_iq_std_m_avx1<DC_IQ3_S, M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_IQ4_XS:  rows_iq_std_m_avx1<DC_IQ4_XS, M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_Q4_K:    rows_q4k_m_avx1<M>(base, nsb, r0, nrows, qx, outs); break;
        case DC_Q8_0:    rows_q80_m_avx1<M>(base, nsb, r0, nrows, qx, outs); break;
        default: break;
    }
}

}  // namespace

void rows_dot_iq_avx1(int code, const uint8_t* base, int K, int r0, int nrows, const float* x, float* out) {
    const int nsb = K >> 8;
    if ((K & 255) != 0 || nsb <= 0 || nsb > 32) return;
    alignas(64) Q8KBlk qx[32];
    quantize_q8k_avx1(x, nsb, qx);
    const Q8KBlk* qp[1] = {qx};
    float* op[1] = {out};
    dispatch_iq_m_avx1<1>(code, base, nsb, r0, nrows, qp, op);
}

void rows_dot_iq_m_avx1(int code, const uint8_t* base, int K, int r0, int nrows, const float* const* xs, int M, float* const* outs) {
    const int nsb = K >> 8;
    if ((K & 255) != 0 || nsb <= 0 || nsb > 32) return;
    for (int m0 = 0; m0 < M; m0 += 4) {
        const int mc = std::min(4, M - m0);
        alignas(64) Q8KBlk qx[4][32];
        const Q8KBlk* qp[4];
        float* op[4];
        for (int k = 0; k < mc; ++k) {
            quantize_q8k_avx1(xs[m0 + k], nsb, qx[k]);
            qp[k] = qx[k];
            op[k] = outs[m0 + k];
        }
        switch (mc) {
            case 1: dispatch_iq_m_avx1<1>(code, base, nsb, r0, nrows, qp, op); break;
            case 2: dispatch_iq_m_avx1<2>(code, base, nsb, r0, nrows, qp, op); break;
            case 3: dispatch_iq_m_avx1<3>(code, base, nsb, r0, nrows, qp, op); break;
            default: dispatch_iq_m_avx1<4>(code, base, nsb, r0, nrows, qp, op); break;
        }
    }
}

}  // namespace ncx::cpux
'@

function Add-NemoAvx1Kernel([string]$Dir) {
    # returns $true when the sources hold the kernel; changes nothing if any expected line is missing
    $src = Join-Path $Dir 'engine\src\nemochonk'
    $new = Join-Path $src 'ncx\ncx_cpu_expert_iq_avx1.cpp'
    $implFile = Join-Path $src 'ncx\ncx_cpu_expert_impl.hpp'
    $incFile = Join-Path $src 'ncx\ncx_cpu_expert_avx1.inc'
    $cmlFile = Join-Path $src 'CMakeLists.txt'
    foreach ($f in @($implFile, $incFile, $cmlFile, (Join-Path $src 'ncx\ncx_cpu_expert_iq_avx2.cpp'))) {
        if (-not (Test-Path -LiteralPath $f)) { return $false }
    }
    $impl = [IO.File]::ReadAllText($implFile).Replace("`r`n", "`n")
    $inc = [IO.File]::ReadAllText($incFile).Replace("`r`n", "`n")
    $cml = [IO.File]::ReadAllText($cmlFile).Replace("`r`n", "`n")
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    if (-not $cml.Contains('ncx_cpu_expert_iq_avx1.cpp')) {
        if ($inc.Contains('rows_dot_iq_avx1') -or $impl.Contains('rows_dot_iq_avx1')) { return $false } # upstream has its own
        $aImpl = 'void rows_dot_iq_avx2(int code,'
        $aOne = '    if (code == DC_MX && (K & 63) == 0) {'
        $aMany = '    const bool ok = (code == DC_MX'
        $aCml = 'add_library(ncx_cpuexp STATIC ${_ncx_cpuexp_srcs})'
        foreach ($pair in @(@($impl, $aImpl), @($inc, $aOne), @($inc, $aMany), @($cml, $aCml))) {
            if ([regex]::Matches($pair[0], [regex]::Escape($pair[1])).Count -ne 1) { return $false }
        }
        $decl = @(
            'void rows_dot_iq_avx1(int code, const uint8_t* base, int K, int r0, int nrows, const float* x, float* out);'
            'void rows_dot_iq_m_avx1(int code, const uint8_t* base, int K, int r0, int nrows, const float* const* xs, int M, float* const* outs);'
        ) -join "`n"
        $impl = $impl.Replace($aImpl, $decl + "`n" + $aImpl)
        $one = @(
            '    if (code >= DC_IQ1_S && code <= DC_Q8_0 && (K & 255) == 0 && K <= 32 * 256) {'
            '        rows_dot_iq_avx1(code, base, K, r0, nrows, x, out);'
            '        return;'
            '    }'
        ) -join "`n"
        $inc = $inc.Replace($aOne, $one + "`n" + $aOne)
        $many = $one.Replace('rows_dot_iq_avx1(code, base, K, r0, nrows, x, out)', 'rows_dot_iq_m_avx1(code, base, K, r0, nrows, xs, M, outs)')
        $inc = $inc.Replace($aMany, $many + "`n" + $aMany)
        $add = @(
            'target_sources(ncx_cpuexp PRIVATE ncx/ncx_cpu_expert_iq_avx1.cpp)'
            'if(MSVC)'
            '  set_source_files_properties(ncx/ncx_cpu_expert_iq_avx1.cpp PROPERTIES COMPILE_OPTIONS "/arch:AVX")'
            'else()'
            '  set_source_files_properties(ncx/ncx_cpu_expert_iq_avx1.cpp PROPERTIES COMPILE_OPTIONS "-mavx")'
            'endif()'
        ) -join "`n"
        $cml = $cml.Replace($aCml, $aCml + "`n" + $add)
        [IO.File]::WriteAllText($new, $NemoAvx1IqSource, $utf8)
        [IO.File]::WriteAllText($implFile, $impl, $utf8)
        [IO.File]::WriteAllText($incFile, $inc, $utf8)
        [IO.File]::WriteAllText($cmlFile, $cml, $utf8)
    } else {
        [IO.File]::WriteAllText($new, $NemoAvx1IqSource, $utf8)
    }
    return $true
}

function Install-NemoChonk {
    param(
        [string]$RootDir, [string]$Python, [string]$VsPath, $Cuda, [int]$GpuArch, [string]$GpuName,
        [double]$GpuMemGb, [double]$RamGb, [string]$NpxExe, [string]$UvxExe,
        [string]$Release = ''   # -Update: the release the other engine is built from
    )

    Show-ScreenTitle '6' '7' 'STRATA SOURCES AND NEMOCHONK ENGINE'

    if ($GpuArch -lt 61) { throw ('The ncx engine needs compute capability 6.1 or newer; this GPU is sm_{0}.' -f $GpuArch) }
    $tag = $NemoStrataTag
    if ($Release) { $tag = $Release }
    elseif ($script:BoundParams.ContainsKey('StrataVersion') -and $StrataVersion -match '^v?\d+(\.\d+){2,3}$') { $tag = 'v' + $StrataVersion.TrimStart('v') }
    if ($tag -ne $NemoStrataTag) { Write-Status warn 'Strata' ('{0}: the NemoChonk path was written against {1} only' -f $tag, $NemoStrataTag) }

    $verLabel = $tag.TrimStart('v')
    $cudaLabel = $Cuda.Version.ToString()
    $dir = Join-Path $RootDir ('NemoChonk-{0}-avx-cuda-{1}' -f $verLabel, $cudaLabel)  # not Strata-*: -Update never removes it
    $terminal = Join-Path $dir 'terminal'
    $logDir = Join-Path $dir 'install-logs'
    $dataDir = Join-Path $RootDir 'Strata-data'
    $nemoDir = Join-Path $dataDir 'nemochonk'     # outside models\, so the Qwen4 scans never see it
    $filesDir = Join-Path $dataDir 'files'
    Write-Status pass 'Folder' $dir
    $prev = $null
    if ($Update) { # v2026.12.0005: -Update keeps context, port and tray switches (read before anything is written)
        $prev = Get-NemoConfig $RootDir
        if ($prev) {
            $i = [Array]::IndexOf([object[]]@($prev.args), '--ctx')
            if ($i -ge 0 -and -not $script:BoundParams.ContainsKey('Context')) { $Context = [int]@($prev.args)[$i + 1] }
            if ($prev.PSObject.Properties['port'] -and -not $script:BoundParams.ContainsKey('Port')) { $Port = [int]$prev.port }
        }
    }

    $script:InstallStage = 'NemoChonk sources'
    $srcCml = Join-Path $dir 'engine\src\nemochonk\CMakeLists.txt'
    if (-not (Test-Path -LiteralPath $srcCml)) {
        if (Test-Path -LiteralPath $dir) { throw "$dir exists but holds no NemoChonk sources. Move or delete it and run the script again." }
        Write-Status info 'Download' ('Cloning Strata {0} ...' -f $tag)
        Invoke-Streaming -CommandLine ('git -c advice.detachedHead=false clone --depth 1 --branch "{0}" "{1}" "{2}"' -f $tag, $StrataRepo, $dir) -LogFile (Join-Path $env:TEMP 'strata-avx-clone.log') -OnLine { param($line) }
        if ($script:LastExit -ne 0 -or -not (Test-Path -LiteralPath $srcCml)) { throw ('git clone of Strata {0} failed; log: {1}' -f $tag, (Join-Path $env:TEMP 'strata-avx-clone.log')) }
    }
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $script:StepLogDir = $logDir
    Write-Status pass 'Sources' ('Strata {0}' -f $tag)

    $avx1Iq = if (Add-NemoAvx1Kernel $dir) { '1' } else { '0' } # v2026.12.0006
    if ($avx1Iq -eq '1') { Write-Status pass 'Kernel' 'AVX1 CPU experts for GGUF IQ codes added' }
    else { Write-Status warn 'Kernel' ('Strata {0} differs from the expected sources: built without the AVX1 IQ kernel' -f $tag) }

    # ---- engine: standalone build of target ncx, shipped by upstream as strata-nemochonk
    $script:InstallStage = 'NemoChonk engine'
    $buildDir = Join-Path $dir 'build-nemochonk'
    $exe = Join-Path $buildDir 'strata-nemochonk.exe'
    $infoFile = Join-Path $dir 'nemochonk-build.json'
    $env:CUDA_PATH = $Cuda.Path
    $env:Path = (Join-Path $Cuda.Path 'bin') + ';' + (Join-Path $Cuda.Path 'bin\x64') + ';' + $env:Path
    $current = $false
    if ((Test-Path -LiteralPath $exe) -and (Test-Path -LiteralPath $infoFile) -and -not $Rebuild) {
        try {
            $info = Get-Content -LiteralPath $infoFile -Raw | ConvertFrom-Json
            $current = ($info.tag -eq $tag -and $info.cuda -eq $cudaLabel -and [int]$info.arch -eq $GpuArch -and [string]$info.avx1iq -eq $avx1Iq)
        } catch { }
    }
    if ($current) {
        Write-Status pass 'Engine' 'Already built (use -Rebuild to compile again)'
    } else {
        if (Test-Path -LiteralPath $buildDir) { Remove-Item -LiteralPath $buildDir -Recurse -Force }
        $vcvars = Join-Path $VsPath 'VC\Auxiliary\Build\vcvars64.bat'
        $jobs = $Jobs
        if ($jobs -le 0) { $jobs = [math]::Max(2, [math]::Min(12, [Environment]::ProcessorCount)) }
        $cudaF = $Cuda.Path.Replace('\', '/')
        Write-Status info 'Compile' ('Configuring ncx (sm_{0}, CUDA {1}) ...' -f $GpuArch, $cudaLabel)
        # CUDA 13.5: CCCL stops with C1189 under the traditional MSVC preprocessor; CUDAFLAGS keeps CMake's default CUDA flags
        # no global /arch:AVX2 in this project: AVX2 / AVX-512 files are separate and chosen at run time, AVX1 kernels are inside the baseline file
        $cfgCmd = ('call "{0}" >nul && cd /d "{1}" && set "CUDAFLAGS=-Xcompiler=/Zc:preprocessor" && cmake -S engine\src\nemochonk -B build-nemochonk -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CUDA_ARCHITECTURES={2} "-DCMAKE_CUDA_COMPILER={3}/bin/nvcc.exe" "-DCUDAToolkit_ROOT={3}"' -f $vcvars, $dir, $GpuArch, $cudaF)
        [void](Invoke-Tool -What 'configure' -CommandLine $cfgCmd -LogFile (Join-Path $logDir 'cmake-configure.log'))
        Write-Status pass 'Configure' 'Done'
        Write-Status info 'Compile' ('Building with {0} parallel jobs' -f $jobs)
        $buildCmd = ('call "{0}" >nul && cd /d "{1}" && cmake --build build-nemochonk --target ncx -j {2}' -f $vcvars, $dir, $jobs)
        $span = Invoke-Tool -What 'compile' -CommandLine $buildCmd -LogFile (Join-Path $logDir 'cmake-build.log')
        $built = Join-Path $buildDir 'ncx.exe'
        if (-not (Test-Path -LiteralPath $built)) { throw 'ncx.exe was not produced. See install-logs\cmake-build.log.' }
        Copy-Item -LiteralPath $built -Destination $exe -Force   # Strata recognises the engine by this name
        [ordered]@{ tag = $tag; cuda = $cudaLabel; arch = $GpuArch; avx1iq = $avx1Iq; built = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content -LiteralPath $infoFile -Encoding ASCII
        Write-Status pass 'Compile' ('Done in {0:N0} min {1:N0} s' -f [math]::Floor($span.TotalMinutes), $span.Seconds)
    }
    $engineVersion = [string](@(& $exe --version) | Select-Object -First 1)
    if ($engineVersion -notmatch '^strata-nemochonk ') { throw ('The built engine does not answer --version (got: "{0}", exit code {1}).' -f $engineVersion, $LASTEXITCODE) }
    Write-Status pass 'Engine' $engineVersion

    # ---- python environment
    $script:InstallStage = 'NemoChonk packages'
    $venvPy = Join-Path $terminal '.venv\Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $venvPy)) {
        & $Python -m venv (Join-Path $terminal '.venv')
        if ($LASTEXITCODE -ne 0) { throw 'Could not create the Python environment.' }
    }
    [void](Invoke-Tool -What 'requirements' -CommandLine ('"{0}" -m pip install --disable-pip-version-check -r "{1}"' -f $venvPy, (Join-Path $terminal 'requirements.txt')) -LogFile (Join-Path $logDir 'pip-requirements.log'))
    Write-Status pass 'Packages' 'Strata requirements installed'
    Wait-Screen

    # =========================================================
    Show-ScreenTitle '7' '7' 'NEMOCHONK MODEL, CONFIG AND LAUNCHER'
    # =========================================================
    $script:InstallStage = 'NemoChonk model'
    $script:InstallModelId = 'nemochonk'
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $helper = Join-Path $logDir 'nemochonk_helper.py'
    $specPath = Join-Path $logDir 'nemochonk-spec.json'
    [IO.File]::WriteAllText($helper, $NemoHelperSource, $utf8)
    $script:NemoResult = $null
    [IO.File]::WriteAllText($specPath, (@{ terminal = $terminal; build = $NemoBuild } | ConvertTo-Json), $utf8)
    $rowsJson = (& $venvPy $helper $specPath files) -join "`n"
    if ($LASTEXITCODE -ne 0 -or -not $rowsJson) { throw 'Could not read the NemoChonk file list from the Strata sources.' }
    $rows = ConvertFrom-Json $rowsJson

    New-Item -ItemType Directory -Force -Path $nemoDir | Out-Null
    $missing = 0.0
    foreach ($r in $rows) {
        $dest = Join-Path $nemoDir $r.Path.Replace('/', '\')
        if (-not (Test-Path -LiteralPath $dest)) {
            # a copy the user already put into models\_other is hard-linked instead of downloaded again
            $other = Get-ChildItem -LiteralPath (Join-Path $dataDir 'models\_other') -Recurse -File -Filter $r.Name -ErrorAction SilentlyContinue |
                Where-Object { $_.Length -eq $r.Size } | Select-Object -First 1
            if ($other) { Link-File -Source $other.FullName -Dest $dest } else { $missing += [double]$r.Size }
        }
    }
    $free = (Get-PSDrive -Name (Split-Path $nemoDir -Qualifier).TrimEnd(':')).Free
    if ($missing -gt 0 -and $free -lt ($missing + 2GB) -and -not $Force) { throw ('Not enough free disk space for NemoChonk: {0} to download, {1} free.' -f (Format-Size $missing), (Format-Size $free)) }
    foreach ($r in $rows) { Get-RemoteFile -Entry $r -Dest (Join-Path $nemoDir $r.Path.Replace('/', '\')) }
    $modelPath = Join-Path $nemoDir $rows[0].Name

    New-Item -ItemType Directory -Force -Path $filesDir | Out-Null
    $mcp = [ordered]@{}
    if ($NpxExe) { $mcp['files'] = [ordered]@{ command = $NpxExe; args = @('-y', '@modelcontextprotocol/server-filesystem', $filesDir) } }
    if ($UvxExe) { $mcp['web'] = [ordered]@{ command = $UvxExe; args = @('mcp-server-fetch') } }
    $cfgPath = Join-Path $dir 'nemochonk.json'
    $spec = [ordered]@{
        terminal = $terminal; build = $NemoBuild; model = $modelPath; exe = $exe; config = $cfgPath
        ctx = $Context; port = $Port; ram_gib = $RamGb; log = (Join-Path $dir 'nemochonk.log')
        card = [ordered]@{ index = 0; name = $GpuName; vram_gb = $GpuMemGb; compute_cap = ('{0}.{1}' -f [math]::Floor($GpuArch / 10), ($GpuArch % 10)) }
        lib_dirs = @((Join-Path $Cuda.Path 'bin\x64'), (Join-Path $Cuda.Path 'bin') | Where-Object { Test-Path -LiteralPath $_ })
        mcp_servers = $mcp
        vision = (Join-Path $nemoDir 'NemoChonk-Nano-95B-A7B-Vision.strata')
        # without AVX2 the CPU picture reader of ncx runs as scalar code, so the card reads pictures when it has room
        vision_device = $(if ($GpuMemGb -ge 11) { 'gpu' } else { 'cpu' })
    }
    [IO.File]::WriteAllText($specPath, ($spec | ConvertTo-Json -Depth 6), $utf8)
    $planText = (& $venvPy $helper $specPath config) -join ' '
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $cfgPath)) { throw 'Could not write the NemoChonk run config.' }
    $new = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($prev) {
        Copy-NemoSwitches -From $prev -To $new
        [IO.File]::WriteAllText($cfgPath, ($new | ConvertTo-Json -Depth 10), $utf8)
    }
    $imagesOn = [bool]$new.PSObject.Properties['nemochonk_vision']
    $webOn = [bool]($new.PSObject.Properties['mcp_servers'] -and $new.mcp_servers.PSObject.Properties['web'])
    $filesOn = [bool]($new.PSObject.Properties['mcp_servers'] -and $new.mcp_servers.PSObject.Properties['files'])
    Write-Status pass 'Config' $cfgPath -Detail $planText

    $launcherPath = Join-Path $dir 'launch.ps1'
    [IO.File]::WriteAllText($launcherPath, $LauncherSource, $utf8)
    Write-Status pass 'Launcher' $launcherPath
    $title = $NemoTitle
    $script:IconDir = Join-Path $dataDir 'icons'
    $arguments = ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Config "{1}" -Title "{2}" -Version "{3}" -FilesDir "{4}" -Web "{5}" -Port {6}' -f $launcherPath, $cfgPath, $title, $ScriptVersion, $(if ($filesOn) { $filesDir } else { '' }), $(if ($webOn) { 'On' } else { 'Off' }), $Port)
    if (-not $NoShortcuts) {
        $lnkPath = Join-Path ([Environment]::GetFolderPath('Desktop')) ('{0} AVX CUDA {1}.lnk' -f $title, $cudaLabel)
        $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
        $lnk.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $lnk.Arguments = $arguments
        $lnk.WorkingDirectory = $dir
        $icon = Resolve-ModelIcon ([pscustomobject]@{ id = $NemoId; title = $title })
        if ($icon) { $lnk.IconLocation = ($icon + ',0') }
        $lnk.Save()
        # v2026.12.0007: the shortcuts under the two earlier titles are removed
        foreach ($old in 'NemoChonk 95B IQ2_XXS', 'NemoChonk 95B (IQ2_XXS)') {
            Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('Desktop')) ('{0} AVX CUDA {1}.lnk' -f $old, $cudaLabel)) -Force -ErrorAction SilentlyContinue
        }
        Write-Status pass 'Shortcut' $lnkPath
    }
    Write-Host ''
    Write-Host '  NemoChonk is installed (experimental).' -ForegroundColor Green
    Write-Host ('  Start: powershell ' + $arguments) -ForegroundColor Gray
    Write-Host ('  Engine log: ' + (Join-Path $dir 'nemochonk.log') + '  (look for "[ncx] CPU experts: ... (avx1)")') -ForegroundColor Gray
    $script:NemoResult = @{
        ModelName = [string]$new.model_name
        Config = $cfgPath; Launcher = $launcherPath; BuildDir = $dir; Python = $venvPy; Port = $Port
        FilesDir = $(if ($filesOn) { $filesDir } else { '' }); Web = $webOn; Images = $imagesOn; Engine = $engineVersion; Tag = $tag
        Link = ('{0} AVX CUDA {1}' -f $title, $cudaLabel)
    }
}

# =============================================
# v2026.12.0007: Muse Glimmer 1.5 30B (ISTA-DASLab GSQ-RCO IQ3_XXS) on the strata-glimmer engine of Strata.
# =============================================
$GlimmerStrataTag = 'v0.2.44'
$GlimmerBuild     = 'GSQ-RCO-IQ3_XXS'
$GlimmerId        = 'muse-glimmer-1.5-30b-gsq-rco'   # the ID of the model list
$GlimmerTitle     = 'Meta Muse Glimmer 1.5 30B (IQ3_XXS)' # v2026.12.0008
$GlimmerModelFile = 'Muse-Glimmer-1.5-30B-GSQ-RCO-IQ3_XXS.gguf'

function Get-GlimmerConfig([string]$RootDir) {
    $f = @(Get-ChildItem -Path (Join-Path $RootDir 'Glimmer-*\glimmer.json') -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending) | Select-Object -First 1
    if (-not $f) { return $null }
    try { return (Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { return $null }
}

# picture input of strata-glimmer is the --mmproj argument; switched off, its path is parked in glimmer_mmproj_off
function Set-GlimmerImages($j, [bool]$On) {
    $from = if ($On) { 'glimmer_mmproj_off' } else { 'glimmer_mmproj' }
    if (-not $j.PSObject.Properties[$from]) { return }
    $path = [string]$j.$from
    $a = @($j.args); $new = @()
    for ($k = 0; $k -lt $a.Count; $k++) {
        if ($a[$k] -eq '--mmproj' -or $a[$k] -eq '--vision-mode') { $k++; continue }
        $new += $a[$k]
    }
    if ($On) {
        $device = if ($j.PSObject.Properties['glimmer_vision_device']) { [string]$j.glimmer_vision_device } else { 'cpu' }
        $new += @('--mmproj', $path, '--vision-mode', $device)
    }
    $j.args = $new
    $to = if ($On) { 'glimmer_mmproj' } else { 'glimmer_mmproj_off' }
    $j | Add-Member -NotePropertyName $to -NotePropertyValue $path -Force
    $j.PSObject.Properties.Remove($from)
}

# v2026.12.0007: desktop shortcuts of an earlier NemoChonk (v2026.12.0008: and Muse Glimmer) install get the new title (file name and window title)
function Update-NemoShortcutName {
    $desktop = [Environment]::GetFolderPath('Desktop')
    foreach ($pair in @(@('NemoChonk 95B IQ2_XXS', $NemoTitle), @('NemoChonk 95B (IQ2_XXS)', $NemoTitle), @('Muse Glimmer 1.5 30B (IQ3_XXS)', $GlimmerTitle))) {
        $old = $pair[0]; $new = $pair[1]
        foreach ($f in @(Get-ChildItem -LiteralPath $desktop -Filter ($old + ' AVX CUDA *.lnk') -File -ErrorAction SilentlyContinue)) {
            try {
                $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($f.FullName)
                $lnk.Arguments = $lnk.Arguments.Replace(('-Title "{0}"' -f $old), ('-Title "{0}"' -f $new))
                $lnk.Save()
                Move-Item -LiteralPath $f.FullName -Destination (Join-Path $desktop $f.Name.Replace($old, $new)) -Force
                Write-Status pass 'Shortcut' ('Renamed to {0}' -f $new)
            } catch { Write-Status warn 'Shortcut' ('Not renamed: {0}' -f $_.Exception.Message) }
        }
    }
}

# tray entry of the Glimmer install ($script:GlimmerResult is set by Install-Glimmer)
function New-GlimmerTrayEntry([string]$MenuTag, [string]$BenchPath) {
    $r = $script:GlimmerResult
    return [pscustomobject]@{
        tag = $MenuTag
        id = $GlimmerId; title = $GlimmerTitle; modelName = $r.ModelName; quant = 'IQ3_XXS'; config = $r.Config; launcher = $r.Launcher; buildDir = $r.BuildDir
        python = $r.Python; port = $r.Port; filesDir = $r.FilesDir; web = $r.Web; images = $r.Images
        icon = (Resolve-ModelIcon ([pscustomobject]@{ id = $GlimmerId; title = $GlimmerTitle })); benchmark = $BenchPath
        site = 'https://huggingface.co/ISTA-DASLab/Muse-Glimmer-1.5-30B-GSQ-RCO-GGUF'
    }
}

$GlimmerHelperSource = @'
import json
import sys
from pathlib import Path

spec = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))
sys.path.insert(0, spec["terminal"])
from strata_control import glimmer_family as fam
from strata_control import glimmer_fit as fit

if sys.argv[2] == "files":
    rows = []
    for name in [fam.build_file(spec["build"]), fam.MMPROJ_FILE]:
        size, sha = fam.pin_of(name)
        rows.append({"Name": name, "Path": name, "Url": fam.urls_for(name)[0], "Size": size, "Sha": sha})
    print(json.dumps(rows))
else:
    model = Path(spec["model"])
    mmproj = Path(spec["mmproj"])
    hw = {"build": spec["build"], "context": spec["ctx"], "parallel": 1, "sm_major": spec["sm_major"], "draft": False}
    plan = fit.plan(spec["vram_gb"], spec["ram_gib"], **hw)
    args = fit.launch_plan(model, spec["vram_gb"], spec["ram_gib"], mmproj_path=mmproj,
                           vision_mode=plan.vision_mode, kv=plan.kv_global, **hw)
    args = list(args) + ["--suffix", "0"]  # v2026.12.0008: it runs only at temperature 0 (the benchmark)
    cfg = {
        "exe": spec["exe"],
        "args": args,
        "cwd": spec["terminal"],
        "tokenizer": spec["tokenizer"],
        "model_name": fam.TAG + spec["build"].lower(),
        "arch": fam.ARCH,
        "family": fam.FAMILY,
        "log": spec["log"],
        "lib_dirs": spec["lib_dirs"],
        "port": spec["port"],
        "drafting": "off",
        "gpu": 0,
        "gpus_asked": True,
        "sampling": dict(fam.SAMPLING_DEFAULTS),
        fam.VISION_CONFIG_KEY: str(mmproj),
        fam.VISION_DEVICE_KEY: plan.vision_mode,
    }
    if spec["mcp_servers"]:
        cfg["mcp_servers"] = spec["mcp_servers"]
        cfg["mcp"] = {"start_timeout_s": 180}
    Path(spec["config"]).write_text(json.dumps(cfg, indent=2), encoding="utf-8")
    print(plan.note + ": " + " ".join(args[2:]))
'@

# v2026.12.0008: Strata's MCP tool loop sends tool results without "name"; the Muse template requires it
# v2026.12.0009: also the tool-use limit note of Strata 0.2.45 and newer (a second "tool" message)
function Repair-GlimmerServer {
    param([string]$Terminal)
    $path = Join-Path $Terminal 'serve\server.py'
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $text = [IO.File]::ReadAllText($path, $utf8)
    $changed = $false

    $old = 'messages += [{"role": "tool", "content": r} for r in results]'
    $new = 'messages += [{"role": "tool", "name": c.name, "content": r} for c, r in zip(calls, results)]'
    if ($text.Contains($old)) { $text = $text.Replace($old, $new); $changed = $true }
    elseif (-not $text.Contains($new)) { Write-Status warn 'Tool calls' 'The line to patch is not in serve\server.py of this Strata version; not changed' }

    # absent before 0.2.45: nothing to patch there
    $oldLimit = 'messages.append({"role": "tool", "content":'
    $newLimit = 'messages.append({"role": "tool", "name": calls[-1].name, "content":'
    if ($text.Contains($oldLimit)) { $text = $text.Replace($oldLimit, $newLimit); $changed = $true }

    if ($changed) {
        [IO.File]::WriteAllText($path, $text, $utf8)
        Write-Status pass 'Tool calls' 'Server patched'
    } else {
        Write-Status pass 'Tool calls' 'Nothing to patch'
    }
}

function Install-Glimmer {
    param(
        [string]$RootDir, [string]$Python, [string]$VsPath, $Cuda, [int]$GpuArch, [string]$GpuName,
        [double]$GpuMemGb, [double]$RamGb, [string]$NpxExe, [string]$UvxExe,
        [string]$Release = ''   # -Update: the release the other engines are built from
    )

    Show-ScreenTitle '6' '7' 'STRATA SOURCES AND GLIMMER ENGINE'

    if ($GpuArch -lt 75) { throw ('The strata-glimmer path of this installer needs compute capability 7.5 or newer; this GPU is sm_{0}.' -f $GpuArch) }
    $tag = $GlimmerStrataTag
    if ($Release) { $tag = $Release }
    elseif ($script:BoundParams.ContainsKey('StrataVersion') -and $StrataVersion -match '^v?\d+(\.\d+){2,3}$') { $tag = 'v' + $StrataVersion.TrimStart('v') }
    if ($tag -ne $GlimmerStrataTag) { Write-Status warn 'Strata' ('{0}: the Glimmer path was written against {1} only' -f $tag, $GlimmerStrataTag) }

    $cudaLabel = $Cuda.Version.ToString()
    $dir = Join-Path $RootDir ('Glimmer-{0}-avx-cuda-{1}' -f $tag.TrimStart('v'), $cudaLabel)
    $terminal = Join-Path $dir 'terminal'
    $logDir = Join-Path $dir 'install-logs'
    $dataDir = Join-Path $RootDir 'Strata-data'
    $gliDir = Join-Path $dataDir 'glimmer'     # outside models\, so the Qwen4 scans never see it
    $filesDir = Join-Path $dataDir 'files'
    Write-Status pass 'Folder' $dir
    $prev = $null
    if ($Update) { # -Update keeps context, port and tray switches (read before anything is written)
        $prev = Get-GlimmerConfig $RootDir
        if ($prev) {
            $i = [Array]::IndexOf([object[]]@($prev.args), '--ctx')
            if ($i -ge 0 -and -not $script:BoundParams.ContainsKey('Context')) { $Context = [int]@($prev.args)[$i + 1] }
            if ($prev.PSObject.Properties['port'] -and -not $script:BoundParams.ContainsKey('Port')) { $Port = [int]$prev.port }
        }
    }

    $script:InstallStage = 'Glimmer sources'
    $srcCml = Join-Path $dir 'engine\src\glimmer\CMakeLists.txt'
    if (-not (Test-Path -LiteralPath $srcCml)) {
        if (Test-Path -LiteralPath $dir) { throw "$dir exists but holds no Glimmer sources. Move or delete it and run the script again." }
        Write-Status info 'Download' ('Cloning Strata {0} ...' -f $tag)
        Invoke-Streaming -CommandLine ('git -c advice.detachedHead=false clone --depth 1 --branch "{0}" "{1}" "{2}"' -f $tag, $StrataRepo, $dir) -LogFile (Join-Path $env:TEMP 'strata-avx-clone.log') -OnLine { param($line) }
        if ($script:LastExit -ne 0 -or -not (Test-Path -LiteralPath $srcCml)) { throw ('git clone of Strata {0} failed; log: {1}' -f $tag, (Join-Path $env:TEMP 'strata-avx-clone.log')) }
    }
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $script:StepLogDir = $logDir
    Write-Status pass 'Sources' ('Strata {0}' -f $tag)
    Repair-GlimmerServer $terminal # v2026.12.0008

    # ---- engine: standalone build of target strata-glimmer
    $script:InstallStage = 'Glimmer engine'
    $buildDir = Join-Path $dir 'build-glimmer'
    $exe = Join-Path $buildDir 'strata-glimmer.exe'
    $infoFile = Join-Path $dir 'glimmer-build.json'
    $env:CUDA_PATH = $Cuda.Path
    $env:Path = (Join-Path $Cuda.Path 'bin') + ';' + (Join-Path $Cuda.Path 'bin\x64') + ';' + $env:Path
    $current = $false
    if ((Test-Path -LiteralPath $exe) -and (Test-Path -LiteralPath $infoFile) -and -not $Rebuild) {
        try {
            $info = Get-Content -LiteralPath $infoFile -Raw | ConvertFrom-Json
            $current = ($info.tag -eq $tag -and $info.cuda -eq $cudaLabel -and [int]$info.arch -eq $GpuArch)
        } catch { }
    }
    if ($current) {
        Write-Status pass 'Engine' 'Already built (use -Rebuild to compile again)'
    } else {
        if (Test-Path -LiteralPath $buildDir) { Remove-Item -LiteralPath $buildDir -Recurse -Force }
        $vcvars = Join-Path $VsPath 'VC\Auxiliary\Build\vcvars64.bat'
        $jobs = $Jobs
        if ($jobs -le 0) { $jobs = [math]::Max(2, [math]::Min(12, [Environment]::ProcessorCount)) }
        $cudaF = $Cuda.Path.Replace('\', '/')
        Write-Status info 'Compile' ('Configuring strata-glimmer (sm_{0}, CUDA {1}) ...' -f $GpuArch, $cudaLabel)
        # STRATA_GLIMMER_AVX2 stays OFF (upstream default): the AVX2 / AVX-512 files are chosen at run time
        $cfgCmd = ('call "{0}" >nul && cd /d "{1}" && set "CUDAFLAGS=-Xcompiler=/Zc:preprocessor" && cmake -S engine\src\glimmer -B build-glimmer -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CUDA_ARCHITECTURES={2} "-DCMAKE_CUDA_COMPILER={3}/bin/nvcc.exe" "-DCUDAToolkit_ROOT={3}"' -f $vcvars, $dir, $GpuArch, $cudaF)
        [void](Invoke-Tool -What 'configure' -CommandLine $cfgCmd -LogFile (Join-Path $logDir 'cmake-configure.log'))
        Write-Status pass 'Configure' 'Done'
        Write-Status info 'Compile' ('Building with {0} parallel jobs' -f $jobs)
        $buildCmd = ('call "{0}" >nul && cd /d "{1}" && cmake --build build-glimmer --target strata-glimmer -j {2}' -f $vcvars, $dir, $jobs)
        $span = Invoke-Tool -What 'compile' -CommandLine $buildCmd -LogFile (Join-Path $logDir 'cmake-build.log')
        if (-not (Test-Path -LiteralPath $exe)) { throw 'strata-glimmer.exe was not produced. See install-logs\cmake-build.log.' }
        [ordered]@{ tag = $tag; cuda = $cudaLabel; arch = $GpuArch; built = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content -LiteralPath $infoFile -Encoding ASCII
        Write-Status pass 'Compile' ('Done in {0:N0} min {1:N0} s' -f [math]::Floor($span.TotalMinutes), $span.Seconds)
    }
    $engineVersion = [string](@(& $exe --version) | Select-Object -First 1)
    if ($engineVersion -notmatch '^strata-glimmer ') { throw ('The built engine does not answer --version (got: "{0}", exit code {1}).' -f $engineVersion, $LASTEXITCODE) }
    Write-Status pass 'Engine' $engineVersion

    # ---- python environment
    $script:InstallStage = 'Glimmer packages'
    $venvPy = Join-Path $terminal '.venv\Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $venvPy)) {
        & $Python -m venv (Join-Path $terminal '.venv')
        if ($LASTEXITCODE -ne 0) { throw 'Could not create the Python environment.' }
    }
    [void](Invoke-Tool -What 'requirements' -CommandLine ('"{0}" -m pip install --disable-pip-version-check -r "{1}"' -f $venvPy, (Join-Path $terminal 'requirements.txt')) -LogFile (Join-Path $logDir 'pip-requirements.log'))
    Write-Status pass 'Packages' 'Strata requirements installed'
    Wait-Screen

    # =========================================================
    Show-ScreenTitle '7' '7' 'GLIMMER MODEL, CONFIG AND LAUNCHER'
    # =========================================================
    $script:InstallStage = 'Glimmer model'
    $script:InstallModelId = 'glimmer'
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $helper = Join-Path $logDir 'glimmer_helper.py'
    $specPath = Join-Path $logDir 'glimmer-spec.json'
    [IO.File]::WriteAllText($helper, $GlimmerHelperSource, $utf8)
    $script:GlimmerResult = $null
    [IO.File]::WriteAllText($specPath, (@{ terminal = $terminal; build = $GlimmerBuild } | ConvertTo-Json), $utf8)
    $rowsJson = (& $venvPy $helper $specPath files) -join "`n"
    if ($LASTEXITCODE -ne 0 -or -not $rowsJson) { throw 'Could not read the Glimmer file list from the Strata sources.' }
    $rows = ConvertFrom-Json $rowsJson

    New-Item -ItemType Directory -Force -Path $gliDir | Out-Null
    $missing = 0.0
    foreach ($r in $rows) {
        $dest = Join-Path $gliDir $r.Name
        if (-not (Test-Path -LiteralPath $dest)) {
            # a copy the user already put into models\_other is hard-linked instead of downloaded again
            $other = Get-ChildItem -LiteralPath (Join-Path $dataDir 'models\_other') -Recurse -File -Filter $r.Name -ErrorAction SilentlyContinue |
                Where-Object { $_.Length -eq $r.Size } | Select-Object -First 1
            if ($other) { Link-File -Source $other.FullName -Dest $dest } else { $missing += [double]$r.Size }
        }
    }
    $free = (Get-PSDrive -Name (Split-Path $gliDir -Qualifier).TrimEnd(':')).Free
    if ($missing -gt 0 -and $free -lt ($missing + 2GB) -and -not $Force) { throw ('Not enough free disk space for Muse Glimmer: {0} to download, {1} free.' -f (Format-Size $missing), (Format-Size $free)) }
    foreach ($r in $rows) { Get-RemoteFile -Entry $r -Dest (Join-Path $gliDir $r.Name) }
    $modelPath = Join-Path $gliDir $rows[0].Name

    # tokenizer and chat template come out of the GGUF
    $tokDir = Join-Path $gliDir 'tokenizer'
    if (-not (Test-Path -LiteralPath (Join-Path $tokDir 'tokenizer.json'))) {
        New-Item -ItemType Directory -Force -Path $tokDir | Out-Null
        & $exe --export-tokenizer $modelPath $tokDir | Out-Null
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $tokDir 'tokenizer.json'))) { throw ('strata-glimmer could not export the tokenizer (exit code {0}).' -f $LASTEXITCODE) }
    }
    Write-Status pass 'Tokenizer' $tokDir

    New-Item -ItemType Directory -Force -Path $filesDir | Out-Null
    $mcp = [ordered]@{}
    if ($NpxExe) { $mcp['files'] = [ordered]@{ command = $NpxExe; args = @('-y', '@modelcontextprotocol/server-filesystem', $filesDir) } }
    if ($UvxExe) { $mcp['web'] = [ordered]@{ command = $UvxExe; args = @('mcp-server-fetch') } }
    $cfgPath = Join-Path $dir 'glimmer.json'
    $spec = [ordered]@{
        terminal = $terminal; build = $GlimmerBuild; model = $modelPath; mmproj = (Join-Path $gliDir $rows[1].Name); tokenizer = $tokDir
        exe = $exe; config = $cfgPath; ctx = $Context; port = $Port; ram_gib = $RamGb; vram_gb = $GpuMemGb
        sm_major = [int][math]::Floor($GpuArch / 10); log = (Join-Path $dir 'glimmer.log')
        lib_dirs = @((Join-Path $Cuda.Path 'bin\x64'), (Join-Path $Cuda.Path 'bin') | Where-Object { Test-Path -LiteralPath $_ })
        mcp_servers = $mcp
    }
    [IO.File]::WriteAllText($specPath, ($spec | ConvertTo-Json -Depth 6), $utf8)
    $planText = (& $venvPy $helper $specPath config) -join ' '
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $cfgPath)) { throw 'Could not write the Glimmer run config.' }
    $new = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($prev) {
        Copy-NemoSwitches -From $prev -To $new   # web / files switches; its picture keys do not exist here
        if ($prev.PSObject.Properties['glimmer_mmproj_off']) { Set-GlimmerImages $new $false }
        [IO.File]::WriteAllText($cfgPath, ($new | ConvertTo-Json -Depth 10), $utf8)
    }
    $imagesOn = [bool]$new.PSObject.Properties['glimmer_mmproj']
    $webOn = [bool]($new.PSObject.Properties['mcp_servers'] -and $new.mcp_servers.PSObject.Properties['web'])
    $filesOn = [bool]($new.PSObject.Properties['mcp_servers'] -and $new.mcp_servers.PSObject.Properties['files'])
    Write-Status pass 'Config' $cfgPath -Detail $planText

    $launcherPath = Join-Path $dir 'launch.ps1'
    [IO.File]::WriteAllText($launcherPath, $LauncherSource, $utf8)
    Write-Status pass 'Launcher' $launcherPath
    $title = $GlimmerTitle
    $script:IconDir = Join-Path $dataDir 'icons'
    $arguments = ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Config "{1}" -Title "{2}" -Version "{3}" -FilesDir "{4}" -Web "{5}" -Port {6}' -f $launcherPath, $cfgPath, $title, $ScriptVersion, $(if ($filesOn) { $filesDir } else { '' }), $(if ($webOn) { 'On' } else { 'Off' }), $Port)
    if (-not $NoShortcuts) {
        $lnkPath = Join-Path ([Environment]::GetFolderPath('Desktop')) ('{0} AVX CUDA {1}.lnk' -f $title, $cudaLabel)
        $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
        $lnk.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $lnk.Arguments = $arguments
        $lnk.WorkingDirectory = $dir
        $icon = Resolve-ModelIcon ([pscustomobject]@{ id = $GlimmerId; title = $title })
        if ($icon) { $lnk.IconLocation = ($icon + ',0') }
        $lnk.Save()
        # v2026.12.0008: the shortcut under the earlier title is removed
        Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath('Desktop')) ('Muse Glimmer 1.5 30B (IQ3_XXS) AVX CUDA {0}.lnk' -f $cudaLabel)) -Force -ErrorAction SilentlyContinue
        Write-Status pass 'Shortcut' $lnkPath
    }
    Write-Host ''
    Write-Host '  Muse Glimmer is installed (experimental).' -ForegroundColor Green
    Write-Host ('  Start: powershell ' + $arguments) -ForegroundColor Gray
    Write-Host ('  Engine log: ' + (Join-Path $dir 'glimmer.log')) -ForegroundColor Gray
    $script:GlimmerResult = @{
        ModelName = [string]$new.model_name
        Config = $cfgPath; Launcher = $launcherPath; BuildDir = $dir; Python = $venvPy; Port = $Port
        FilesDir = $(if ($filesOn) { $filesDir } else { '' }); Web = $webOn; Images = $imagesOn; Engine = $engineVersion; Tag = $tag
        Link = ('{0} AVX CUDA {1}' -f $title, $cudaLabel)
    }
}

# =============================================
# DEEPSEEK (-Model deepseek): v2026.12.0009
# DeepSeek-V4.1-Flash-1214 GSQ-RCO IQ1_S on the strata-dsv41 engine of Strata, compiled on this PC.
# The file list and the engine arguments come from the Python modules of the cloned Strata sources.
# =============================================
$DsStrataTag = 'v0.2.46'
$DsBuild     = 'GSQ-RCO-IQ1_S'
$DsId        = 'deepseek-v4.1-flash-1214-gsq-rco'   # the ID of the model list
$DsTitle     = 'DeepSeek V4.1 Flash 1214 (IQ1_S)'
$DsModelFile = 'DeepSeek-V4.1-Flash-1214-GSQ-RCO-IQ1_S-00001-of-00005.gguf'

function Get-DeepSeekConfig([string]$RootDir) {
    $f = @(Get-ChildItem -Path (Join-Path $RootDir 'DeepSeek-*\deepseek41.json') -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending) | Select-Object -First 1
    if (-not $f) { return $null }
    try { return (Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json) } catch { return $null }
}

# tray entry of the DeepSeek install ($script:DsResult is set by Install-DeepSeek)
function New-DeepSeekTrayEntry([string]$MenuTag, [string]$BenchPath) {
    $r = $script:DsResult
    return [pscustomobject]@{
        tag = $MenuTag
        id = $DsId; title = $DsTitle; modelName = $r.ModelName; quant = 'IQ1_S'; config = $r.Config; launcher = $r.Launcher; buildDir = $r.BuildDir
        python = $r.Python; port = $r.Port; filesDir = $r.FilesDir; web = $r.Web; images = $r.Images
        icon = (Resolve-ModelIcon ([pscustomobject]@{ id = $DsId; title = $DsTitle })); benchmark = $BenchPath
        site = 'https://huggingface.co/ISTA-DASLab/DeepSeek-V4.1-Flash-1214-GSQ-RCO-GGUF'
    }
}

$DsHelperSource = @'
import json
import shutil
import sys
from pathlib import Path

spec = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8-sig"))
terminal = Path(spec["terminal"])
sys.path.insert(0, str(terminal))
sys.path.insert(0, str(terminal / "tools"))
from strata_control import dsv41_family as fam
from strata_control import dsv41_fit as fit

if sys.argv[2] == "files":
    rows = [{"Name": n, "Url": fam.urls_for(n)[0], "Size": fam.size_of(n)}
            for n in fam.files_of(spec["build"])]
    print(json.dumps(rows))
else:
    model = Path(spec["model"])
    folder = model.parent
    tokdir = folder / "tokenizer"
    tokdir.mkdir(parents=True, exist_ok=True)
    if not (tokdir / "vocab.json").is_file():
        import strata_tokenizer
        strata_tokenizer.extract_dir(model, tokdir)
    if not (tokdir / "chat_template.jinja").is_file():
        shutil.copy2(terminal / "serve" / "fixtures" / "deepseek41" / "chat_template.jinja", tokdir / "chat_template.jinja")
    engram = folder / fam.ENGRAM_IQ4_FILE
    dspark = folder / fam.DSPARK_FILE
    mmproj = folder / fam.MMPROJ_FILE
    plan = fit.plan(spec["vram_gb"], spec["ram_gib"], build=spec["build"], context=spec["ctx"])
    args = fit.launch_plan(model, spec["vram_gb"], spec["ram_gib"], build=spec["build"], context=spec["ctx"],
                           engram_path=engram, dspark_path=dspark, mmproj_path=mmproj,
                           vision_mode=plan.vision_mode)
    cfg = {
        "exe": spec["exe"],
        "args": args,
        "cwd": spec["terminal"],
        "tokenizer": str(tokdir),
        "model_name": fam.TAG + spec["build"].lower(),
        "arch": fam.ARCH,
        "family": fam.FAMILY,
        "log": spec["log"],
        "lib_dirs": spec["lib_dirs"],
        "port": spec["port"],
        "drafting": "auto" if plan.use_dspark and spec["ram_gib"] >= 64 else "off",  # below 64 GB: DSpark off (faster prefill on 32 GB)
        "gpu": 0,
        "gpus_asked": True,
        "sampling": dict(fam.SAMPLING_DEFAULTS),
        fam.ENGRAM_CONFIG_KEY: str(engram),
        fam.DSPARK_CONFIG_KEY: str(dspark),
        fam.VISION_CONFIG_KEY: str(mmproj),
        fam.VISION_DEVICE_KEY: plan.vision_mode,
        "dsv41_tight": fit.is_tight_vram(spec["vram_gb"]),
    }
    if spec["mcp_servers"]:
        cfg["mcp_servers"] = spec["mcp_servers"]
        cfg["mcp"] = {"start_timeout_s": 180}
    Path(spec["config"]).write_text(json.dumps(cfg, indent=2), encoding="utf-8")
    print(plan.note + ": " + " ".join(args[2:]))
'@

function Install-DeepSeek {
    param(
        [string]$RootDir, [string]$Python, [string]$VsPath, $Cuda, [int]$GpuArch, [string]$GpuName,
        [double]$GpuMemGb, [double]$RamGb, [string]$NpxExe, [string]$UvxExe,
        [string]$Release = ''   # -Update: the release the other engines are built from
    )

    Show-ScreenTitle '6' '7' 'STRATA SOURCES AND DEEPSEEK ENGINE'

    if ($GpuArch -lt 75) { throw ('The strata-dsv41 path of this installer needs compute capability 7.5 or newer; this GPU is sm_{0}.' -f $GpuArch) }
    if ($GpuMemGb -lt 11.5 -and -not $Force) { throw ('DeepSeek V4.1 Flash needs a GPU with at least 12 GB; {0} has {1} GB (-Force overrides).' -f $GpuName, $GpuMemGb) }
    if ($RamGb -lt 64) { Write-Status warn 'RAM' ('{0} GB: Strata plans this model for 64 GB or more; the rest is read from the SSD' -f $RamGb) }
    $tag = $DsStrataTag
    if ($Release) { $tag = $Release }
    elseif ($script:BoundParams.ContainsKey('StrataVersion') -and $StrataVersion -match '^v?\d+(\.\d+){2,3}$') { $tag = 'v' + $StrataVersion.TrimStart('v') }
    if ($tag -ne $DsStrataTag) { Write-Status warn 'Strata' ('{0}: the DeepSeek path was written against {1} only' -f $tag, $DsStrataTag) }

    $cudaLabel = $Cuda.Version.ToString()
    $dir = Join-Path $RootDir ('DeepSeek-{0}-avx-cuda-{1}' -f $tag.TrimStart('v'), $cudaLabel)
    $terminal = Join-Path $dir 'terminal'
    $logDir = Join-Path $dir 'install-logs'
    $dataDir = Join-Path $RootDir 'Strata-data'
    $dsDir = Join-Path $dataDir 'deepseek41'     # outside models\, so the Qwen4 scans never see it
    $filesDir = Join-Path $dataDir 'files'
    Write-Status pass 'Folder' $dir
    $prev = $null
    if ($Update) { # -Update keeps context, port and tray switches (read before anything is written)
        $prev = Get-DeepSeekConfig $RootDir
        if ($prev) {
            $i = [Array]::IndexOf([object[]]@($prev.args), '--max-context')
            if ($i -ge 0 -and -not $script:BoundParams.ContainsKey('Context')) { $Context = [int]@($prev.args)[$i + 1] }
            if ($prev.PSObject.Properties['port'] -and -not $script:BoundParams.ContainsKey('Port')) { $Port = [int]$prev.port }
        }
    }

    $script:InstallStage = 'DeepSeek sources'
    $srcCml = Join-Path $dir 'engine\src\dsv41\CMakeLists.txt'
    if (-not (Test-Path -LiteralPath $srcCml)) {
        if (Test-Path -LiteralPath $dir) { throw "$dir exists but holds no DeepSeek sources. Move or delete it and run the script again." }
        Write-Status info 'Download' ('Cloning Strata {0} ...' -f $tag)
        Invoke-Streaming -CommandLine ('git -c advice.detachedHead=false clone --depth 1 --branch "{0}" "{1}" "{2}"' -f $tag, $StrataRepo, $dir) -LogFile (Join-Path $env:TEMP 'strata-avx-clone.log') -OnLine { param($line) }
        if ($script:LastExit -ne 0 -or -not (Test-Path -LiteralPath $srcCml)) { throw ('git clone of Strata {0} failed; log: {1}' -f $tag, (Join-Path $env:TEMP 'strata-avx-clone.log')) }
    }
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $script:StepLogDir = $logDir
    Write-Status pass 'Sources' ('Strata {0}' -f $tag)
    Repair-GlimmerServer $terminal # the same line of serve\server.py: tool results carry the function name

    # ---- engine: standalone build of target strata-dsv41
    $script:InstallStage = 'DeepSeek engine'
    $buildDir = Join-Path $dir 'build-dsv41'
    $exe = Join-Path $buildDir 'strata-dsv41.exe'
    $infoFile = Join-Path $dir 'dsv41-build.json'
    $env:CUDA_PATH = $Cuda.Path
    $env:Path = (Join-Path $Cuda.Path 'bin') + ';' + (Join-Path $Cuda.Path 'bin\x64') + ';' + $env:Path
    $current = $false
    if ((Test-Path -LiteralPath $exe) -and (Test-Path -LiteralPath $infoFile) -and -not $Rebuild) {
        try {
            $info = Get-Content -LiteralPath $infoFile -Raw | ConvertFrom-Json
            $current = ($info.tag -eq $tag -and $info.cuda -eq $cudaLabel -and [int]$info.arch -eq $GpuArch)
        } catch { }
    }
    if ($current) {
        Write-Status pass 'Engine' 'Already built (use -Rebuild to compile again)'
    } else {
        if (Test-Path -LiteralPath $buildDir) { Remove-Item -LiteralPath $buildDir -Recurse -Force }
        $vcvars = Join-Path $VsPath 'VC\Auxiliary\Build\vcvars64.bat'
        $jobs = $Jobs
        if ($jobs -le 0) { $jobs = [math]::Max(2, [math]::Min(12, [Environment]::ProcessorCount)) }
        $cudaF = $Cuda.Path.Replace('\', '/')
        Write-Status info 'Compile' ('Configuring strata-dsv41 (sm_{0}, CUDA {1}) ...' -f $GpuArch, $cudaLabel)
        # no global /arch switch: the AVX / AVX2 / AVX-512 files carry their own and are chosen at run time
        $cfgCmd = ('call "{0}" >nul && cd /d "{1}" && set "CUDAFLAGS=-Xcompiler=/Zc:preprocessor" && cmake -S engine\src\dsv41 -B build-dsv41 -G Ninja -DCMAKE_BUILD_TYPE=Release -DSTRATA_BUILD_TESTS=OFF -DCMAKE_CUDA_ARCHITECTURES={2} "-DCMAKE_CUDA_COMPILER={3}/bin/nvcc.exe" "-DCUDAToolkit_ROOT={3}"' -f $vcvars, $dir, $GpuArch, $cudaF)
        [void](Invoke-Tool -What 'configure' -CommandLine $cfgCmd -LogFile (Join-Path $logDir 'cmake-configure.log'))
        Write-Status pass 'Configure' 'Done'
        Write-Status info 'Compile' ('Building with {0} parallel jobs' -f $jobs)
        $buildCmd = ('call "{0}" >nul && cd /d "{1}" && cmake --build build-dsv41 --target strata-dsv41 -j {2}' -f $vcvars, $dir, $jobs)
        $span = Invoke-Tool -What 'compile' -CommandLine $buildCmd -LogFile (Join-Path $logDir 'cmake-build.log')
        if (-not (Test-Path -LiteralPath $exe)) { throw 'strata-dsv41.exe was not produced. See install-logs\cmake-build.log.' }
        [ordered]@{ tag = $tag; cuda = $cudaLabel; arch = $GpuArch; built = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content -LiteralPath $infoFile -Encoding ASCII
        Write-Status pass 'Compile' ('Done in {0:N0} min {1:N0} s' -f [math]::Floor($span.TotalMinutes), $span.Seconds)
    }
    $engineVersion = [string](@(& $exe --version) | Select-Object -First 1)
    if ($engineVersion -notmatch '^strata-dsv41 ') { throw ('The built engine does not answer --version (got: "{0}", exit code {1}).' -f $engineVersion, $LASTEXITCODE) }
    Write-Status pass 'Engine' $engineVersion

    # ---- python environment
    $script:InstallStage = 'DeepSeek packages'
    $venvPy = Join-Path $terminal '.venv\Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $venvPy)) {
        & $Python -m venv (Join-Path $terminal '.venv')
        if ($LASTEXITCODE -ne 0) { throw 'Could not create the Python environment.' }
    }
    [void](Invoke-Tool -What 'requirements' -CommandLine ('"{0}" -m pip install --disable-pip-version-check -r "{1}"' -f $venvPy, (Join-Path $terminal 'requirements.txt')) -LogFile (Join-Path $logDir 'pip-requirements.log'))
    Write-Status pass 'Packages' 'Strata requirements installed'
    Wait-Screen

    # =========================================================
    Show-ScreenTitle '7' '7' 'DEEPSEEK MODEL, CONFIG AND LAUNCHER'
    # =========================================================
    $script:InstallStage = 'DeepSeek model'
    $script:InstallModelId = 'deepseek'
    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $helper = Join-Path $logDir 'deepseek_helper.py'
    $specPath = Join-Path $logDir 'deepseek-spec.json'
    [IO.File]::WriteAllText($helper, $DsHelperSource, $utf8)
    $script:DsResult = $null
    [IO.File]::WriteAllText($specPath, (@{ terminal = $terminal; build = $DsBuild } | ConvertTo-Json), $utf8)
    $rowsJson = (& $venvPy $helper $specPath files) -join "`n"
    if ($LASTEXITCODE -ne 0 -or -not $rowsJson) { throw 'Could not read the DeepSeek file list from the Strata sources.' }
    $rows = ConvertFrom-Json $rowsJson

    New-Item -ItemType Directory -Force -Path $dsDir | Out-Null
    $missing = 0.0
    foreach ($r in $rows) {
        $dest = Join-Path $dsDir $r.Name
        if (-not (Test-Path -LiteralPath $dest)) {
            # a copy the user already put into models\_other is hard-linked instead of downloaded again
            $other = Get-ChildItem -LiteralPath (Join-Path $dataDir 'models\_other') -Recurse -File -Filter $r.Name -ErrorAction SilentlyContinue |
                Where-Object { $_.Length -eq $r.Size } | Select-Object -First 1
            if ($other) { Link-File -Source $other.FullName -Dest $dest }
            else {
                $have = 0
                if (Test-Path -LiteralPath "$dest.part") { $have = (Get-Item -LiteralPath "$dest.part").Length }
                $missing += [math]::Max([double]0, [double]$r.Size - $have)
            }
        }
    }
    $free = (Get-PSDrive -Name (Split-Path $dsDir -Qualifier).TrimEnd(':')).Free
    if ($missing -gt 0 -and $free -lt ($missing + 2GB) -and -not $Force) { throw ('Not enough free disk space for DeepSeek: {0} to download, {1} free.' -f (Format-Size $missing), (Format-Size $free)) }
    foreach ($r in $rows) {
        $dest = Join-Path $dsDir $r.Name
        # a file with the pinned size that was verified before needs no call to Hugging Face
        if ((Test-Path -LiteralPath $dest) -and (Test-Path -LiteralPath "$dest.sha256ok") -and (Get-Item -LiteralPath $dest).Length -eq $r.Size) {
            Write-Status pass 'File' ('{0} - Already there and verified' -f $r.Name)
            continue
        }
        $entry = Get-HfEntryByUrl -Url $r.Url   # size and SHA-256 as Hugging Face serves them now
        if ($entry.Size -ne $r.Size) { Write-Status warn 'File' ('{0}: size on Hugging Face ({1}) differs from the pin of Strata {2} ({3})' -f $r.Name, $entry.Size, $tag, $r.Size) }
        Get-RemoteFile -Entry $entry -Dest $dest
    }
    $modelPath = Join-Path $dsDir $DsModelFile

    New-Item -ItemType Directory -Force -Path $filesDir | Out-Null
    $mcp = [ordered]@{}
    if ($NpxExe) { $mcp['files'] = [ordered]@{ command = $NpxExe; args = @('-y', '@modelcontextprotocol/server-filesystem', $filesDir) } }
    if ($UvxExe) { $mcp['web'] = [ordered]@{ command = $UvxExe; args = @('mcp-server-fetch') } }
    $cfgPath = Join-Path $dir 'deepseek41.json'
    $spec = [ordered]@{
        terminal = $terminal; build = $DsBuild; model = $modelPath
        exe = $exe; config = $cfgPath; ctx = $Context; port = $Port; ram_gib = $RamGb; vram_gb = $GpuMemGb
        log = (Join-Path $dir 'deepseek41.log')
        lib_dirs = @((Join-Path $Cuda.Path 'bin\x64'), (Join-Path $Cuda.Path 'bin') | Where-Object { Test-Path -LiteralPath $_ })
        mcp_servers = $mcp
    }
    [IO.File]::WriteAllText($specPath, ($spec | ConvertTo-Json -Depth 6), $utf8)
    $planText = (& $venvPy $helper $specPath config) -join ' '
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $cfgPath)) { throw 'Could not write the DeepSeek run config.' }
    $new = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($prev) {
        Copy-NemoSwitches -From $prev -To $new   # web / files switches
        if ($prev.PSObject.Properties['ui_vision_enabled']) { $new | Add-Member -NotePropertyName ui_vision_enabled -NotePropertyValue $prev.ui_vision_enabled -Force }
        [IO.File]::WriteAllText($cfgPath, ($new | ConvertTo-Json -Depth 10), $utf8)
    }
    $imagesOn = -not ($new.PSObject.Properties['ui_vision_enabled'] -and $new.ui_vision_enabled -eq $false)
    $webOn = [bool]($new.PSObject.Properties['mcp_servers'] -and $new.mcp_servers.PSObject.Properties['web'])
    $filesOn = [bool]($new.PSObject.Properties['mcp_servers'] -and $new.mcp_servers.PSObject.Properties['files'])
    Write-Status pass 'Config' $cfgPath -Detail $planText

    $launcherPath = Join-Path $dir 'launch.ps1'
    [IO.File]::WriteAllText($launcherPath, $LauncherSource, $utf8)
    Write-Status pass 'Launcher' $launcherPath
    $title = $DsTitle
    $script:IconDir = Join-Path $dataDir 'icons'
    $arguments = ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Config "{1}" -Title "{2}" -Version "{3}" -FilesDir "{4}" -Web "{5}" -Port {6}' -f $launcherPath, $cfgPath, $title, $ScriptVersion, $(if ($filesOn) { $filesDir } else { '' }), $(if ($webOn) { 'On' } else { 'Off' }), $Port)
    if (-not $NoShortcuts) {
        $lnkPath = Join-Path ([Environment]::GetFolderPath('Desktop')) ('{0} AVX CUDA {1}.lnk' -f $title, $cudaLabel)
        $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($lnkPath)
        $lnk.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $lnk.Arguments = $arguments
        $lnk.WorkingDirectory = $dir
        $icon = Resolve-ModelIcon ([pscustomobject]@{ id = $DsId; title = $title })
        if ($icon) { $lnk.IconLocation = ($icon + ',0') }
        $lnk.Save()
        Write-Status pass 'Shortcut' $lnkPath
    }
    Write-Host ''
    Write-Host '  DeepSeek V4.1 Flash is installed (experimental).' -ForegroundColor Green
    Write-Host ('  Start: powershell ' + $arguments) -ForegroundColor Gray
    Write-Host ('  Engine log: ' + (Join-Path $dir 'deepseek41.log')) -ForegroundColor Gray
    $script:DsResult = @{
        ModelName = [string]$new.model_name
        Config = $cfgPath; Launcher = $launcherPath; BuildDir = $dir; Python = $venvPy; Port = $Port
        FilesDir = $(if ($filesOn) { $filesDir } else { '' }); Web = $webOn; Images = $imagesOn; Engine = $engineVersion; Tag = $tag
        Link = ('{0} AVX CUDA {1}' -f $title, $cudaLabel)
    }
}

# builds the engines that are not q4_lite (NemoChonk, Glimmer, DeepSeek); a failure is fatal only when -Fatal is set
function Install-SideEngines {
    param([bool]$Nemo, [bool]$Glimmer, [bool]$DeepSeek, [hashtable]$Common, [string]$Release, [bool]$Fatal)
    $script:NemoResult = $null
    $script:GlimmerResult = $null
    $script:DsResult = $null
    $todo = @()
    if ($Nemo) { $todo += @{ Name = 'NemoChonk'; Min = $NemoStrataTag; Command = 'Install-NemoChonk' } }
    if ($Glimmer) { $todo += @{ Name = 'Muse Glimmer'; Min = $GlimmerStrataTag; Command = 'Install-Glimmer' } }
    if ($DeepSeek) { $todo += @{ Name = 'DeepSeek'; Min = $DsStrataTag; Command = 'Install-DeepSeek' } }
    foreach ($e in $todo) {
        try {
            if ($Release -and [version]$Release.TrimStart('v') -lt [version]$e.Min.TrimStart('v')) {
                throw ('Strata {0} cannot run it ({1} or newer is needed): the installed one is left as it is' -f $Release, $e.Min)
            }
            & $e.Command @Common -Release $Release
        } catch {
            if ($Fatal -and $todo.Count -eq 1) { throw }
            Write-Status warn $e.Name ('Not installed: {0}' -f $_.Exception.Message)
            if ($e.Command -eq 'Install-NemoChonk') { $script:NemoResult = $null } elseif ($e.Command -eq 'Install-Glimmer') { $script:GlimmerResult = $null } else { $script:DsResult = $null }
        }
    }
    if ($Fatal -and -not $script:NemoResult -and -not $script:GlimmerResult -and -not $script:DsResult) { throw 'No model was installed; see the warnings above.' }
}

function Resolve-StrataTag {
    # v2026.12.0004: the release follows the choice of screen 4/7 (latest, latest with high performance, or a pinned version)
    $tags = @()
    foreach ($l in (& git ls-remote --tags --refs $StrataRepo)) {
        if ($l -match 'refs/tags/v(\d+\.\d+\.\d+(?:\.\d+)?)$') { $tags += [pscustomobject]@{ Tag = "v$($Matches[1])"; Ver = [version]$Matches[1] } }
    }
    $tagNote = 'latest release'
    if ($script:StrataMode -eq 'custom') {
        $tag = 'v' + $script:StrataPin.TrimStart('v')
        $tagNote = 'pinned version'
        if ($tags.Count -gt 0 -and @($tags | Where-Object { $_.Tag -eq $tag }).Count -eq 0) {
            throw ('Strata {0} was not found among the release tags of {1}. Newest tags: {2}' -f $tag, $StrataRepo, ((@($tags | Sort-Object Ver -Descending | Select-Object -First 8 | ForEach-Object { $_.Tag })) -join ', '))
        }
    } else {
        if ($tags.Count -eq 0) { throw 'Could not read the Strata release tags from GitHub.' }
        $tag = ($tags | Sort-Object Ver | Select-Object -Last 1).Tag
        if ($script:StrataMode -eq 'performance') {
            $perfTag = ''
            if ($script:StrataPerfPick) { $perfTag = 'v' + $script:StrataPerfPick }
            if ($perfTag -and @($tags | Where-Object { $_.Tag -eq $perfTag }).Count -gt 0) {
                $tag = $perfTag
                $tagNote = 'latest version ensuring high performance'
            } else {
                Write-Status warn 'Strata' 'No usable version with a measured result in strata-performance.md (or its tag is missing): the latest release is used'
            }
        }
    }
    return @{ Tag = $tag; Note = $tagNote; Tags = $tags }
}

function Start-Installer {
    Show-ScreenTitle '1' '7' 'INITIALIZATION AND SECURITY CHECKS'

    Write-Log "Installer $ScriptVersion started"
    if ($DebugMode) { Write-Host " DEBUG MODE: ENABLED" -ForegroundColor Magenta }
    if ($SkipVerify) { Write-Host " SELF-HASH VERIFICATION: DISABLED (Testing Mode)" -ForegroundColor Yellow }
    Write-Host ""

    Write-Host " Checking Windows system requirements..." -ForegroundColor Yellow
    try {
        if (-not [Environment]::Is64BitOperatingSystem) { throw 'A 64-bit Windows is required.' }
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $build = [int]$os.BuildNumber
        if ($build -lt 17763) {
            Write-Host " [WARNING] Older Windows build detected - TLS 1.2 may not work properly." -ForegroundColor Red
        } else {
            Write-Host " Windows Build: $build - PASSED" -ForegroundColor Green
        }
    } catch {
        Write-Host " [INFO] Could not determine Windows build." -ForegroundColor Gray
    }
    Write-Host ""

    Write-Host " Testing GitHub connectivity..." -ForegroundColor Yellow
    try {
        $null = Invoke-WebRequest -Uri "https://raw.githubusercontent.com" -UseBasicParsing -TimeoutSec 5 -ErrorAction Stop
        Write-Host " Repository access verification: PASSED" -ForegroundColor Green
    } catch {
        Write-Host " [WARNING] Cannot reach GitHub servers" -ForegroundColor Red
        Write-Host " Self-hash verification and the model database may be unavailable." -ForegroundColor Gray
    }
    Write-Host ""

    if (-not (Verify-ScriptHash)) {
        Write-Host " Update process aborted for security reasons." -ForegroundColor Red
        Pause-And-Credits
        exit 1
    }

    if (-not (Check-ForUpdaterUpdates)) { exit 100 }

    # =========================================================
    Show-ScreenTitle '2' '7' 'HARDWARE CHECK'
    # =========================================================

    $problems = 0

    $cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1)
    $hasAvx = $false; $hasAvx2 = $false
    try { $hasAvx = Get-HardwareFlag 39; $hasAvx2 = Get-HardwareFlag 40 } catch { Write-Status warn 'CPU' 'Could not read the instruction set flags' }
    $cpuName = ($cpu.Name -replace '\s+', ' ').Trim()
    if (-not $hasAvx) {
        Write-Status fail 'CPU' ('{0}: AVX not detected; the engine needs at least AVX' -f $cpuName)
        $problems++
    } elseif ($hasAvx2) {
        Write-Status pass 'CPU' $cpuName -TextColor White -Detail 'AVX2 present'
    } else {
        Write-Status pass 'CPU' $cpuName -TextColor White -Detail 'AVX, no AVX2'
    }

    if ($hasAvx2) {
        Write-Status warn 'AVX2' 'This CPU has AVX2, so the official Strata app can run this model directly. This installer still works (AVX build).'
    } elseif ($hasAvx) {
        Write-Status warn 'AVX build' 'No AVX2: the engine is compiled on this PC for AVX (STRATA_ISA_FLOOR=avx), once. Using AVX instead of AVX2 instructions may lower performance; this has not been confirmed.'
    }

    $smi = Get-NvidiaSmi
    # v2026.12.0003: NVIDIA (CUDA) or AMD Radeon (HIP). Auto takes NVIDIA when nvidia-smi exists, otherwise an AMD adapter.
    $amdGpus = @(Get-AmdGpus)
    $script:GpuBackend = 'cuda'
    if ($Backend -eq 'Hip') { $script:GpuBackend = 'hip' }
    elseif ($Backend -eq 'Auto' -and -not $smi -and $amdGpus.Count -gt 0) { $script:GpuBackend = 'hip' }
    $gpuName = ''; $gpuMemGb = 0; $gpuArch = 0; $gpuCount = 0; $driver = ''; $driverCuda = $null
    if ($script:GpuBackend -eq 'hip') {
        $hipCands = @($amdGpus | Sort-Object -Property @{ Expression = { [int](-not $_.Arch) } }, @{ Expression = { [int]$_.Integrated } })
        $hipPick = $null
        if ($hipCands.Count -gt 0) { $hipPick = $hipCands[0] }
        $hipArch = ''
        if ($AmdArch) {
            if ($AmdArch -notmatch '^gfx[0-9a-f]{3,4}$') { throw ("-AmdArch '{0}' is not a gfx architecture name (for example gfx1100)." -f $AmdArch) }
            $hipArch = $AmdArch
        } elseif ($hipPick) { $hipArch = [string]$hipPick.Arch }
        $gpuCount = $amdGpus.Count
        if ($hipPick) { $gpuName = [string]$hipPick.Name; $driver = [string]$hipPick.Driver } else { $gpuName = ('AMD GPU ({0})' -f $hipArch) }
        if (-not $hipPick -and -not $AmdArch) {
            Write-Status fail 'GPU' 'No AMD Radeon GPU found (no display adapter with PCI vendor 1002). Install the AMD driver (https://www.amd.com/en/support), restart, and run this script again; or pass -AmdArch gfxNNNN.'
            $problems++
        } else {
            $hipClass = Get-HipArchClass $hipArch
            $script:HipArch = $hipArch
            $script:HipClass = $hipClass
            if ($hipClass -eq 'validated') {
                Write-Status pass 'GPU' ('{0}, {1}' -f $gpuName, $hipArch) -TextColor White -Detail ('Driver {0}; architecture validated by Strata' -f $driver)
            } elseif ($hipClass -eq 'community') {
                Write-Status warn 'GPU' ('{0}, {1}' -f $gpuName, $hipArch) -Detail ('Community-tested architecture: Strata builds it, its author has not validated it. Driver {0}' -f $driver)
            } elseif ($hipClass -eq 'unvalidated') {
                Write-Status warn 'GPU' ('{0}, {1}' -f $gpuName, $hipArch) -Detail 'Unvalidated architecture: Strata compiles for it, but its author has not confirmed a run on it. It may fail.'
            } elseif ($hipClass -eq 'wave64') {
                Write-Status fail 'GPU' ('{0}, {1}: Vega / GCN (wave64) is not supported by this installer. The Windows HIP backend of Strata is wave32 only (RDNA2 and newer); its gfx906 route is community-tested on Linux only.' -f $gpuName, $hipArch)
                $problems++
            } else {
                Write-Status fail 'GPU' ('{0}: architecture {1}, which the HIP backend of Strata does not list. Supported: RDNA2 (RX 6000), RDNA3 (RX 7000, Radeon 780M), RDNA3.5, RDNA4 (RX 9000). If Windows reports the card under another name, pass -AmdArch gfxNNNN.' -f $gpuName, $(if ($hipArch) { $hipArch } else { 'not recognised' }))
                $problems++
            }
            if ($hipClass -in @('validated', 'community', 'unvalidated') -and $script:RocmDeviceWheels -notcontains $hipArch) {
                Write-Status fail 'ROCm' ('The ROCm index of AMD has no device package for {0} (rocm-sdk-device-{0}).' -f $hipArch)
                $problems++
            }
            if ($hipPick -and $hipPick.Integrated) { Write-Status warn 'GPU' 'Integrated GPU (shared system memory): Strata plans memory differently for these chips; this installer writes the argument set of a discrete card (--expert-cache auto), which is untested on an iGPU. Expect lower speed.' }
        }
        if ($gpuCount -gt 1) { Write-Status warn 'GPUs' ('{0} AMD adapters found; the engine is built for {1} only' -f $gpuCount, $hipArch) }
        if ($smi) { Write-Status warn 'GPU' 'An NVIDIA driver is present as well; -Backend Hip was given, so the AMD GPU is used.' }
    } else {
        if (-not $smi) {
            Write-Status fail 'GPU' 'The nvidia-smi tool was not found: install the current NVIDIA driver (https://www.nvidia.com/drivers), restart, and run this script again.'
            throw 'No NVIDIA driver.'
        }
        $gpuLine = (& $smi '--query-gpu=name,memory.total,compute_cap,driver_version' '--format=csv,noheader,nounits' | Select-Object -First 1)
        $gpuParts = $gpuLine -split ',' | ForEach-Object { $_.Trim() }
        $gpuName = $gpuParts[0]; $gpuMemGb = [math]::Round([double]$gpuParts[1] / 1024, 1); $gpuCap = $gpuParts[2]; $driver = $gpuParts[3]
        $gpuArch = [int]($gpuCap -replace '\.', '')
        $gpuCount = @(& $smi '--query-gpu=index' '--format=csv,noheader').Count
        $driverCuda = $null
        $header = (& $smi) -join "`n"
        if ($header -match 'CUDA Version:\s*([\d.]+)') { $driverCuda = [version]$Matches[1] }
        if ($gpuArch -lt 52) { # v2026.12.0002: only the pre-Maxwell cards stay refused
            Write-Status fail 'GPU' ('{0}, compute capability {1}: even the experimental build needs sm_52 (Maxwell) or newer' -f $gpuName, $gpuCap)
            $problems++
        } elseif ($gpuArch -lt 75) { # v2026.12.0002: legacy GPU - the experimental upstream path (STRATA_EXPERIMENTAL_SM60)
            $script:LegacyGpu = $true
            Write-Status warn 'GPU' ('{0}, {1} GB VRAM, compute capability {2}' -f $gpuName, $gpuMemGb, $gpuCap) -Detail 'Legacy GPU (Pascal / Volta): an EXPERIMENTAL, community-tested path. The engine is built with a CUDA 12.x toolkit (CUDA 13 dropped these cards) and -DSTRATA_EXPERIMENTAL_SM60=ON; it runs, but slower than on an RTX card.'
        } else {
            Write-Status pass 'GPU' ('{0}, {1} GB VRAM' -f $gpuName, $gpuMemGb) -TextColor White -Detail ('Compute Capability {0}, Driver {1}' -f $gpuCap, $driver)
        }
        if ($gpuCount -gt 1) { Write-Status warn 'GPUs' ('{0} NVIDIA GPUs found; GPU 0 is used' -f $gpuCount) }
        if ($gpuMemGb -lt 11) { Write-Status warn 'VRAM' 'Less than 12 GB: the model still runs, more experts stay in RAM (slower)' }
    }

    $ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
    if ($ramGb -lt 24) { Write-Status warn 'RAM' ('{0} GB - about 20 GB of experts are kept in RAM, 32 GB or more is recommended' -f $ramGb) }
    else { Write-Status pass 'RAM' ('{0} GB' -f $ramGb) }

    if ($script:GpuBackend -ne 'hip') {
        try {
            $pcie = (& $smi '--query-gpu=pcie.link.gen.gpumax,pcie.link.gen.hostmax,pcie.link.width.current' '--format=csv,noheader,nounits' | Select-Object -First 1) -split ',' | ForEach-Object { $_.Trim() }
            $gen = [math]::Min([int]$pcie[0], [int]$pcie[1])
            if ([int]$pcie[2] -lt 8) { Write-Status warn 'PCIe' ('Gen {0} x{1}: a narrow link slows the expert transfers' -f $gen, $pcie[2]) }
            else { Write-Status pass 'PCIe' ('Gen {0} x{1} (card supports Gen {2}, board Gen {3})' -f $gen, $pcie[1], $pcie[0], $pcie[1]) }
        } catch { Write-Status info 'PCIe' 'Not readable on this driver (skipped)' }
    }

    New-Item -ItemType Directory -Force -Path $Root | Out-Null
    $rootFull = (Resolve-Path -LiteralPath $Root).Path
    $drive = $rootFull
    $freeGb = $null
    try { $drive = Split-Path $rootFull -Qualifier; $freeGb = [math]::Round((Get-PSDrive -Name $drive.TrimEnd(':')).Free / 1GB) } catch { }

    # =========================================================
    Write-Host ''
    Write-Host ''
    Write-Host ' INSTALLATION PATH' -ForegroundColor Cyan
    Write-Host (' ' + ('=' * 51)) -ForegroundColor Cyan
    Write-Host ''

    $customFolder = $false
    # install folder: asked only when -Root was not given and the run is interactive
    if (-not $script:BoundParams.ContainsKey('Root') -and -not $Yes -and -not $Auto -and -not $Update) {
        Write-Host ('  Install folder (Enter = {0}). Models, build and logs go here.' -f $rootFull) -ForegroundColor Gray
        Write-Host '  Use a local NTFS drive, preferably an NVMe SSD. Do not move it later.' -ForegroundColor DarkGray
        Write-Host ''
        do {
            $ok = $true
            $in = (Read-Host '  Folder').Trim().Trim('"')
            if ($in -and $in -ne $rootFull) {
                if ($in -notmatch '^[A-Za-z]:\\') { Write-Host '  Enter a full path with a drive letter, e.g. D:\AI' -ForegroundColor Red; $ok = $false }
                else {
                    try {
                        New-Item -ItemType Directory -Force -Path $in -ErrorAction Stop | Out-Null
                        $newFull = (Resolve-Path -LiteralPath $in).Path
                        if ((Get-ChildItem -LiteralPath $rootFull -Force -ErrorAction SilentlyContinue | Measure-Object).Count -eq 0) { Remove-Item -LiteralPath $rootFull -Force -ErrorAction SilentlyContinue }
                        $rootFull = $newFull
                        $drive = Split-Path $rootFull -Qualifier
                        $freeGb = [math]::Round((Get-PSDrive -Name $drive.TrimEnd(':')).Free / 1GB)
                        $fmt = ''
                        try { $fmt = (New-Object System.IO.DriveInfo($drive)).DriveFormat } catch { }
                        if ($fmt -and $fmt -ne 'NTFS') { Write-Status warn 'Folder' ('{0} is {1}, not NTFS: file links between models may not work' -f $drive, $fmt) }
                        $customFolder = $true
                    } catch { Write-Host ('  Cannot use this folder: ' + $_.Exception.Message) -ForegroundColor Red; $ok = $false }
                }
            }
        } while (-not $ok)
    }
    # remember the answer so the elevation restart does not ask again
    $script:AnsweredRoot = $rootFull

    # free space of the chosen drive (what the chosen models need is checked on screen 3/7)
    $diskPath = if ($customFolder) { '' } else { $rootFull.TrimEnd('\') + '\  ' }
    Write-Host ''
    if ($null -ne $freeGb) {
        if ($freeGb -lt 40) {
            Write-StatusParts warn @(@{ T = $diskPath; C = 'White' }, @{ T = ('Only {0} GB free on {1} (40 GB needed). Pick another folder.' -f $freeGb, $drive); C = 'Yellow' })
        } else {
            Write-StatusParts pass @(@{ T = $diskPath; C = 'White' }, @{ T = ('{0} GB free on {1}' -f $freeGb, $drive); C = 'Gray' })
        }
    }
    Write-Host ''
    # v2026.12.0002: the folder overview lists every important path on its own, aligned line
    $foldersData  = Join-Path $rootFull 'Strata-data'
    $foldersModels = Join-Path $foldersData 'models'
    # v2026.12.0002: each element in parentheses - without them the -f operator swallows the commas
    foreach ($fl in @(
            ('Strata App:    {0}\Strata-<version>-avx-<cuda-x.y or hip-gfx>' -f $rootFull),
            ('Working Data:  {0}' -f $foldersData),
            ('Models Store:  {0}' -f $foldersModels),
            ('Other Models:  {0}' -f (Join-Path $foldersModels '_other')),
            ('Shared Files:  {0}' -f (Join-Path $foldersData 'files')))) {
        Write-Host ('  ' + $fl) -ForegroundColor Gray
    }

    if ($problems -gt 0 -and -not $Force) { throw 'Hardware check failed (see above). Use -Force to continue anyway.' }

    # v2026.12.0003: optional desktop shortcut "Strata AVX Files" to the shared files folder (Strata-data\files)
    $makeFilesLnk = $false
    $filesAsked = $false
    if (-not $NoShortcuts) {
        if ($Yes -or $Auto) { $makeFilesLnk = $true }
        elseif ($Update) { $makeFilesLnk = [bool](Test-Path -LiteralPath (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Strata AVX Files.lnk')) }
        else {
            $filesAsked = $true
            Write-Host ''
            Write-Host '  Create a "Strata AVX Files" shortcut on desktop? (Y/N): ' -NoNewline
            $filesAnswer = ''
            try {
                do { $filesAnswer = ([string]$Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown').Character).ToUpper() } while ($filesAnswer -ne 'Y' -and $filesAnswer -ne 'N')
                Write-Host $filesAnswer
            } catch {
                Write-Host ''
                do { $filesAnswer = ([string](Read-Host '  Y/N')).Trim().ToUpper() } while ($filesAnswer -ne 'Y' -and $filesAnswer -ne 'N')
            }
            $makeFilesLnk = ($filesAnswer -eq 'Y')
        }
    }

    if (-not $filesAsked) { Wait-Screen } # the question itself is the pause

    # v2026.12.0005: -Model nemochonk skips the Qwen4 model database and Strata version screens
    $nemo = (-not $Update -and $Model -match '^\s*(?i:nemochonk)\s*$')
    if ($nemo -and $script:GpuBackend -ne 'cuda') { throw '-Model nemochonk is implemented for NVIDIA (CUDA) only.' }

    $gli = (-not $Update -and $Model -match '^\s*(?i:(muse-)?glimmer)\s*$') # v2026.12.0007
    if ($gli -and $script:GpuBackend -ne 'cuda') { throw '-Model glimmer is implemented for NVIDIA (CUDA) only.' }
    $ds = (-not $Update -and $Model -match '^\s*(?i:deepseek)\s*$') # v2026.12.0009
    if ($ds -and $script:GpuBackend -ne 'cuda') { throw '-Model deepseek is implemented for NVIDIA (CUDA) only.' }
    $side = ($nemo -or $gli -or $ds)

    $nemoSel = @(); $gliSel = @(); $dsSel = @(); $sideOnly = $side; $wanted = @(); $dbNoMap = @{}; $dbSiteMap = @{}
    if ($nemo) { $nemoSel = @([pscustomobject]@{ Id = $NemoId }) }
    if ($gli) { $gliSel = @([pscustomobject]@{ Id = $GlimmerId }) }
    if ($ds) { $dsSel = @([pscustomobject]@{ Id = $DsId }) }

  if (-not $side) {
    # =========================================================
    Show-ScreenTitle '3' '7' 'MODEL DATABASE AND SELECTION'
    # =========================================================

    if ($Update) {
        # v2026.12.0002 (R5): update also re-processes the model folders found in models\_other
        $installedM = @(Get-InstalledModels $rootFull)                 # v2026.12.0002: R5
        $otherM = @(Get-OtherModels -RootDir $rootFull)                # v2026.12.0002: R5
        if (Test-ModelInstalled -RootDir $rootFull -Id $NemoId) { # v2026.12.0005: NemoChonk has no trunk view, it is listed here
            $nemoPort = 0; $nemoTag0 = ''
            $prev = Get-NemoConfig $rootFull
            if ($prev -and $prev.PSObject.Properties['port']) { $nemoPort = [int]$prev.port }
            try { $nemoTag0 = [string](@((Get-Content -LiteralPath (Join-Path $rootFull 'Strata-data\tray\tray.json') -Raw -Encoding UTF8 | ConvertFrom-Json).models) | Where-Object { $_.id -eq $NemoId } | Select-Object -First 1).tag } catch { }
            $installedM += [pscustomobject]@{ No = 0; Title = $NemoTitle; Id = $NemoId; Tag = $nemoTag0; Port = $nemoPort; Size = '0 GB'; Local = $true }
        }
        if (Test-ModelInstalled -RootDir $rootFull -Id $GlimmerId) { # v2026.12.0007
            $gliPort = 0; $gliTag0 = ''
            $prevG = Get-GlimmerConfig $rootFull
            if ($prevG -and $prevG.PSObject.Properties['port']) { $gliPort = [int]$prevG.port }
            try { $gliTag0 = [string](@((Get-Content -LiteralPath (Join-Path $rootFull 'Strata-data\tray\tray.json') -Raw -Encoding UTF8 | ConvertFrom-Json).models) | Where-Object { $_.id -eq $GlimmerId } | Select-Object -First 1).tag } catch { }
            $installedM += [pscustomobject]@{ No = 0; Title = $GlimmerTitle; Id = $GlimmerId; Tag = $gliTag0; Port = $gliPort; Size = '0 GB'; Local = $true }
        }
        if (Test-ModelInstalled -RootDir $rootFull -Id $DsId) { # v2026.12.0009
            $dsPort = 0; $dsTag0 = ''
            $prevD = Get-DeepSeekConfig $rootFull
            if ($prevD -and $prevD.PSObject.Properties['port']) { $dsPort = [int]$prevD.port }
            try { $dsTag0 = [string](@((Get-Content -LiteralPath (Join-Path $rootFull 'Strata-data\tray\tray.json') -Raw -Encoding UTF8 | ConvertFrom-Json).models) | Where-Object { $_.id -eq $DsId } | Select-Object -First 1).tag } catch { }
            $installedM += [pscustomobject]@{ No = 0; Title = $DsTitle; Id = $DsId; Tag = $dsTag0; Port = $dsPort; Size = '0 GB'; Local = $true }
        }
        $wanted = @($installedM + $otherM | Sort-Object Id -Unique)    # v2026.12.0002: R5 (Get-OtherModels skips installed folders, so no duplicates)
        if ($wanted.Count -eq 0) { throw "Update: no installed models were found under $rootFull\Strata-data\models." }
        # v2026.12.0002: the database date for the tray menu, from the downloaded list or the update check
        if (-not $dbDate) {
            $dbRaw2 = Get-RemoteText -Url $modelDbUrl
            if ($dbRaw2 -and $dbRaw2 -match 'Latest Update\s*=\s*(\d{4}-\d{2}-\d{2})') { $dbDate = $Matches[1] }
        }
        # menu tags: models keep the tag saved in tray.json; older installs get their database
        # number, and models outside the list the first free letter (A, B, C ...)
        $dbNoMap = @{}
        $dbSiteMap = @{} # v2026.12.0002: id -> the Hugging Face page from the database (update mode: the installed models carry no links of their own)
        try { foreach ($dm in @(Get-ModelDatabase -Url $modelDbUrl)) { $dbNoMap[$dm.Id] = [int]$dm.No; if ($dm.PSObject.Properties['Site'] -and [string]$dm.Site) { $dbSiteMap[$dm.Id] = [string]$dm.Site } } } catch { }
        $usedTags = @()
        try {
            $prevTray = Get-Content -LiteralPath (Join-Path $rootFull 'Strata-data\tray\tray.json') -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($pt in @($prevTray.models)) { if ($pt -and $pt.tag) { $usedTags += [string]$pt.tag } }
        } catch { }
        foreach ($w in $wanted) {
            if ([string]$w.Tag) { continue }
            $tag = ''
            if ($dbNoMap.ContainsKey($w.Id)) { $tag = [string]$dbNoMap[$w.Id] }
            else {
                for ($li = 0; $li -lt 52; $li++) {
                    $cand = if ($li -lt 26) { [string][char](65 + $li) } else { 'A' + [string][char](65 + $li - 26) }
                    if ($usedTags -notcontains $cand) { $tag = $cand; break }
                }
                if (-not $tag) { $tag = 'Z9' }
            }
            $usedTags += $tag
            $w | Add-Member -NotePropertyName Tag -NotePropertyValue $tag -Force
        }
        $models = $wanted
        Write-Host ' Update mode: these installed models are set up again (models are kept):' -ForegroundColor Yellow
        Write-Host ''
        foreach ($w in $wanted) { Write-Status pass 'Model' $w.Title }
        $oldPort = @($wanted | Where-Object { $_.Port -gt 0 } | ForEach-Object { $_.Port })
        if ($oldPort.Count -gt 0 -and -not $script:BoundParams.ContainsKey('Port')) { $Port = $oldPort[0] }
    } else {
        Write-StatusParts info @(@{ T = 'Downloading the model database...'; C = 'Gray' })
        $dbRaw = Get-RemoteText -Url $modelDbUrl # v2026.12.0002: keep the raw text for the database date
        if ($dbRaw -and $dbRaw -match 'Latest Update\s*=\s*(\d{4}-\d{2}-\d{2})') { $dbDate = $Matches[1] } # v2026.12.0002
        $models = if ($dbRaw) { Get-ModelDatabase -Url $modelDbUrl } else { $null }
        if (-not $models -or $models.Count -eq 0) {
            Write-Status warn 'Database' 'Could not be downloaded - using the built-in default models'
            $models = Get-BuiltInModelDatabase
        } else {
            Write-StatusParts pass @(
                @{ T = 'The model database ('; C = 'Gray' }, @{ T = 'gguf-llms-latest.md'; C = 'Magenta' },
                @{ T = (') has {0} model(s).' -f $models.Count); C = 'Gray' })
        }
        Write-Host ''

        # -Model may also be a Hugging Face URL: install it as a custom model, exactly like a database entry
        if ($Model -match '^\s*https://huggingface\.co/') {
            $custom = Resolve-CustomModel -Url $Model
            Write-StatusParts pass @(@{ T = 'Custom model: '; C = 'Gray' }, @{ T = $custom.Id; C = 'Magenta' })
            $models = @($custom) + @($models | Where-Object { $_.Id -ne $custom.Id })
            $Model = $custom.Id
        }

        # id -> list-number map for the tray menu tags (models kept from earlier runs get tagged the same way)
        $dbNoMap = @{}
        foreach ($dm in @($models)) { if ([int]$dm.No -gt 0) { $dbNoMap[[string]$dm.Id] = [string][int]$dm.No } }
        # v2026.12.0002: id -> the Hugging Face page from the Model column, for the tray [MODEL] click
        $dbSiteMap = @{}
        foreach ($dm in @($models)) { if ($dm.PSObject.Properties['Site'] -and [string]$dm.Site) { $dbSiteMap[[string]$dm.Id] = [string]$dm.Site } }

        $wanted = @(Resolve-ModelSelection -Models $models -Selector $Model -FreeGb $(if ($null -ne $freeGb) { [double]$freeGb } else { -1 }) -Drive $drive)
    }

    # the installation folder was asked on screen 2/7 (INSTALLATION PATH); make sure $rootFull
    # matches it even when -Root was passed on the command line
    if ($script:AnsweredRoot -and ($script:AnsweredRoot -ne $rootFull)) {
        $rootFull = [string]$script:AnsweredRoot
        $drive = Split-Path $rootFull -Qualifier
        try { $freeGb = [math]::Round((Get-PSDrive -Name $drive.TrimEnd(':')).Free / 1GB) } catch { }
    }

    $dataDir   = Join-Path $rootFull 'Strata-data'
    $modelsDir = Join-Path $dataDir 'models'
    $packsDir  = Join-Path $dataDir 'packs'
    $sharedDir = Join-Path $modelsDir '_shared'
    $filesDir  = Join-Path $dataDir 'files'

    # v2026.12.0002: offer to delete abandoned download leftovers (.part files take up space)
    if (-not $Auto -and -not $Quiet -and -not $Update) {
        $parts = @(Get-ChildItem -LiteralPath $sharedDir -Filter '*.part' -File -ErrorAction SilentlyContinue)
        if ($parts.Count -gt 0) {
            $psum = [math]::Round((($parts | Measure-Object -Property Length -Sum).Sum) / 1GB, 1)
            Write-Status warn 'Cleanup' ('{0} unfinished download(s) in the shared folder ({1} GB)' -f $parts.Count, $psum)
            $ans = ([string](Read-Host '  Delete them? Downloads resume either way (Y/N)')).Trim().ToUpper()
            if ($ans -eq 'Y') { foreach ($pt in $parts) { Remove-Item -LiteralPath $pt.FullName -Force; Write-Status pass 'Cleanup' ('Deleted ' + $pt.Name) } }
        }
    }

    # space needed for the chosen models (the chooser already re-asks when it does not fit; this also covers -Model, -Auto and -Update)
    $sizeSum = ($wanted | ForEach-Object { ConvertTo-Gb $_.Size } | Measure-Object -Sum).Sum # v2026.12.0002: invariant parser, unit aware
    $needGb = if ($Update) { 5 } elseif ($script:SkipModels -or $script:Reinstall) { 18 } else { 18 + $sizeSum }   # update: only a new build folder
    $diskPath = if ($customFolder) { '' } else { $rootFull.TrimEnd('\') + '\  ' }
    if ($null -ne $freeGb) {
        Write-Host ''
        if ($freeGb -lt $needGb) {
            Write-StatusParts warn @(@{ T = $diskPath; C = 'White' }, @{ T = ('Needs ~{0:N0} GB, only {1} GB free on {2}' -f $needGb, $freeGb, $drive); C = 'Yellow' })
            if (-not $Force -and -not $Auto) { throw 'Not enough free disk space. Free some space, choose fewer models, or use -Force.' }
        } else {
            Write-StatusParts pass @(@{ T = $diskPath; C = 'White' }, @{ T = ('Needs ~{0:N0} GB, {1} GB free on {2}' -f $needGb, $freeGb, $drive); C = 'Gray' })
        }
    }

    # the 5 s pause keeps the summary (e.g. the [R] reinstall list) readable; -Yes and -Update have no prompt to read
    if ($script:Reinstall -or $Yes -or $Update) { Wait-Screen }

    # v2026.12.0005: NemoChonk (v2026.12.0007: Glimmer, v2026.12.0009: DeepSeek) have their own engines; taken out of the Qwen4 list here
    $nemoSel = @($wanted | Where-Object { $_.Id -match '^(?i)nemochonk' })
    $gliSel = @($wanted | Where-Object { $_.Id -match '^(?i)muse-glimmer' })
    $dsSel = @($wanted | Where-Object { $_.Id -match '^(?i)deepseek-v4' })
    if ($nemoSel.Count -gt 0 -or $gliSel.Count -gt 0 -or $dsSel.Count -gt 0) {
        $wanted = @($wanted | Where-Object { $_.Id -notmatch '^(?i)(nemochonk|muse-glimmer|deepseek-v4)' })
        if ($script:GpuBackend -ne 'cuda') {
            Write-Status warn 'Models' 'NemoChonk, Muse Glimmer and DeepSeek are NVIDIA (CUDA) only - skipped on this PC'
            $nemoSel = @(); $gliSel = @(); $dsSel = @()
            if ($wanted.Count -eq 0) { throw 'NemoChonk, Muse Glimmer and DeepSeek are implemented for NVIDIA (CUDA) only.' }
        }
    }
    $sideOnly = (($nemoSel.Count + $gliSel.Count + $dsSel.Count) -gt 0 -and $wanted.Count -eq 0)
    $sideNames = @($(if ($nemoSel.Count) { 'NemoChonk' }), $(if ($gliSel.Count) { 'Muse Glimmer' }), $(if ($dsSel.Count) { 'DeepSeek' })) -join ' + '

    # =========================================================
    Show-ScreenTitle '4' '7' 'STRATA VERSION AND CONTEXT WINDOW'
    # =========================================================

    if ($sideOnly -and -not $Update) {
        $sideTags = @($(if ($nemoSel.Count) { '{0} (NemoChonk)' -f $NemoStrataTag }), $(if ($gliSel.Count) { '{0} (Muse Glimmer)' -f $GlimmerStrataTag }), $(if ($dsSel.Count) { '{0} (DeepSeek)' -f $DsStrataTag })) | Where-Object { $_ }
        Write-Status pass 'Strata' ($sideTags -join ', ')
    }
    else { Select-StrataVersion -RootDir $rootFull -GpuBackend $script:GpuBackend } # v2026.12.0004
    Write-Host ''

    # -Context on the command line, or the answer to the question below, applies to ALL installed models
    $contextForAll = $script:BoundParams.ContainsKey('Context')
    if ($script:SkipModels) {
        Write-Status pass 'Context' 'Not set now: it is asked when models are installed'
        Write-Host ''
    } elseif (-not $contextForAll -and -not $Update -and -not $Yes -and -not $Auto) {
        $currentContext = Get-CurrentContext $rootFull
        $Context = Select-ContextSize $(if ($currentContext -gt 0) { $currentContext } else { 131072 })
        # v2026.12.0002: warn about very large contexts on small-RAM PCs
        if ($Context -gt 786432) {
            try {
                $ramChk = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
                if ($ramChk -lt 48) { Write-Status warn 'Context' ('{0} tokens on a {1} GB PC: Windows will swap to disk and the model gets much slower' -f (Format-TokenCount $Context), $ramChk) }
            } catch { }
        }
        $contextForAll = $true
        Write-Host ''
    } else {
        $contextText = if ($contextForAll) { '{0} tokens, for all installed models' -f $Context }
                       elseif ($Update) { 'kept from the existing run configs' }
                       else { '{0} tokens (default, or the value of the model database)' -f $Context }
        Write-Status pass 'Context' $contextText
        Write-Host ''
    }

    Write-Host ''
    Write-Host ' READY FOR INSTALLATION' -ForegroundColor Cyan
    Write-Host (' ' + ('=' * 51)) -ForegroundColor Cyan
    Write-Host ''
    if ($script:SkipModels) {
        Write-Wrapped ('Plan: build Strata for AVX + {0}, without models (add them later by running the installer again).' -f $(if ($script:GpuBackend -eq 'hip') { 'AMD HIP' } else { 'CUDA' })) 2 'White'
    } elseif ($sideOnly) {
        Write-Wrapped ('Plan: compile the engine for this PC and set up: {0}.' -f $sideNames) 2 'White'
    } else {
        Write-Wrapped ('Plan: build Strata for AVX + {0}, then set up: {1} model(s).' -f $(if ($script:GpuBackend -eq 'hip') { 'AMD HIP' } else { 'CUDA' }), @($wanted).Count) 2 'White'
    }
    if (-not $Yes -and -not $Auto -and -not $Update) {
        Write-Host ''
        Write-Host '  [ENTER]  - press to Start' -ForegroundColor Green
        Write-Host '  [Ctrl+C] - press to Cancel' -ForegroundColor Yellow
        [void][Console]::ReadLine()
    }

    if ($Yes -or $Update) { Wait-Screen }

  } # end of: if (-not $side)

    # =========================================================
    Show-ScreenTitle '5' '7' 'TOOLS (MISSING ONES ARE INSTALLED)'
    # =========================================================

    Update-SessionPath

    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Write-Status warn 'winget' 'not found - missing tools cannot be installed automatically' }
    else { Write-Status pass 'winget' ((& winget --version) -join ' ') }

    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Install-WithWinget -Id 'Git.Git' -Name 'Git' }
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git was installed but is not on PATH yet. Close this window and run the script again.' }
    Write-Status pass 'Git' ((& git --version) -replace '^git version ', '')

    $python = Find-Python $PythonVersion
    if (-not $python) { Install-WithWinget -Id "Python.Python.$PythonVersion" -Name "Python $PythonVersion" -Extra @('--scope', 'user'); $python = Find-Python $PythonVersion }
    if (-not $python) { throw "Python $PythonVersion was installed but is not found yet. Close this window and run the script again." }
    Write-Status pass 'Python' ((& $python --version) -replace '^Python ', '' | ForEach-Object { "$_ ($python)" })

    $vs = Find-VisualStudio
    if (-not $vs) {
        Install-WithWinget -Id 'Microsoft.VisualStudio.2022.BuildTools' -Name 'Visual Studio 2022 Build Tools' `
            -Extra @('--override', '--wait --passive --norestart --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.CMake.Project --includeRecommended')
        $vs = Find-VisualStudio
    }
    if (-not $vs) { throw 'Visual Studio 2022 Build Tools with the C++ tools were not found after the installation. Restart the PC and run this script again.' }
    $cmakeExe = Join-Path $vs 'Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
    $ninjaExe = Join-Path $vs 'Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe'
    if (-not ((Test-Path -LiteralPath $cmakeExe) -and (Test-Path -LiteralPath $ninjaExe))) {
        Write-Status info 'CMake/Ninja' 'Adding the CMake component to Visual Studio ...'
        $setup = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\setup.exe'
        Start-Process -FilePath $setup -ArgumentList @('modify', '--installPath', "`"$vs`"", '--add', 'Microsoft.VisualStudio.Component.VC.CMake.Project', '--passive', '--norestart', '--wait') -Wait
    }
    if (-not ((Test-Path -LiteralPath $cmakeExe) -and (Test-Path -LiteralPath $ninjaExe))) { throw 'CMake or Ninja is missing from Visual Studio Build Tools.' }
    Write-Status pass 'VS Build Tools' ('{0} ({1})' -f (Get-VsVersion $vs), $vs)
    Write-Status pass 'CMake / Ninja' 'Bundled with Visual Studio Build Tools'

    # v2026.12.0003: the AMD path needs no CUDA toolkit; ROCm comes with the engine build (screen 6/7)
    $cuda = $null; $cudaLabel = ''
    if ($script:GpuBackend -eq 'hip') {
        Write-Status pass 'AMD HIP' ('{0}: ROCm is installed with the engine build (AMD TheRock Python wheels); no CUDA toolkit needed' -f $script:HipArch)
    } else {
        $cudaList = @(Find-Cuda)
        if ($script:LegacyGpu) { # v2026.12.0002: Pascal/Volta - CUDA 13 dropped sm_60/sm_70, so the engine must be built with CUDA 12.x
            Write-Status warn 'GPU' 'Legacy GPU: a CUDA 12.x toolkit is required for this card (CUDA 13 cannot build sm_60/sm_70)'
            if ($CudaVersion -eq 'latest') {
                $cuda12 = @($cudaList | Where-Object { $_.Version.Major -eq 12 } | Sort-Object Version)
                if ($cuda12.Count -eq 0) {
                    throw ('No CUDA 12.x toolkit is installed and this PC has a legacy GPU (Pascal/Volta). CUDA 13 cannot build these cards and winget only offers CUDA 13: install a CUDA 12.x toolkit by hand (https://developer.nvidia.com/cuda-toolkit-archive, e.g. 12.9) and run this script again.')
                }
                $cuda = $cuda12 | Select-Object -Last 1
            } else {
                $cv = [version]($CudaVersion -replace '[^0-9.]', '')
                if ($cv.Major -ne 12) { throw ("-CudaVersion $CudaVersion cannot build a legacy GPU (Pascal/Volta): CUDA 13 dropped sm_60/sm_70, use a CUDA 12.x version such as 12.9.") } # v2026.12.0002
                $cuda = $cudaList | Where-Object { $_.Version -eq $cv } | Select-Object -First 1
                if (-not $cuda) { throw "CUDA Toolkit $CudaVersion is not installed. Install it from https://developer.nvidia.com/cuda-toolkit-archive." } # v2026.12.0002
            }
        } elseif ($CudaVersion -eq 'latest') {
            if ($cudaList.Count -eq 0) { Install-WithWinget -Id 'Nvidia.CUDA' -Name 'CUDA Toolkit (newest)'; $cudaList = @(Find-Cuda) }
            $cuda = $cudaList | Select-Object -Last 1
        } else {
            $cuda = $cudaList | Where-Object { $_.Version -eq [version]$CudaVersion } | Select-Object -First 1
            if (-not $cuda) { throw "CUDA Toolkit $CudaVersion is not installed. Install it from https://developer.nvidia.com/cuda-toolkit-archive or use -CudaVersion latest." }
        }
        if (-not $cuda) { throw 'The CUDA Toolkit was not found after the installation. Restart the PC and run this script again.' }
        $cudaLabel = $cuda.Version.ToString()
        Write-Status pass 'CUDA Toolkit' ('{0} ({1})' -f $cudaLabel, $cuda.Path)
        if ($driverCuda -and $cuda.Version -gt $driverCuda) {
            Write-Status warn 'Driver' ('Driver {0} supports CUDA up to {1}, the toolkit is {2}: update the NVIDIA driver if the engine fails to start' -f $driver, $driverCuda, $cudaLabel)
        }
        if ($script:LegacyGpu -and $driverCuda -and $driverCuda -lt [version]'12.0') { # v2026.12.0002: the CUDA 12.x engine needs a driver of the CUDA 12 era
            Write-Status warn 'Driver' ('Driver {0} predates CUDA 12: the CUDA 12.x engine needs a newer driver (Pascal/Volta are supported up to driver branch R580, the last one for these cards)' -f $driver)
        }
    }

    # web and files tools (MCP servers for the chat): Node.js for the files server, uv for the web (page fetch) server
    $npxExe = $null; $uvxExe = $null
    if (-not $NoWebFiles) {
        if (-not (Get-Command npx.cmd -ErrorAction SilentlyContinue)) {
            try { Install-WithWinget -Id 'OpenJS.NodeJS.LTS' -Name 'Node.js LTS' } catch { Write-Status warn 'Node.js' $_.Exception.Message }
        }
        $c = Get-Command npx.cmd -ErrorAction SilentlyContinue
        if ($c) { $npxExe = $c.Source; Write-Status pass 'Node.js' ((& node --version) -replace '^v', '') } else { Write-Status warn 'Node.js' 'Not available: the Files tool is left out' }
        if (-not (Get-Command uvx.exe -ErrorAction SilentlyContinue)) {
            try { Install-WithWinget -Id 'astral-sh.uv' -Name 'uv' } catch { Write-Status warn 'uv' $_.Exception.Message }
        }
        $c = Get-Command uvx.exe -ErrorAction SilentlyContinue
        if ($c) { $uvxExe = $c.Source; Write-Status pass 'uv' ((& uv --version) -replace '^uv ', '') } else { Write-Status warn 'uv' 'Not available: the Web tool is left out' }
    }

    Wait-Screen

    $sideArgs = @{ RootDir = $rootFull; Python = $python; VsPath = $vs; Cuda = $cuda; GpuArch = $gpuArch; GpuName = $gpuName; GpuMemGb = $gpuMemGb; RamGb = $ramGb; NpxExe = $npxExe; UvxExe = $uvxExe }
    if ($sideOnly) {
        $sideRelease = ''
        if ($Update) {
            $sideRelease = (Resolve-StrataTag).Tag
            Save-InstallerSettings -RootDir $rootFull -Mode $script:StrataMode -Version $script:StrataPin
        }
        Install-SideEngines -Nemo ($nemoSel.Count -gt 0) -Glimmer ($gliSel.Count -gt 0) -DeepSeek ($dsSel.Count -gt 0) -Common $sideArgs -Release $sideRelease -Fatal $true
        $tr = $null
        if ($makeFilesLnk -and -not $NoShortcuts) { # v2026.12.0005: the shared files shortcut asked for on screen 2/7
            try {
                $lnkF = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Strata AVX Files.lnk'))
                $lnkF.TargetPath = Join-Path $rootFull 'Strata-data\files'
                $lnkF.Save()
            } catch { Write-Status warn 'Shortcut' ('Strata AVX Files: ' + $_.Exception.Message) }
        }
        Update-NemoShortcutName
        if (-not $NoTray) {
            $dataDir = Join-Path $rootFull 'Strata-data'
            $script:IconDir = Join-Path $dataDir 'icons'
            $bench = Install-BenchmarkScript (Join-Path $dataDir 'files')
            if (-not $dbDate) {
                $dbRaw3 = Get-RemoteText -Url $modelDbUrl
                if ($dbRaw3 -and $dbRaw3 -match 'Latest Update\s*=\s*(\d{4}-\d{2}-\d{2})') { $dbDate = $Matches[1] }
            }
            $entries = @()
            foreach ($id in @($NemoId, $GlimmerId, $DsId)) {
                $done = if ($id -eq $NemoId) { $script:NemoResult } elseif ($id -eq $GlimmerId) { $script:GlimmerResult } else { $script:DsResult }
                if (-not $done) { continue }
                $menuTag = ''
                if ($dbNoMap.ContainsKey($id)) { $menuTag = [string]$dbNoMap[$id] }
                else { try { $hit = @(Get-ModelDatabase -Url $modelDbUrl) | Where-Object { $_.Id -eq $id } | Select-Object -First 1; if ($hit) { $menuTag = [string]$hit.No } } catch { } }
                $entries += $(if ($id -eq $NemoId) { New-NemoTrayEntry $menuTag $bench.Path } elseif ($id -eq $GlimmerId) { New-GlimmerTrayEntry $menuTag $bench.Path } else { New-DeepSeekTrayEntry $menuTag $bench.Path })
            }
            $main = if ($script:NemoResult) { $script:NemoResult } elseif ($script:GlimmerResult) { $script:GlimmerResult } else { $script:DsResult }
            $trayDir = Join-Path $dataDir 'tray'
            # an existing menu keeps its Strata and engine versions (they describe the Qwen4 build)
            $fresh = -not (Test-Path -LiteralPath (Join-Path $trayDir 'tray.json'))
            try {
                $tr = Install-StrataTray -TrayDir $trayDir -IconPath (Get-IconFile 'strata') -Entries $entries `
                    -StrataTag $(if ($fresh -or $Update) { $main.Tag } else { '' }) -EngineVersion $(if ($fresh -or $Update) { [regex]::Match([string]$main.Engine, '\d+(?:\.\d+)+').Value } else { '' }) `
                    -HfIcon (Get-IconFile 'hugging-face') -DbNoMap @{} -NewBuildDir '' -BenchVersion $bench.Version
                if ($tr.Started) { Write-Status pass 'Tray' 'Notification-area menu started' }
                else { Write-Status warn 'Tray' 'The menu did not start; open "Strata AVX Tray" from the Start menu' }
            } catch { Write-Status warn 'Tray' ('Not set up: {0}' -f $_.Exception.Message) }
        }
        if ($Update -and -not $Auto -and ($NoTray -or $tr)) { Remove-OldBuildFolders -RootDir $rootFull -CurrentDir '' -NemoDir $(if ($script:NemoResult) { $script:NemoResult.BuildDir } else { '' }) -GliDir $(if ($script:GlimmerResult) { $script:GlimmerResult.BuildDir } else { '' }) -DsDir $(if ($script:DsResult) { $script:DsResult.BuildDir } else { '' }) }
        if (-not $Auto) {
            Write-Host "`n Press any key to continue..." -ForegroundColor Gray
            $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
        }
        Show-FinalCredits
        exit 0
    }

    # =========================================================
    Show-ScreenTitle '6' '7' 'STRATA SOURCES, ENGINE AND ENVIRONMENT'
    # =========================================================

    $release = Resolve-StrataTag
    $tags = @($release.Tags); $tag = $release.Tag; $tagNote = $release.Note
    Save-InstallerSettings -RootDir $rootFull -Mode $script:StrataMode -Version $script:StrataPin
    $verLabel = $tag.TrimStart('v')
    $buildSuffix = $(if ($script:GpuBackend -eq 'hip') { 'hip-' + $script:HipArch } else { 'cuda-' + $cudaLabel }) # v2026.12.0003
    $dir = Join-Path $rootFull ('Strata-{0}-avx-{1}' -f $verLabel, $buildSuffix)
    $terminal = Join-Path $dir 'terminal'
    $logDir = Join-Path $dir 'install-logs'
    Write-Status pass 'Release' "Strata $tag ($tagNote)"
    if ($script:StrataMode -eq 'latest' -and -not $script:PerfShown) { # v2026.12.0004: checked here when the release list was not readable on screen 4/7
        $perfRowsNow = @($script:PerfRows)
        Show-PerfLine -Status (Get-PerfStatus -Rows $perfRowsNow -Version $verLabel -GpuBackend $script:GpuBackend) -DbAvailable ($perfRowsNow.Count -gt 0)
        $script:PerfShown = $true
    }
    Test-StrataVersionSupport -Version $verLabel # v2026.12.0002: R8 warn about the GSQ-RCO IQ3_XXS requirement
    Write-Status pass 'Folder' $dir

    if (-not (Test-Path -LiteralPath (Join-Path $dir 'engine\CMakeLists.txt'))) {
        if (Test-Path -LiteralPath $dir) { throw "$dir exists but holds no Strata sources. Move or delete it and run the script again." }
        Write-Status info 'Download' ('Cloning {0} ...' -f $tag)
        $cloneLog = Join-Path $env:TEMP 'strata-avx-clone.log'
        $cloneHandler = {
            param($line)
            $t = $line.Trim()
            if (-not $t) { return }
            $tag = ''; $text = $t; $final = $false
            if ($t -match '^Cloning into (.*)$') { $tag = 'Cloning into'; $text = $Matches[1]; $final = $true }
            elseif ($t -match '^(?i)(warning|fatal|error):\s*(.*)$') { $tag = (Get-Culture).TextInfo.ToTitleCase($Matches[1].ToLower()); $text = $Matches[2]; $final = $true }
            elseif ($t -match '^remote:\s*(.*)$') { $tag = 'Remote'; $text = $Matches[1]; $final = ($text -match 'done\.$' -or $text -match '^Total ') }
            elseif ($t -match '^([A-Z][A-Za-z ]+?):\s+(.*)$') { $tag = $Matches[1]; $text = $Matches[2]; $final = ($text -match 'done\.$') }
            else { $tag = 'Git'; $final = $true }
            if ($final) { Write-ToolLine $tag $text } else { Show-Live $text $tag }
        }
        Invoke-Streaming -CommandLine ('git -c advice.detachedHead=false clone --depth 1 --progress --branch "{0}" "{1}" "{2}"' -f $tag, $StrataRepo, $dir) -LogFile $cloneLog -OnLine $cloneHandler
        Clear-Live
        if ($script:LastExit -ne 0) {
            Write-Status fail 'Download' ('Git clone failed (exit code {0}); log: {1}' -f $script:LastExit, $cloneLog)
            throw 'git clone failed.'
        }
    }
    Write-Status pass 'Sources' 'Ready'
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $script:StepLogDir = $logDir

    # v2026.12.0003: AMD path - ROCm into a shared venv (Strata-data\rocm-win-<gfx>), versions read from the cloned build_windows.bat
    $rocmRoot = ''; $rocmVer = ''
    if ($script:GpuBackend -eq 'hip') {
        $hipCml = Join-Path $dir 'engine\cmake\hip_backend.cmake'
        if (-not (Test-Path -LiteralPath $hipCml)) { throw ('Strata {0} has no Windows HIP backend (engine\cmake\hip_backend.cmake is missing): the AMD path needs a newer Strata release.' -f $tag) }
        if ((Get-Content -LiteralPath $hipCml -Raw) -notmatch [regex]::Escape($script:HipArch)) {
            throw ('Strata {0} does not list {1} in engine\cmake\hip_backend.cmake: its CMake would refuse this GPU.' -f $tag, $script:HipArch)
        }
        $rocmVer = '10.2.0a20260930'
        $rocmIndex = 'https://nightly.repo.amd.com/rocm/whl-next/'
        $hipBat = Join-Path $dir 'terminal\tools\hip\build_windows.bat'
        if (Test-Path -LiteralPath $hipBat) {
            $hipBatText = Get-Content -LiteralPath $hipBat -Raw
            if ($hipBatText -match 'if not defined STRATA_ROCM_VERSION set "STRATA_ROCM_VERSION=([^"]+)"') { $rocmVer = $Matches[1] }
            if ($hipBatText -match 'if not defined STRATA_ROCM_INDEX set "STRATA_ROCM_INDEX=([^"]+)"') { $rocmIndex = $Matches[1] }
        } else { Write-Status warn 'ROCm' 'terminal\tools\hip\build_windows.bat not found in the sources: using the built-in ROCm version and index' }
        if ($rocmVer -notmatch '^[0-9A-Za-z.+-]+$' -or $rocmIndex -notmatch '^https://[^\s"]+$') { throw 'The ROCm version or index read from build_windows.bat looks invalid.' }
        $rocmVenv = Join-Path $rootFull ('Strata-data\rocm-win-' + $script:HipArch)
        $rocmRoot = [string]@(Install-RocmWheels -Python $python -VenvDir $rocmVenv -Arch $script:HipArch -Version $rocmVer -Index $rocmIndex -LogDir $logDir)[-1]
    }

    # ---- engine
    $buildDir = Join-Path $dir 'build-q4lite'
    $strataExe = Join-Path $buildDir 'strata.exe'
    $infoFile = Join-Path $dir 'avx-build.json'
    $current = $false
    $isHip = ($script:GpuBackend -eq 'hip')
    $backendKey = $(if ($isHip) { 'hip' } else { 'cuda' })
    $archKey = $(if ($isHip) { $script:HipArch } else { [string]$gpuArch })
    if ((Test-Path -LiteralPath $strataExe) -and (Test-Path -LiteralPath $infoFile) -and -not $Rebuild) {
        try {
            $info = Get-Content -LiteralPath $infoFile -Raw | ConvertFrom-Json
            $infoBackend = $(if ($info.backend) { [string]$info.backend } else { 'cuda' })
            if ($info.tag -eq $tag -and $infoBackend -eq $backendKey -and [string]$info.arch -eq $archKey) {
                if ($isHip) { if ($info.rocm -eq $rocmVer) { $current = $true } }
                elseif ($info.cuda -eq $cudaLabel) { $current = $true }
            }
        } catch { }
    }
    if (-not $isHip) {
        $env:CUDA_PATH = $cuda.Path
        $env:Path = (Join-Path $cuda.Path 'bin') + ';' + (Join-Path $cuda.Path 'bin\x64') + ';' + $env:Path
    } else { $env:Path = (Join-Path $rocmRoot 'bin') + ';' + $env:Path } # v2026.12.0003: the ROCm DLLs, so that strata.exe --version can start
    $vcvars = Join-Path $vs 'VC\Auxiliary\Build\vcvars64.bat'
    $jobs = $Jobs
    if ($jobs -le 0) { $jobs = [math]::Max(2, [math]::Min(12, [Environment]::ProcessorCount)) }
    if ($current) {
        Write-Status pass 'Engine' ('Already built for this Strata release, {0} and GPU (use -Rebuild to compile again)' -f $(if ($isHip) { 'ROCm' } else { 'CUDA' }))
    } else {
        if (Test-Path -LiteralPath $buildDir) { Remove-Item -LiteralPath $buildDir -Recurse -Force }
        if ($isHip) {
            # v2026.12.0003: the HIP engine, configured as terminal\tools\hip\build_windows.bat and setup.py of Strata do it, with
            # STRATA_ISA_FLOOR=avx instead of STRATA_PORTABLE (the two exclude each other) so that it runs on a CPU without AVX2
            Write-Status info 'Compile' ('Configuring (AMD GPU architecture {0}, ROCm {1}) ...' -f $script:HipArch, $rocmVer)
            $rocmF = $rocmRoot.Replace('\', '/')
            $bitcode = $rocmF + '/lib/llvm/amdgcn/bitcode'
            $hipCfg = ('cmake -S engine -B build-q4lite -G Ninja -DCMAKE_BUILD_TYPE=Release -DSTRATA_ENABLE_HIP=ON -DSTRATA_ENABLE_CUDA=OFF -DSTRATA_NATIVE_EXPERTS=ON -DSTRATA_Q6K_EXPERTS=ON -DSTRATA_BUILD_TESTS=OFF "-DCMAKE_HIP_ARCHITECTURES={0}" -DSTRATA_GEOMETRY=q4_lite -DSTRATA_ISA_FLOOR=avx "-DCMAKE_C_COMPILER={1}/lib/llvm/bin/clang.exe" "-DCMAKE_CXX_COMPILER={1}/lib/llvm/bin/clang++.exe" "-DCMAKE_HIP_COMPILER={1}/lib/llvm/bin/clang++.exe" "-DCMAKE_HIP_COMPILER_ROCM_ROOT={1}" "-DCMAKE_PREFIX_PATH={1}" "-DCMAKE_HIP_FLAGS=--rocm-path={1} --rocm-device-lib-path={2}"' -f $script:HipArch, $rocmF, $bitcode)
            $hipCfgCmd = Join-Path $logDir 'hip-configure.cmd'
            New-HipBuildCmd -Path $hipCfgCmd -Vcvars $vcvars -RocmRoot $rocmRoot -WorkDir $dir -Command ($hipCfg + ' || exit /b 1')
            [void](Invoke-Tool -What 'configure' -CommandLine ('call "{0}"' -f $hipCfgCmd) -LogFile (Join-Path $logDir 'cmake-configure.log'))
            Write-Status pass 'Configure' 'Done'
            Write-Status info 'Compile' ('Building with {0} parallel jobs (several minutes: the HIP kernels are compiled with the ROCm clang)' -f $jobs)
            $hipBuildCmd = Join-Path $logDir 'hip-build.cmd'
            New-HipBuildCmd -Path $hipBuildCmd -Vcvars $vcvars -RocmRoot $rocmRoot -WorkDir $dir -Command ('cmake --build build-q4lite --target strata strata-device -j {0} || exit /b 1' -f $jobs)
            $span = Invoke-Tool -What 'compile' -CommandLine ('call "{0}"' -f $hipBuildCmd) -LogFile (Join-Path $logDir 'cmake-build.log')
        } else {
            if ($script:LegacyGpu) { Write-Status info 'Legacy' ('Pascal/Volta: the engine is built for sm_{0} with -DSTRATA_EXPERIMENTAL_SM60=ON (community-tested upstream path) and the CUDA 12.x toolkit' -f $gpuArch) } # v2026.12.0002
            Write-Status info 'Compile' ('Configuring (GPU architecture sm_{0}) ...' -f $gpuArch)
            # v2026.12.0002: the legacy GPU needs the experimental SM60 flag; without it the configure refuses an arch below 75
            $sm60Flag = $(if ($gpuArch -lt 75) { ' -DSTRATA_EXPERIMENTAL_SM60=ON' } else { '' })
            $cfgCmd = ('call "{0}" >nul && cd /d "{1}" && cmake -S engine -B build-q4lite -G Ninja -DCMAKE_BUILD_TYPE=Release -DSTRATA_ENABLE_CUDA=ON -DSTRATA_NATIVE_EXPERTS=ON -DSTRATA_Q6K_EXPERTS=ON -DSTRATA_BUILD_TESTS=OFF -DCMAKE_CUDA_ARCHITECTURES={2} -DSTRATA_GEOMETRY=q4_lite -DSTRATA_ISA_FLOOR=avx{3}' -f $vcvars, $dir, $gpuArch, $sm60Flag)
            [void](Invoke-Tool -What 'configure' -CommandLine $cfgCmd -LogFile (Join-Path $logDir 'cmake-configure.log'))
            Write-Status pass 'Configure' 'Done'
            Write-Status info 'Compile' ('Building with {0} parallel jobs (a few minutes)' -f $jobs)
            $buildCmd = ('call "{0}" >nul && cd /d "{1}" && cmake --build build-q4lite --target strata -j {2}' -f $vcvars, $dir, $jobs)
            $span = Invoke-Tool -What 'compile' -CommandLine $buildCmd -LogFile (Join-Path $logDir 'cmake-build.log')
        }
        Write-Status pass 'Compile' ('Done in {0:N0} min {1:N0} s' -f [math]::Floor($span.TotalMinutes), $span.Seconds)
        $stampInfo = [ordered]@{ tag = $tag; backend = $backendKey; arch = $(if ($isHip) { $script:HipArch } else { $gpuArch }) }
        if ($isHip) { $stampInfo['rocm'] = $rocmVer } else { $stampInfo['cuda'] = $cudaLabel }
        $stampInfo['built'] = (Get-Date).ToString('s')
        $stampInfo | ConvertTo-Json | Set-Content -LiteralPath $infoFile -Encoding ASCII
    }
    if (-not (Test-Path -LiteralPath $strataExe)) { throw 'strata.exe was not produced. See install-logs\cmake-build.log.' }
    $engineVersion = 'strata (version not readable)'
    try { $engineVersion = ((& $strataExe --version) | Select-Object -First 1).ToString().Trim() } catch { }
    Write-Status pass 'Engine' ('{0}' -f $engineVersion)
    if ($isHip) { # v2026.12.0003: what the HIP runtime sees (non-fatal; the engine log has the details at run time)
        $devFound = Get-ChildItem -LiteralPath $buildDir -Recurse -Filter 'strata-device.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($devFound) {
            $devCmd = Join-Path $logDir 'hip-devices.cmd'
            $devLog = Join-Path $logDir 'hip-devices.log'
            New-HipBuildCmd -Path $devCmd -RocmRoot $rocmRoot -WorkDir $dir -Command ('"{0}" --list-devices' -f $devFound.FullName)
            Invoke-Streaming -CommandLine ('call "{0}"' -f $devCmd) -LogFile $devLog -OnLine { param($line) }
            $devText = ''
            if (Test-Path -LiteralPath $devLog) { $devText = (Get-Content -LiteralPath $devLog -Raw) }
            if ($script:LastExit -eq 0 -and $devText -match [regex]::Escape($script:HipArch)) { Write-Status pass 'HIP device' ('strata-device lists {0}' -f $script:HipArch) }
            else { Write-Status warn 'HIP device' ('strata-device --list-devices did not list {0} (exit code {1}); see {2}. Update the AMD driver if the engine does not start.' -f $script:HipArch, $script:LastExit, $devLog) }
        } else { Write-Status info 'HIP device' 'strata-device.exe was not built: device listing skipped' }
    }

    # ---- python environment
    $venvDir = Join-Path $terminal '.venv'
    $venvPy = Join-Path $venvDir 'Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $venvPy)) {
        & $python -m venv $venvDir
        if ($LASTEXITCODE -ne 0) { throw 'Could not create the Python environment.' }
        Write-Status pass 'venv' $venvDir
    } else { Write-Status pass 'venv' 'Already there' }
    $pipCmd = ('"{0}" -m pip install --disable-pip-version-check --upgrade pip' -f $venvPy)
    [void](Invoke-Tool -What 'pip' -CommandLine $pipCmd -LogFile (Join-Path $logDir 'pip-upgrade.log'))
    $reqCmd = ('"{0}" -m pip install --disable-pip-version-check -r "{1}"' -f $venvPy, (Join-Path $terminal 'requirements.txt'))
    [void](Invoke-Tool -What 'requirements' -CommandLine $reqCmd -LogFile (Join-Path $logDir 'pip-requirements.log'))
    Write-Status pass 'Packages' 'Strata requirements installed'

    # ---- picture reader
    $visionDir = Join-Path $dir 'vision-reader'
    $visionExe = $null
    $found = Get-ChildItem -LiteralPath $visionDir -Recurse -Filter 'strata-vision.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { $visionExe = $found.FullName }
    if (-not $visionExe) {
        $release = $null
        try { $release = Get-Content -LiteralPath (Join-Path $dir 'docs\data\release.json') -Raw | ConvertFrom-Json } catch { Write-Status warn 'Reader' 'docs\data\release.json could not be read' }
        # 1) an installed official Strata app, 2) the reader of an earlier build folder of this installer
        $appEngines = Join-Path $env:LOCALAPPDATA 'Strata\components\shapes\q4_lite\engine'
        $sources = @()
        if (Test-Path -LiteralPath $appEngines) {
            $sources += @(Get-ChildItem -LiteralPath $appEngines -Directory | Where-Object { $_.Name -match 'windows-x86_64-(cuda|hip)' -and (Test-Path -LiteralPath (Join-Path $_.FullName 'strata-vision.exe')) } | Sort-Object Name -Descending | ForEach-Object { $_.FullName })
        }
        $sources += @(Get-ChildItem -LiteralPath $rootFull -Directory -Filter 'Strata-*-avx-*' -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -ne $dir -and (Test-Path -LiteralPath (Join-Path $_.FullName 'vision-reader')) } |
            ForEach-Object { $_.FullName + '\vision-reader' })
        foreach ($src in $sources) {
            $hit = Get-ChildItem -LiteralPath $src -Recurse -Filter 'strata-vision.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
            if (-not $hit) { continue }
            Write-Status info 'Reader' ('Copying it from {0} ...' -f $hit.DirectoryName)
            New-Item -ItemType Directory -Force -Path $visionDir | Out-Null
            Copy-Item -Path (Join-Path $hit.DirectoryName '*') -Destination $visionDir -Recurse -Force
            break
        }
        # 3) the official engine package (the picture reader ships inside it): newest cuda13 asset of this release
        #    (the cuda12 asset on a legacy GPU, v2026.12.0002), then the release the engines come from
        if (-not (Get-ChildItem -LiteralPath $visionDir -Recurse -Filter 'strata-vision.exe' -ErrorAction SilentlyContinue) -and $release) {
            $cands = @()
            $assetCuda = $(if ($script:LegacyGpu) { 'cuda12' } else { 'cuda13' }) # v2026.12.0002: a legacy GPU takes the cuda12 package
            $best = @($release.assets | Where-Object { $_ -match ('^strata-q4-lite-(\d+(?:\.\d+)+)-windows-x86_64-cuda-' + $assetCuda + '\.tar\.gz$') } |
                ForEach-Object { [pscustomobject]@{ Asset = $_; Ver = [version]$Matches[1] } } | Sort-Object Ver -Descending)
            foreach ($b1 in $best) { $cands += [pscustomobject]@{ Tag = $tag; Asset = $b1.Asset } }
            if ($release.engines_from -and $release.engine_version) {
                $cands += [pscustomobject]@{ Tag = [string]$release.engines_from; Asset = ('strata-q4-lite-{0}-windows-x86_64-cuda-{1}.tar.gz' -f $release.engine_version, $assetCuda) } # v2026.12.0002: cuda12 on a legacy GPU
            }
            foreach ($c in $cands) {
                $archive = Join-Path $env:TEMP $c.Asset
                Write-Status info 'Reader' ('Downloading {0} from release {1} (the picture reader is inside) ...' -f $c.Asset, $c.Tag)
                try {
                    & (Join-Path $env:SystemRoot 'System32\curl.exe') -L --fail -# -o $archive "$StrataReleases/$($c.Tag)/$($c.Asset)"
                    if ($LASTEXITCODE -ne 0) { throw "curl exit code $LASTEXITCODE" }
                    New-Item -ItemType Directory -Force -Path $visionDir | Out-Null
                    & (Join-Path $env:SystemRoot 'System32\tar.exe') -xzf $archive -C $visionDir
                    if ($LASTEXITCODE -ne 0) { throw "tar exit code $LASTEXITCODE" }
                } catch { Write-Status warn 'Reader' ('{0}: {1}' -f $c.Asset, $_.Exception.Message) }
                Remove-Item -LiteralPath $archive -Force -ErrorAction SilentlyContinue
                if (Get-ChildItem -LiteralPath $visionDir -Recurse -Filter 'strata-vision.exe' -ErrorAction SilentlyContinue) { break }
            }
        }
        $found = Get-ChildItem -LiteralPath $visionDir -Recurse -Filter 'strata-vision.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) { $visionExe = $found.FullName }
    }
    if ($visionExe) { Write-Status pass 'Reader' $visionExe }
    else { Write-Status warn 'Reader' 'The strata-vision.exe file could not be obtained (see the messages above): the models will run WITHOUT picture input' }

    Wait-Screen

    # =========================================================
    Show-ScreenTitle '7' '7' 'MODELS, CONFIGS, LAUNCHER AND SHORTCUTS'
    # =========================================================

    $summary = @()
    $script:SharedIndex = @{}

    foreach ($m in $wanted) {
        Write-Host ''
        Write-Host ('  --- {0} ({1}) ---' -f $m.Title, $m.Id) -ForegroundColor White
        Write-Host ''

        if (-not $m.Local -and (-not $m.Files -or $m.Files.Count -eq 0)) {
            Write-Status warn $m.Id 'The database lists no download links for this model - skipping'
            continue
        }

        $mDir  = Join-Path $modelsDir $m.Id
        $pDir  = Join-Path $packsDir  $m.Id
        New-Item -ItemType Directory -Force -Path $mDir | Out-Null
        $script:InstallStage = 'Model preparation'; $script:InstallModelId = $m.Id # v2026.12.0002: R7 remember the model for the failure hint

        if ($m.Local) {
            # update mode: the files on disk are used as they are, nothing is downloaded
            # v2026.12.0002: recursive, relative names (a PLE / mmproj file may sit in a subfolder)
            $entries = @(Get-ChildItem -LiteralPath $mDir -Recurse -Filter '*.gguf' -File | Where-Object { $_.Name -notlike 'trunk40-*' } | Sort-Object Name |
                ForEach-Object { [pscustomobject]@{ Name = $_.FullName.Substring($mDir.Length).TrimStart('\'); Size = $_.Length } })
            # v2026.12.0002: stage the _other files into the model folder first (hard links, no second copy of the bytes)
            if ($m.PSObject.Properties['SourceFiles'] -and @($m.SourceFiles).Count -gt 0) {
                foreach ($sf in @($m.SourceFiles)) {
                    $dst = Join-Path $mDir $sf.Name
                    if ((Test-Path -LiteralPath $dst) -and ((Get-Item -LiteralPath $dst).Length -eq (Get-Item -LiteralPath $sf.Path).Length)) { continue }
                    Link-File -Source $sf.Path -Dest $dst
                }
                Write-Status pass 'File' ('{0} file(s) linked from _other into the model folder' -f @($m.SourceFiles).Count)
            }
            # v2026.12.0002 (R6): models from _other may keep files in subfolders - rescan with relative
            # names, verify every file, and resolve the mmproj (model folder / _shared / download)
            if ($m.PSObject.Properties['NeedsMmproj']) {
                $entries = @(Get-ChildItem -LiteralPath $mDir -Recurse -Filter '*.gguf' | Where-Object { $_.Name -notlike 'trunk40-*' } | Sort-Object Name |
                    ForEach-Object { [pscustomobject]@{ Name = $_.FullName.Substring($mDir.Length).TrimStart('\'); Size = $_.Length } }) # v2026.12.0002: R6
                foreach ($e in $entries) {
                    if (-not (Test-Path -LiteralPath (Join-Path $mDir $e.Name))) { throw "Model file missing: $(Join-Path $mDir $e.Name)" } # v2026.12.0002: R6
                }
                if ($m.PleName) {
                    $plePath = Join-Path $mDir $m.PleName
                    if (-not (Test-Path -LiteralPath $plePath)) { throw "PLE file missing: $plePath" } # v2026.12.0002: R6
                    if (-not ($entries | Where-Object { $_.Name -eq $m.PleName })) {
                        $entries += [pscustomobject]@{ Name = $m.PleName; Size = (Get-Item -LiteralPath $plePath).Length } # v2026.12.0002: R6
                    }
                }
                $mmprojLocal = $null
                if ($m.MmprojSource -eq 'model' -and $m.MmprojPath) {
                    $mmprojLocal = $m.MmprojPath # v2026.12.0002: R6 mmproj is already in the model folder
                } elseif ($m.MmprojSource -eq 'shared' -and $m.MmprojPath) {
                    $mmprojLocal = Join-Path $mDir (Split-Path $m.MmprojPath -Leaf)
                    Link-File -Source $m.MmprojPath -Dest $mmprojLocal # v2026.12.0002: R6 hard-link from models\_shared
                } elseif ($m.NeedsMmproj) {
                    $sharedMmproj = Join-Path $sharedDir 'mmproj-BF16.gguf'
                    $mmEntry = Get-HfEntryByUrl -Url $DefaultMmprojUrl # v2026.12.0002: R6 the entry already carries Name/Size/Sha
                    Get-RemoteFile -Entry $mmEntry -Dest $sharedMmproj # v2026.12.0002: R6 resumable download into _shared
                    $mmprojLocal = Join-Path $mDir 'mmproj-BF16.gguf'
                    Link-File -Source $sharedMmproj -Dest $mmprojLocal # v2026.12.0002: R6 hard-link into the model folder
                }
                if ($mmprojLocal -and -not ($entries | Where-Object { (Split-Path $_.Name -Leaf) -match '^mmproj' })) { # v2026.12.0002: match by file name
                    $entries += [pscustomobject]@{ Name = (Split-Path $mmprojLocal -Leaf); Size = (Get-Item -LiteralPath $mmprojLocal).Length } # v2026.12.0002: R6 the existing role pick and --vision use it
                }
            }
            if ($entries.Count -eq 0) { throw "No model files found in $mDir." }
            Write-Status pass 'File' ('{0} model file(s) already on disk' -f $entries.Count)
        } else {
            # resolve HF metadata for every listed file
            Write-Status info 'Sources' 'Reading file metadata from Hugging Face ...'
            $entries = @()
            foreach ($fileUrl in $m.Files) {
                try { $entries += Get-HfEntryByUrl -Url $fileUrl }
                catch { Write-Status warn $m.Id $_.Exception.Message }
            }
            if ($entries.Count -eq 0) { throw "No downloadable files could be resolved for $($m.Id)." }
            if (-not ($entries | Where-Object { (Split-Path $_.Name -Leaf) -match '^mmproj' })) { # v2026.12.0002: match by file name
                try {
                    $entries += Get-HfEntryByUrl -Url $DefaultMmprojUrl
                    Write-Status info 'Sources' 'The database lists no picture file for this model: using the default mmproj-BF16.gguf'
                } catch { Write-Status warn $m.Id $_.Exception.Message }
            }

            # download with shared-folder dedupe (hard links, one copy per unique name+size)
            foreach ($e in $entries) {
                $key = "$($e.Name)|$($e.Size)"
                if ($script:SharedIndex.ContainsKey($key)) {
                    Link-File -Source $script:SharedIndex[$key] -Dest (Join-Path $mDir $e.Name)
                    Write-Status pass 'File' ('{0} - linked from the shared folder' -f $e.Name)
                    continue
                }
                $sharedPath = Join-Path $sharedDir $e.Name
                if (-not (Test-FileVerified $sharedPath $e)) {
                    foreach ($d in $models) {
                        $cand = Join-Path (Join-Path $modelsDir $d.Id) $e.Name
                        if ((Test-Path -LiteralPath $cand) -and ((Get-Item -LiteralPath $cand).Length -eq $e.Size) -and -not (Test-Path -LiteralPath $sharedPath)) {
                            New-Item -ItemType Directory -Force -Path $sharedDir | Out-Null
                            try { New-Item -ItemType HardLink -Path $sharedPath -Target $cand | Out-Null } catch { Copy-Item -LiteralPath $cand -Destination $sharedPath }
                            break
                        }
                    }
                }
                if (-not (Test-Path -LiteralPath $sharedPath) -and $e.Sha -and (Test-Path -LiteralPath $sharedDir)) {
                    # the same bytes may already be here under another name (shard 2 is identical in every quant)
                    foreach ($mk in @(Get-ChildItem -LiteralPath $sharedDir -Filter '*.sha256ok' -ErrorAction SilentlyContinue)) {
                        $srcFile = $mk.FullName.Substring(0, $mk.FullName.Length - '.sha256ok'.Length)
                        if ((Test-Path -LiteralPath $srcFile) -and ((Get-Item -LiteralPath $srcFile).Length -eq $e.Size) -and ((Get-Content -LiteralPath $mk.FullName -Raw).Trim() -eq $e.Sha)) {
                            Write-Status pass 'File' ('{0} - same bytes as {1}: linked, no download' -f $e.Name, (Split-Path $srcFile -Leaf))
                            try { New-Item -ItemType HardLink -Path $sharedPath -Target $srcFile | Out-Null } catch { Copy-Item -LiteralPath $srcFile -Destination $sharedPath }
                            Copy-Item -LiteralPath $mk.FullName -Destination "$sharedPath.sha256ok" -Force
                            break
                        }
                    }
                }
                Get-RemoteFile -Entry $e -Dest $sharedPath
                Link-File -Source $sharedPath -Dest (Join-Path $mDir $e.Name)
                $script:SharedIndex[$key] = $sharedPath
            }
        }

        # pick roles: shard1 = first 00001-of file (else largest), ple = 00002-of, else a
        # PLE / n-gram / embedding sidecar file (else shard1), mmproj = mmproj*
        $shard1Entry = $entries | Where-Object { $_.Name -match '-00001-of-\d+' } | Select-Object -First 1
        if (-not $shard1Entry) { $shard1Entry = $entries | Sort-Object Size -Descending | Select-Object -First 1 }
        $pleEntry = $entries | Where-Object { $_.Name -match '-00002-of-\d+' } | Select-Object -First 1
        if (-not $pleEntry) {
            $pleEntry = $entries | Where-Object {
                ((Split-Path $_.Name -Leaf) -notmatch '^mmproj') -and
                ($_.Name -ne $shard1Entry.Name) -and
                ($_.Name -match '(?i)(^|[^A-Za-z0-9])(ple|n-?gram|embed(d|ed|ding)?)([^A-Za-z0-9]|$)')
            } | Select-Object -First 1
        }
        if (-not $pleEntry) { $pleEntry = $shard1Entry }
        $mmprojEntry = $entries | Where-Object { (Split-Path $_.Name -Leaf) -match '^mmproj' } | Select-Object -First 1 # v2026.12.0002: match by file name
        if ($m.PleName) { $hit = $entries | Where-Object { ($_.Name -eq $m.PleName) -or ((Split-Path $_.Name -Leaf) -eq (Split-Path $m.PleName -Leaf)) } | Select-Object -First 1; if ($hit) { $pleEntry = $hit } } # v2026.12.0002: relative path or file name
        if ($m.MmprojName) { $hit = $entries | Where-Object { (Split-Path $_.Name -Leaf) -eq (Split-Path $m.MmprojName -Leaf) } | Select-Object -First 1; if ($hit) { $mmprojEntry = $hit } } # v2026.12.0002: file name
        $modelContext = if ($m.MaxContext -and -not $contextForAll) { [string]$m.MaxContext } else { [string]$Context }

        $shard1Path = Join-Path $mDir $shard1Entry.Name
        $trunkName = 'trunk40-' + $m.Id + '.gguf'
        $trunkPath = Join-Path $mDir $trunkName

        if ($script:Reinstall) {
            # [R] reinstall: rebuild the prepared parts; the downloaded files stay and are re-verified
            if (Test-Path -LiteralPath $trunkPath) { Remove-Item -LiteralPath $trunkPath -Force }
            if (Test-Path -LiteralPath $pDir) { Remove-Item -LiteralPath $pDir -Recurse -Force }
            Write-Status info 'Reinstall' ('{0}: trunk view and expert pack are rebuilt' -f $m.Id)
        }

        $script:InstallStage = 'Trunk/Pack' # v2026.12.0002: R7 remember the stage for the failure hint
        # trunk view
        $trunkOk = ($m.Local -and (Test-Path -LiteralPath $trunkPath)) -or ((Test-Path -LiteralPath $trunkPath) -and ((Get-Item -LiteralPath $trunkPath).Length -gt 0) -and ((Get-Item -LiteralPath $trunkPath).LastWriteTime -ge (Get-Item -LiteralPath $shard1Path).LastWriteTime)) # v2026.12.0002: R6 a Local (_other) model without a trunk file must build it; installed models always have one, so nothing changes for -Update
        if ($trunkOk) { Write-Status pass 'Trunk' ('{0} (Already prepared)' -f $trunkName) }
        else {
            if (Test-Path -LiteralPath $trunkPath) { Remove-Item -LiteralPath $trunkPath -Force }
            Write-Status info 'Trunk' 'Preparing the 40-block trunk view of the model (a few minutes, once) ...'
            $cmd = ('cd /d "{0}" && "{1}" tools\qwen4_split_gguf.py --gguf "{2}" --out "{3}"' -f $terminal, $venvPy, $shard1Path, $trunkPath)
            try { [void](Invoke-Tool -What 'trunk' -CommandLine $cmd -LogFile (Join-Path $logDir ('trunk-{0}.log' -f $m.Id))) }
            catch { if (Test-Path -LiteralPath $trunkPath) { Remove-Item -LiteralPath $trunkPath -Force }; throw }
            Write-Status pass 'Trunk' $trunkName
        }

        # expert pack + tokenizer
        if ((Test-Path -LiteralPath (Join-Path $pDir 'native_experts.txt')) -and (Test-Path -LiteralPath (Join-Path $pDir 'tokenizer\vocab.json'))) {
            Write-Status pass 'Pack' ('{0} (Already prepared)' -f $m.Id)
        } else {
            Write-Status info 'Pack' 'Building the expert pack and the tokenizer (a few minutes, once) ...'
            if (Test-Path -LiteralPath $pDir) { Remove-Item -LiteralPath $pDir -Recurse -Force }
            New-Item -ItemType Directory -Force -Path $packsDir | Out-Null
            $cmd = ('cd /d "{0}" && "{1}" tools\iq_pack.py --gguf "{2}" --out "{3}" --compat-bf16' -f $terminal, $venvPy, $trunkPath, $pDir)
            try { [void](Invoke-Tool -What 'pack' -CommandLine $cmd -LogFile (Join-Path $logDir ('pack-{0}.log' -f $m.Id))) }
            catch { if (Test-Path -LiteralPath $pDir) { Remove-Item -LiteralPath $pDir -Recurse -Force }; throw }
            Write-Status pass 'Pack' $m.Id
        }

        # expert profile
        $profilePath = Join-Path $mDir 'expert-profile-40x256.bin'
        if (-not (Test-Path -LiteralPath $profilePath)) {
            $profileScript = Join-Path $logDir 'write-profile.py'
            Set-Content -LiteralPath $profileScript -Encoding ASCII -Value @(
                'import sys',
                'sys.path.insert(0, sys.argv[1])',
                'from strata_control import qwen4_family as q',
                'q.write_uniform_profile(sys.argv[2])')
            & $venvPy $profileScript $terminal $profilePath
            if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $profilePath)) { throw 'Could not write the expert profile.' }
        }
        Write-Status pass 'Profile' 'expert-profile-40x256.bin'

        # ---- run config
        $cfgPath = Join-Path $dir ($m.Id + '.json')
        $engineArgs = @('--pack', $pDir, '--native', $trunkPath, '--native-dense-gguf', $trunkPath, '--ple-gguf', (Join-Path $mDir $pleEntry.Name),
                  '--expert-profile', $profilePath, '--expert-cache', 'auto', '--prefill', '4096', '--vram-reserve-mib', '512', '--kv', 'int8',
                  '--spec', '2', '--max-context', $modelContext, '--kv-resident', '16384')
        if ($visionExe -and $mmprojEntry) { $engineArgs += @('--vision', (Join-Path $mDir $mmprojEntry.Name)) }
        # Strata treats the bare family id "qwen4-35b-a3b" (and "...-compact/-balanced/-ultra") as an official .strata build and starts
        # the wrong engine program for it; any other name makes it read the GGUF trunk file, which is what this installer provides
        $strataModelName = $m.Id
        if ($m.Id -match '^(?i)qwen4-35b-a3b(-(compact|balanced|ultra))?$') { $strataModelName = $m.Id + '-gguf' }
        $cfg = [ordered]@{
            args         = $engineArgs
            args_written = $engineArgs
            tokenizer    = (Join-Path $pDir 'tokenizer')
            model_name   = $strataModelName
            arch         = 'qwen4exp_q4_lite'
            port         = $Port
            drafting     = 'off'
            effort       = 'high'
            thinking     = 'on'
        }
        if ($visionExe -and $mmprojEntry) {
            $cfg['vision'] = [ordered]@{
                exe = $visionExe; mmproj = (Join-Path $mDir $mmprojEntry.Name); model = $trunkPath; gpu = $false; max_tokens = 300
                threads = [math]::Min(8, [Environment]::ProcessorCount)
            }
        }
        if ($isHip) { $cfg['backend'] = 'hip' } # v2026.12.0003: as the setup of Strata writes it for the AMD engine (no gpu index: the HIP runtime picks the device)
        else {
            $cfg['gpu'] = 0
            $cfg['gpus_asked'] = $true
        }
        $cfg['shape_title'] = $m.Title
        if ($isHip) { $cfg['lib_dirs'] = @((Join-Path $rocmRoot 'bin') | Where-Object { Test-Path -LiteralPath $_ }) }
        else { $cfg['lib_dirs'] = @((Join-Path $cuda.Path 'bin\x64'), (Join-Path $cuda.Path 'bin') | Where-Object { Test-Path -LiteralPath $_ }) }
        $cfg['exe'] = $strataExe
        $cfg['cwd'] = $terminal
        $cfg['log'] = (Join-Path $dir ($m.Id + '.log'))
        $mcp = [ordered]@{}
        if ($npxExe) {
            New-Item -ItemType Directory -Force -Path $filesDir | Out-Null
            $mcp['files'] = [ordered]@{ command = $npxExe; args = @('-y', '@modelcontextprotocol/server-filesystem', $filesDir) }
        }
        if ($uvxExe) { $mcp['web'] = [ordered]@{ command = $uvxExe; args = @('mcp-server-fetch') } }
        if ($mcp.Count -gt 0) {
            $cfg['mcp_servers'] = $mcp
            $cfg['mcp'] = [ordered]@{ start_timeout_s = 180 }
        }
        $json = ConvertTo-Json -InputObject $cfg -Depth 10
        [IO.File]::WriteAllText($cfgPath, $json, (New-Object System.Text.UTF8Encoding($false)))
        Write-Status pass 'Config' $cfgPath

        # v2026.12.0002: smoke test - every path the run config points to must exist
        $smokeBad = @()
        $a = @($engineArgs)
        for ($k = 0; $k -lt ($a.Count - 1); $k++) {
            if ($a[$k] -in @('--pack', '--native', '--native-dense-gguf', '--ple-gguf', '--expert-profile', '--vision') -and -not (Test-Path -LiteralPath $a[$k + 1])) { $smokeBad += ('{0} -> {1}' -f $a[$k], $a[$k + 1]) }
        }
        if ($smokeBad.Count -gt 0) { throw ("Smoke test failed for {0}: missing {1}" -f $m.Id, ($smokeBad -join '; ')) }
        Write-Status pass 'Smoke' ('All run config paths exist for {0}' -f $m.Id)

        # hardware.json for strata_benchmark.py (sw and model parts; hardware itself is auto-detected)
        New-Item -ItemType Directory -Force -Path $filesDir | Out-Null
        $hwJson = @{
            sw    = @{ strata = $verLabel; engine = $engineVersion; installer = $ScriptVersion }
            model = @{ id = $strataModelName; quant = $m.Quant; context = $modelContext }
        }
        if ($isHip) { $hwJson['hw'] = @{ gpu = $gpuName; driver = $driver; cc = $script:HipArch } } # v2026.12.0003: the benchmark detects NVIDIA only
        $hwJson | ConvertTo-Json -Depth 5 | ForEach-Object {
            [IO.File]::WriteAllText((Join-Path $filesDir 'hardware.json'), $_, (New-Object System.Text.UTF8Encoding($false)))
        }

        $summary += [pscustomobject]@{ Def = $m; Config = $cfgPath; ModelName = $strataModelName; Images = [bool]($visionExe -and $mmprojEntry) }
    }

    # A chosen context is set for ALL installed models, not only for the ones selected for this run
    # (e.g. -Model 5 -Context 262144).
    if ($contextForAll) {
        $nCtx = Set-AllModelsContext -RootDir $rootFull -ContextTokens $Context
        Write-Status pass 'Context' ('{0} tokens set for {1} run config(s) (all installed models)' -f $Context, $nCtx)
    }

    # ---- launcher, shortcuts
    New-Item -ItemType Directory -Force -Path $filesDir | Out-Null
    Write-Status pass 'Folder' ('{0} (shared with the models)' -f $filesDir) # v2026.12.0002: shorter label
    $launcherPath = Join-Path $dir 'launch.ps1'
    [IO.File]::WriteAllText($launcherPath, $LauncherSource, (New-Object System.Text.UTF8Encoding($false)))
    Write-Status pass 'Launcher' $launcherPath

    # v2026.12.0005: NemoChonk / Glimmer chosen together with Qwen4 models
    Install-SideEngines -Nemo ($nemoSel.Count -gt 0) -Glimmer ($gliSel.Count -gt 0) -DeepSeek ($dsSel.Count -gt 0) -Common $sideArgs -Release $(if ($Update) { $tag } else { '' }) -Fatal $false

    $desktop = [Environment]::GetFolderPath('Desktop')
    $script:IconDir = Join-Path $dataDir 'icons'
    foreach ($s in $summary) {
        $linkName = $(if ($isHip) { '{0} AVX HIP {1}' -f $s.Def.Title, $script:HipArch } else { '{0} AVX CUDA {1}' -f $s.Def.Title, $cudaLabel })
        $s | Add-Member -NotePropertyName Bat -NotePropertyValue $linkName -Force
        if ($NoShortcuts) { continue }
        $icon = Resolve-ModelIcon $s.Def
        $lnkPath = Join-Path $desktop ($linkName + '.lnk')
        $ws = New-Object -ComObject WScript.Shell
        $lnk = $ws.CreateShortcut($lnkPath)
        $lnk.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $lnk.Arguments = ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Config "{1}" -Title "{2}" -Version "{3}" -FilesDir "{4}" -Web "{5}" -Port {6}' -f $launcherPath, $s.Config, $s.Def.Title, $ScriptVersion, $(if ($npxExe) { $filesDir } else { '' }), $(if ($uvxExe) { 'On' } else { 'Off' }), $Port)
        $lnk.WorkingDirectory = $dir
        if ($icon) { $lnk.IconLocation = ($icon + ',0') }
        $lnk.Description = $s.Def.Title
        $lnk.Save()
        Write-Status pass 'Shortcut' $lnkPath -Detail $(if ($icon) { 'Icon: ' + (Split-Path $icon -Leaf) } else { 'No icon (download failed)' })
    }

    if ($makeFilesLnk -and -not $NoShortcuts) { # v2026.12.0003: desktop shortcut to the shared files folder
        try {
            $filesLnkPath = Join-Path $desktop 'Strata AVX Files.lnk'
            $wsF = New-Object -ComObject WScript.Shell
            $lnkF = $wsF.CreateShortcut($filesLnkPath)
            $lnkF.TargetPath = $filesDir
            $lnkF.WorkingDirectory = $filesDir
            $lnkF.Description = 'Strata AVX shared files folder'
            $lnkF.Save()
            Write-Status pass 'Shortcut' $filesLnkPath -Detail $filesDir
        } catch { Write-Status warn 'Shortcut' ('Strata AVX Files: ' + $_.Exception.Message) }
    }

    # ---- benchmark script and the notification-area (tray) menu
    $bench = Install-BenchmarkScript $filesDir
    $benchPath = $bench.Path
    $benchVersion = $bench.Version
    $trayNote = ''
    $trayResult = $null
    Update-NemoShortcutName
    if (-not $NoTray) {
        # Menu tag: database models keep their number from the list ([1], [2], ...); models installed
        # outside the list get the first free letter ([A], [B], ...). Tags persist in tray.json.
        $usedTags = @()
        try {
            $prevTray = Get-Content -LiteralPath (Join-Path $dataDir 'tray\tray.json') -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($pt in @($prevTray.models)) { if ($pt -and $pt.tag) { $usedTags += [string]$pt.tag } }
        } catch { }
        $entries = @()
        foreach ($s in $summary) {
            # v2026.12.0002: the model's Hugging Face page, from the first database link
            # (https://huggingface.co/<repo>/... -> https://huggingface.co/<repo>); empty when unknown
            $siteUrl = ''
            try {
                # v2026.12.0002: the link from the Model column of the database; the first download
                # link is the fallback (it points into the same repository), empty when unknown
                if ($s.Def.PSObject.Properties['Site'] -and [string]$s.Def.Site) { $siteUrl = [string]$s.Def.Site }
                elseif ($s.Def.PSObject.Properties['Files'] -and @($s.Def.Files).Count -gt 0 -and
                    ([string]$s.Def.Files[0]) -match '^https://huggingface\.co/(?<repo>[^/]+/[^/]+)') { $siteUrl = 'https://huggingface.co/' + $Matches['repo'] }
                # v2026.12.0002: -Update models come from Get-InstalledModels and carry no links - take the database link by id
                if (-not $siteUrl -and $dbSiteMap -and $dbSiteMap.ContainsKey([string]$s.Def.Id)) { $siteUrl = [string]$dbSiteMap[[string]$s.Def.Id] }
            } catch { }
            $menuTag = ''
            if ($s.Def.PSObject.Properties['Tag'] -and [string]$s.Def.Tag) { $menuTag = [string]$s.Def.Tag }
            elseif ([int]$s.Def.No -gt 0) { $menuTag = [string][int]$s.Def.No }
            if (-not $menuTag) {
                for ($li = 0; $li -lt 52; $li++) {
                    $cand = if ($li -lt 26) { [string][char](65 + $li) } else { 'A' + [string][char](65 + $li - 26) }
                    if ($usedTags -notcontains $cand) { $menuTag = $cand; break }
                }
                if (-not $menuTag) { $menuTag = 'Z9' }
                $usedTags += $menuTag
            }
            $entries += [pscustomobject]@{
                tag = $menuTag
                id = $s.Def.Id; title = $s.Def.Title; modelName = $s.ModelName; quant = $s.Def.Quant; config = $s.Config; launcher = $launcherPath; buildDir = $dir
                python = $venvPy; port = $Port; filesDir = $(if ($npxExe) { $filesDir } else { '' }); web = [bool]$uvxExe; images = $s.Images
                icon = (Resolve-ModelIcon $s.Def); benchmark = $benchPath
                site = $siteUrl # v2026.12.0002: the model's Hugging Face page for the tray [MODEL] click
            }
        }
        if ($script:NemoResult) {
            $nemoTag = ''
            if ($dbNoMap.ContainsKey($NemoId)) { $nemoTag = [string]$dbNoMap[$NemoId] }
            $entries += New-NemoTrayEntry $nemoTag $benchPath
        }
        if ($script:GlimmerResult) {
            $gliTag = ''
            if ($dbNoMap.ContainsKey($GlimmerId)) { $gliTag = [string]$dbNoMap[$GlimmerId] }
            $entries += New-GlimmerTrayEntry $gliTag $benchPath
        }
        if ($script:DsResult) {
            $dsMenuTag = ''
            if ($dbNoMap.ContainsKey($DsId)) { $dsMenuTag = [string]$dbNoMap[$DsId] }
            $entries += New-DeepSeekTrayEntry $dsMenuTag $benchPath
        }
        try {
            $engineNum = [regex]::Match([string]$engineVersion, '\d+(?:\.\d+)+').Value
            $trayResult = Install-StrataTray -TrayDir (Join-Path $dataDir 'tray') -IconPath (Get-IconFile 'strata') -Entries $entries -StrataTag $tag -EngineVersion $engineNum -HfIcon (Get-IconFile 'hugging-face') -DbNoMap $dbNoMap -NewBuildDir $dir -BenchVersion $benchVersion # v2026.12.0002: kept entries follow the new build folder; v2026.12.0002: benchmark version
            $onOff = $(if ($trayResult.Autostart) { 'ON' } else { 'OFF' })
            if ($trayResult.Started) {
                Write-Status pass 'Tray' ('Notification-area menu started (Startup with Windows: {0})' -f $onOff)
                $trayNote = 'Notification area (Startup with Windows: {0})' -f $onOff
            } else {
                Write-Status warn 'Tray' 'The menu did not start; open "Strata AVX Tray" from the Start menu'
            }
        } catch { Write-Status warn 'Tray' ('Not set up: {0}' -f $_.Exception.Message) }
    }

    if (-not $KeepOfficialLaunchers) {
        foreach ($n in @('START-HERE.bat', 'UPDATE.bat')) {
            $f = Join-Path $dir $n
            if (Test-Path -LiteralPath $f) { Rename-Item -LiteralPath $f -NewName "$n.off" -Force }
        }
        Write-Status pass 'Official .bat' 'START-HERE.bat and UPDATE.bat renamed to *.off in the build folder (use -KeepOfficialLaunchers to keep them)'
    }

    # =========================================================
    Wait-Screen
    Clear-Live
    $total = (Get-Date) - $script:ScriptStartTime
    Show-Header
    Write-Host '  ======================================================================' -ForegroundColor Green
    Write-Host '    ALL DONE' -ForegroundColor Green
    Write-Host ''
    Write-Host ('    Build folder    ' + $dir) -ForegroundColor White
    Write-Host ('    Data folder     ' + $dataDir) -ForegroundColor White
    Write-Host ('    Engine          ' + $engineVersion + '  (' + $(if ($isHip) { 'HIP ' + $script:HipArch } else { 'CUDA ' + $cudaLabel + ', sm_' + $gpuArch }) + ', AVX)') -ForegroundColor White
    Write-Host ('    Strata          ' + $tag + '  (' + $tagNote + ')') -ForegroundColor White
    foreach ($s in $summary) { Write-Host ('    Start (Desktop) ' + $s.Bat) -ForegroundColor Cyan }
    if ($script:NemoResult) { Write-Host ('    Start (Desktop) ' + $script:NemoResult.Link) -ForegroundColor Cyan }
    if ($script:GlimmerResult) { Write-Host ('    Start (Desktop) ' + $script:GlimmerResult.Link) -ForegroundColor Cyan }
    if ($script:DsResult) { Write-Host ('    Start (Desktop) ' + $script:DsResult.Link) -ForegroundColor Cyan }
    if ($trayNote) { Write-Host ('    Tray menu       ' + $trayNote) -ForegroundColor Cyan }
    Write-Host ''
    Write-Host ('    Installer time  {0:N0} min {1:N0} s' -f [math]::Floor($total.TotalMinutes), $total.Seconds) -ForegroundColor DarkGray
    Write-Host ('    Only one model can run at a time (port ' + $Port + ').') -ForegroundColor DarkGray
    Write-Host '  ======================================================================' -ForegroundColor Green

    Show-FinalSummary
    if ($Update -and -not $Auto) {
        # keep the old build while the tray menu may still point to it
        if ($NoTray -or $trayResult) { Remove-OldBuildFolders -RootDir $rootFull -CurrentDir $dir -NemoDir $(if ($script:NemoResult) { $script:NemoResult.BuildDir } else { '' }) -GliDir $(if ($script:GlimmerResult) { $script:GlimmerResult.BuildDir } else { '' }) -DsDir $(if ($script:DsResult) { $script:DsResult.BuildDir } else { '' }) }
        else { Write-Status warn 'Cleanup' 'The tray menu was not updated: the previous build folder is kept' }
    }
    Write-Host "`n Installation process completed. Any issues report at:" -ForegroundColor Cyan
    Write-Host " $repoBase" -ForegroundColor Cyan

    if (-not $Auto) {
        Write-Host "`n Press any key to continue..." -ForegroundColor Gray
        $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
    }
    Show-FinalCredits
    exit 0
}

try {
    Start-Installer
} catch {
    Clear-Live
    Write-Log "Unhandled error: $($_.Exception.Message)" -Type "ERROR" -NoConsole
    Show-InstallFailureHint -Stage $script:InstallStage -ModelId $script:InstallModelId -ErrorText $_.Exception.Message # v2026.12.0002: R7
    Write-Host ''
    Write-Wrapped 'The script can be run again: finished steps are skipped and downloads resume.' 2 'DarkGray'
    if ($Auto) { exit 1 }
    Write-Host "`n Press any key..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
    Show-FinalCredits
    exit 1
}