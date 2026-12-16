<#PSScriptInfo
.VERSION 2026.12.0001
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
v2026.12.0001 - First release.
               - Model database loaded from data/gguf-llms-latest.md (add models without updating the script).
               - Universal Intel style screens, self-hash verification and credits screen.
               - Launcher rewritten as launch.ps1 with colour-coded status output.
               - -Debug handled via the common parameter (DebugPreference), fixing the
                 "parameter defined multiple times" error from a duplicate switch. 
               - Existing model files that differ from the current Hugging Face file
                 (Strata pins an older revision) are kept with a warning instead of aborting.
               - Models whose list entry has no picture file get the default mmproj-BF16.gguf
                 (vision works with the current database).
               - A file already on disk with the same SHA-256 under another name
                 (shard 2 of another quant) is linked instead of downloaded again.
               - Notification-area (tray) menu with the Strata icon: start/stop a model (a running one is closed first),
                 live status (model, chat, API, context, images, web, files), benchmark, Startup with Windows.
                 Skip it with -NoTray. strata_benchmark.py is copied to the files folder.
               - Picture reader: the engine package is taken from the release assets (newest cuda13 build),
                 with the engines_from release as fallback; earlier build folders are reused.
               - Update: tray gains "Based on Strata vX" (opens the matching release), "Configure Strata AVX",
                 "Trending LLMs on Hugging Face" and "Remove installed models..." (deletes model, pack, config,
                 log and shortcut). The benchmark script is downloaded from data/strata_benchmark.py
                 (the built-in copy is the offline fallback) so it can be updated in the repository.
                 hardware.json (Strata version + model) is written for the benchmark; the benchmark itself
                 falls back to the version in the build folder name. Models without their own logo use
                 hugging-face.ico. -Model also accepts a Hugging Face URL (custom model).
               - Update: tray gains "Update Strata AVX" (parameter -Update): reinstalls into the same folder
                 with the installed models and the newest Strata release, without prompts; at the end it
                 asks whether to delete the previous build folder(s).
               - Fixed the missing Hugging Face icon (the file in the repository is hugging-face.ico) and
                 the clipped buttons of the "Remove installed models" window.
               - Model list: author and date moved to the title line.
               - v2026.12.0001: tray [CONTEXT] shows the size as 128K/256K/... and opens a chooser
                 (64K ... 1M or a custom value) with RAM recommendations; the choice sets the
                 context of ALL models (a running model is closed and reloaded). -Context given on the
                 command line now applies to every installed model and survives the elevation restart.
                 The installer's model list marks installed models green. Tray model entries carry a
                 tag: database models keep their list number [1], [2], ... (smallest on top), models
                 installed outside the list get the first free letter [A], [B], ... in install order.
               - The installer asks for the context size (Enter = current value, 128K on a new install).
                 Cleaner model list. "Based on Strata" shows the Strata version again. The benchmark
                 (1.0.3) reports the configured context window.
               - The context window has its own screen (7 screens in total); cleaner model list header.
               - Screen 2 shows the free space after the install folder is chosen; screen 3 checks the space
                 for the chosen models (asks again when it does not fit), has no 5 s pause except after [R],
                 no longer accepts an empty answer, and offers [S] to prepare Strata AVX without models.
                 Screen 4 ends with READY FOR INSTALLATION. "Strata AVX Tray" shortcut on the desktop.
                 About / Support: sorted list, Buy Me a Coffee preselected.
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
    Screen 4/7: Context window and start confirmation.
    Screen 5/7: Tools (Git, Python, Visual Studio Build Tools, CUDA Toolkit; installed with winget).
    Screen 6/7: Strata sources, q4_lite engine (STRATA_ISA_FLOOR=avx), Python environment, picture reader.
    Screen 7/7: Model download (resumable, SHA-256 checked), preparation, run configs, launcher, shortcuts.

    Requires Administrator privileges (auto-elevates) and internet access.

.PARAMETER Model
    Model ID, number from the list, a comma-separated combination ("1,2") or "all".
    It can also be a Hugging Face URL (https://huggingface.co/<repo> or .../<file>.gguf),
    which installs that repository as a custom model. Default: No. 1.

.PARAMETER Root
    Installation root. Default: C:\AI

.PARAMETER StrataVersion
    'latest' or a version such as 0.2.29.

.PARAMETER CudaVersion
    'latest' (newest installed, else install) or an installed version such as 13.5.

.PARAMETER Context
    Token context window written into the run configs. When given explicitly it is set for ALL
    installed models, not only for the selected ones (the tray menu can change it later too).
    Default: 131072 (128K).

.PARAMETER Update
    Reinstalls the installed models with the newest Strata release, without prompts (model files are
    kept, port and context come from the existing run configs). Asks at the end whether to delete the
    previous build folder(s). Used by "Update Strata AVX" in the tray menu.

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
    [switch]$Update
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
$ScriptVersion = "2026.12.0001"
$DisplayVersion = $ScriptVersion
# =============================================

# =============================================
# CONFIGURATION
# =============================================
$repoBase      = "https://github.com/FirstEverTech/Strata-AVX-Installer"
$githubBaseUrl = "https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/data/"
$modelDbUrl    = $githubBaseUrl + "gguf-llms-latest.md"
$creditsUrl    = $githubBaseUrl + "strata-avx-message.txt"
$benchmarkUrl  = $githubBaseUrl + "strata_benchmark.py"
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
# =============================================

# =============================================
# QUIET MODE RELUNCH
# =============================================
if ($Quiet) {
    $scriptPath = $PSCommandPath
    $newArgs = @()
    foreach ($sw in 'Model', 'Root', 'StrataVersion', 'CudaVersion', 'PythonVersion', 'Port', 'Context', 'Jobs') {
        $v = (Get-Variable -Name $sw -ValueOnly)
        if ($null -ne $v -and $v.ToString() -ne '') { $newArgs += "-$sw `"$v`"" }
    }
    foreach ($sw in 'Rebuild', 'NoShortcuts', 'NoTray', 'KeepOfficialLaunchers', 'Force', 'Yes', 'SkipVerify', 'Update') {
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
    if ($StrataVersion -ne 'latest')   { $argList += "-StrataVersion `"$StrataVersion`"" }
    if ($CudaVersion -ne 'latest')     { $argList += "-CudaVersion `"$CudaVersion`"" }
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
    param([string]$Message, [string]$Type = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    try { Add-Content -Path $logFile -Value "[$timestamp] [$Type] $Message" -ErrorAction SilentlyContinue } catch { }
    if ($Type -eq "ERROR") {
        $script:InstallationErrors += $Message
        Write-Host " ERROR: $Message" -ForegroundColor Red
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
    if ($Kind -in @('warn', 'fail')) { Write-Log "$Label : $logText" -Type $(if ($Kind -eq 'fail') { "ERROR" } else { "WARN" }) }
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
    if ($Kind -in @('warn', 'fail')) { Write-Log (($Parts | ForEach-Object { $_.T }) -join '') -Type $(if ($Kind -eq 'fail') { "ERROR" } else { "WARN" }) }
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
    if ($Bytes -ge 1e9) { return ('{0:N1} GB' -f ($Bytes / 1e9)) }
    return ('{0:N0} MB' -f ($Bytes / 1e6))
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
        if ($line -match '^\|\s*(\d+)\s*\|\s*\[(?<title>[^\]]+)\]\([^)]*\)\s*\|\s*(?<id>[A-Za-z0-9._-]+)\s*\|\s*(?<quant>[^|]+?)\s*\|\s*(?<size>[^|]+?)\s*\|\s*(?<params>[^|]+?)\s*\|\s*(?<ctx>[^|]+?)\s*\|\s*\[(?<pub>[^\]]+)\]\([^)]*\)\s*\|\s*(?<files>[^|]+?)\s*\|\s*(?<date>[^|]+?)\s*\|') {
            $id = $matches['id']
            $tableRows[$id] = [pscustomobject]@{
                No        = [int]$matches[1]
                Title     = $matches['title'].Trim()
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
        [pscustomobject]@{ No = 1; Title = 'Qwen4 35B-A3B (IQ4_XS)'; Id = 'qwen4-35b-a3b'; Quant = 'UD-IQ4_XS'; Size = '32.0 GB'; Params = '35B (3B active)'; Context = '262K'; Publisher = 'unsloth'; Date = '';
            Files = @(
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00002-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-BF16.gguf') },
        [pscustomobject]@{ No = 2; Title = 'Qwen4 35B-A3B Abliterated (IQ4_XS)'; Id = 'qwen4-35b-a3b-abliterated'; Quant = 'UD-IQ4_XS'; Size = '32.0 GB'; Params = '35B (3B active)'; Context = '262K'; Publisher = 'SC117'; Date = '';
            Files = @(
                'https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-abliterated-UD-IQ4_XS-00001-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q4_K_XL/Qwen4-35B-A3B-UD-Q4_K_XL-00002-of-00002.gguf',
                'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-BF16.gguf') }
    )
}

function Test-ModelInstalled {
    # A model counts as installed when its trunk view and expert pack are already prepared.
    param([string]$RootDir, [string]$Id)
    $trunk = Join-Path $RootDir ('Strata-data\models\' + $Id + '\trunk40-' + $Id + '.gguf')
    $pack  = Join-Path $RootDir ('Strata-data\packs\' + $Id + '\native_experts.txt')
    return (Test-Path -LiteralPath $trunk) -and (Test-Path -LiteralPath $pack)
}

function Set-AllModelsContext {
    # Rewrites --max-context in EVERY run config of every installed model (all build folders),
    # so one -Context value applies to all models, not only the ones selected for this run.
    param([string]$RootDir, [int]$ContextTokens)
    $modelsDir = Join-Path $RootDir 'Strata-data\models'
    if (-not (Test-Path -LiteralPath $modelsDir)) { return 0 }
    $builds = @(Get-ChildItem -LiteralPath $RootDir -Directory -Filter 'Strata-*-avx-cuda-*' -ErrorAction SilentlyContinue)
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
    $builds = @(Get-ChildItem -LiteralPath $RootDir -Directory -Filter 'Strata-*-avx-cuda-*' -ErrorAction SilentlyContinue)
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
            Write-Host '  Model no(s) (with commas), [A] all, [R] reinstall, [S] skip the models:' -ForegroundColor Cyan -NoNewline
            $line = [Console]::ReadLine()
            if ($null -eq $line) { throw 'No input available (the console is closed or redirected). Use -Model to select the models.' }
            $answer = ([string]$line).Trim()
            $skipModels = $false
            $reinstallPick = $false
            if ([string]::IsNullOrWhiteSpace($answer)) {
                # no default: an empty answer is not a choice
                Write-Host '  Type a number, several numbers separated by commas, A, R or S.' -ForegroundColor Red
                continue
            }
            if ($answer -match '^(skip|s)$') {
                # [S] skip: Strata AVX is prepared without models; models are added by running the installer again
                $skipModels = $true
                $selected = @()
                Write-Host ''
                Write-Host '  No models now: only Strata AVX (engine, tools, tray menu) is prepared.' -ForegroundColor Yellow
                Write-Host '  Add models later: run this installer again or use "Configure Strata AVX" in the tray menu.' -ForegroundColor Yellow
            } elseif ($answer -match '^(all|a|\*)$') {
                $selected = $Models
            } elseif ($answer -match '^(r|reinstall)$') {
                # [R] reinstall: every model of the list that is already installed is set up again
                # (the files on disk are re-verified, the trunk view and the expert pack are rebuilt)
                $already = @($Models | Where-Object { Test-ModelInstalled -RootDir $Root -Id $_.Id })
                if ($already.Count -eq 0) {
                    Write-Host '  No installed model found in the list - installing every model instead.' -ForegroundColor Yellow
                    $selected = $Models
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
                    $hit = $Models | Where-Object { ($_.No.ToString() -eq $token) -or ($_.Id -ieq $token) }
                    if ($hit) { $selected += $hit } else { $valid = $false; break }
                }
            }
            if (-not $valid -or ($selected.Count -eq 0 -and -not $skipModels)) {
                Write-Host '  Invalid selection. Type a number from the list, several numbers separated by commas, A, R or S.' -ForegroundColor Red
                continue
            }
            # free space for what was chosen: 18 GB for CUDA and the engine plus the downloads
            # (a reinstall only re-verifies the files that are on disk)
            if ($FreeGb -ge 0 -and -not $Force) {
                $sum = 0.0
                if (-not $reinstallPick) { foreach ($sm in $selected) { $sum += [double]($sm.Size -replace '[^\d.]', '') } }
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
        return @($selected | Sort-Object No -Unique)
    }
    # -Model parameter
    $selected = @()
    if ($Selector -match '^(all|both|\*)$') { return $Models }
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
        Quant = 'custom'; Size = ('{0:N1} GB' -f ($totalBytes / 1e9)); Params = 'n/a'; Context = 'n/a'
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
            if ($buildName -match '^Strata-(.+?)-avx-cuda-') { $hj.sw | Add-Member -NotePropertyName strata -NotePropertyValue $Matches[1] -Force }
            if ($bm.quant) { $hj.model | Add-Member -NotePropertyName quant -NotePropertyValue ([string]$bm.quant) -Force }
        }
        $hj | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $hjPath -Encoding UTF8
    } catch { Write-Log ('hardware.json update failed: {0}' -f $_.Exception.Message) }
    $argLine = ('-NoProfile -ExecutionPolicy Bypass -NoExit -Command "& ''{0}'' ''{1}'' --port {2}"' -f $py, $script_, $st.Info.Port)
    Start-Process -FilePath $script:PsExe -ArgumentList $argLine -WorkingDirectory (Split-Path -Parent $script_)
    Write-Log 'Benchmark started.'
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
    $builds = @(Get-ChildItem -LiteralPath $rootDir -Directory -Filter 'Strata-*-avx-cuda-*' -ErrorAction SilentlyContinue)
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
    return $changed
}

function Get-ConfiguredContext {
    # --max-context of the first run config found in the menu manifest
    foreach ($m in @($script:M.models)) {
        try {
            $j = Get-Content -LiteralPath ([string]$m.config) -Raw -Encoding UTF8 | ConvertFrom-Json
            $a = @($j.args)
            $i = [Array]::IndexOf($a, '--max-context')
            if ($i -ge 0 -and ($i + 1) -lt $a.Count) { return [int]$a[$i + 1] }
        } catch { }
    }
    return 131072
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
    $verLine1 = 'Strata AVX version: ' + [string]$script:M.version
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
    $installed = @(Get-ChildItem -LiteralPath $modelsRoot -Directory | Where-Object { $_.Name -ne '_shared' } | Sort-Object Name | ForEach-Object { $_.Name })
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
    foreach ($id in $checked) {
        try {
            foreach ($p in @((Join-Path $modelsRoot $id), (Join-Path (Join-Path $dataDir 'packs') $id))) {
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
function Invoke-TrayMode {
    $created = $false
    $script:TrayMutex = New-Object System.Threading.Mutex($true, $script:MutexName, [ref]$created)
    if (-not $created) { return }

    $script:M = Read-Manifest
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

    $miTitle = New-MenuItem 'Strata AVX Installer'
    try { $miTitle.Font = New-Object System.Drawing.Font($miTitle.Font, [System.Drawing.FontStyle]::Bold) } catch { }
    $ti = New-IconObject ([string]$script:M.icon) 16
    if ($ti) { try { $miTitle.Image = $ti.ToBitmap() } catch { } }
    $miVer = New-MenuItem ('Version {0}' -f $script:M.version)
    $strataVerText = if ($script:M.strataTag) { ([string]$script:M.strataTag).TrimStart('v') } else { '(version unknown)' }
    $enginePart = if ($script:M.PSObject.Properties['engine'] -and [string]$script:M.engine) { ' - Engine v' + ([string]$script:M.engine).TrimStart('v') } else { '' }
    $miBase = New-MenuItem ('Strata v{0}{1}' -f $strataVerText, $enginePart)
    $miBase.Add_Click({ try { Start-Process ([string]$script:M.strataUrl) } catch { } })
    [void]$menu.Items.Add($miTitle)
    [void]$menu.Items.Add($miVer)
    [void]$menu.Items.Add($miBase)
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

    $tags = @('[MODEL]', '[CHAT]', '[API]', '[CONTEXT]', '[IMAGES]', '[WEB]', '[FILES]')
    $info = @{}
    foreach ($t in $tags) {
        $i = New-MenuItem ('{0,-12}N/A' -f $t)
        $i.Font = $mono
        # [CONTEXT] is the only info item that stays clickable: it opens the context chooser (128K ... 1M)
        $i.Enabled = ($t -eq '[CONTEXT]')
        $info[$t] = $i
        [void]$menu.Items.Add($i)
    }
    [void]$menu.Items.Add((New-MenuSep))

    $miStop   = New-MenuItem 'Stop running LLM model'
    $miBench  = New-MenuItem 'Run LLM Benchmark'
    $miRemove = New-MenuItem 'Remove installed models...'
    $miStop.Enabled = $false; $miBench.Enabled = $false
    [void]$menu.Items.Add($miStop)
    [void]$menu.Items.Add($miBench)
    [void]$menu.Items.Add($miRemove)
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
    $miSupport = New-MenuItem 'About / Support this project'
    $miSupport.Add_Click({ try { Show-SupportDialog } catch { Write-Log ('Support dialog failed: {0}' -f $_.Exception.Message) } })
    [void]$menu.Items.Add($miSupport)
    [void]$menu.Items.Add((New-MenuSep))
    $miStartup = New-MenuItem 'Startup with Windows (ON)'
    $miExit = New-MenuItem 'Exit'
    [void]$menu.Items.Add($miStartup)
    [void]$menu.Items.Add($miExit)
    $script:TrayIcon.ContextMenuStrip = $menu

    $script:Menu = @{ Info = $info; Stop = $miStop; Bench = $miBench; Startup = $miStartup; Models = $modelItems }

    $refresh = {
        try {
            $st = Get-ModelState
            $script:LastState = $st
            $inf = $script:Menu.Info
            $r = $st.Ready
            foreach ($t in @($inf.Keys)) { if ($t -ne '[CONTEXT]') { $inf[$t].Enabled = $r } }
            if ($r) {
                $port = $st.Info.Port
                $e = $st.Entry
                $name = if ($e) { [string]$e.title } else { [string]$st.Info.Id }
                $ctx = Format-Context $st.Info.Context
                $img = if ($e) { if ($e.images) { 'On' } else { 'Off' } } else { 'N/A' }
                $web = if ($e) { if ($e.web) { 'On (fetches pages by address)' } else { 'Off' } } else { 'N/A' }
                $fil = if ($e) { if ($e.filesDir) { '{0} (read and write)' -f $e.filesDir } else { 'Off' } } else { 'N/A' }
                $v = @{ '[MODEL]' = $name; '[CHAT]' = ('http://127.0.0.1:{0}/' -f $port); '[API]' = ('http://127.0.0.1:{0}/v1' -f $port)
                        '[CONTEXT]' = $ctx; '[IMAGES]' = $img; '[WEB]' = $web; '[FILES]' = $fil }
            } else {
                $m0 = if ($st.Loading) { if ($script:Starting) { 'Loading: {0}' -f $script:Starting } else { 'Loading ...' } } else { 'Not Loaded' }
                $v = @{ '[MODEL]' = $m0; '[CHAT]' = 'N/A'; '[API]' = 'N/A'; '[CONTEXT]' = 'N/A'; '[IMAGES]' = 'N/A'; '[WEB]' = 'N/A'; '[FILES]' = 'N/A' }
            }
            foreach ($t in @($inf.Keys)) { $inf[$t].Text = ('{0,-12}{1}' -f $t, $v[$t]) }
            $script:Menu.Stop.Enabled = ($st.Ready -or $st.Loading)
            $script:Menu.Bench.Enabled = $st.Ready
            foreach ($mi in $script:Menu.Models) {
                $mi.Checked = ($st.Ready -and $st.Entry -and [string]$st.Entry.id -eq [string]$mi.Tag.id)
            }
            $script:Menu.Startup.Text = if (Test-AutostartEnabled) { 'Startup with Windows (ON)' } else { 'Startup with Windows (OFF)' }
        } catch { Write-Log ('Menu refresh failed: {0}' -f $_.Exception.Message) }
    }
    $menu.Add_Opening($refresh)

    $info['[CHAT]'].Add_Click({ try { if ($script:LastState.Ready) { Start-Process ('http://127.0.0.1:{0}/' -f $script:LastState.Info.Port) } } catch { } })
    $info['[API]'].Add_Click({
        try {
            if ($script:LastState.Ready) {
                [System.Windows.Forms.Clipboard]::SetText(('http://127.0.0.1:{0}/v1' -f $script:LastState.Info.Port))
                $script:TrayIcon.ShowBalloonTip(2000, 'Strata AVX Installer', 'The API address was copied to the clipboard.', [System.Windows.Forms.ToolTipIcon]::Info)
            }
        } catch { }
    })
    $info['[CONTEXT]'].Add_Click({ try { Show-ContextChooser } catch { Write-Log ('Context chooser failed: {0}' -f $_.Exception.Message) } })
    $info['[FILES]'].Add_Click({
        try {
            $e = $script:LastState.Entry
            if ($e -and $e.filesDir -and (Test-Path -LiteralPath ([string]$e.filesDir))) { Start-Process -FilePath ([string]$e.filesDir) }
        } catch { }
    })
    $miTitle.Add_Click({ try { Start-Process ([string]$script:M.projectUrl) } catch { } })
    $miVer.Add_Click({ try { Start-Process ([string]$script:M.releaseUrl) } catch { } })
    $miStop.Add_Click({ try { Stop-Model } catch { Write-Log ('Stop failed: {0}' -f $_.Exception.Message) } })
    $miBench.Add_Click({ try { Start-Benchmark (Get-ModelState) } catch { Write-Log ('Benchmark failed: {0}' -f $_.Exception.Message) } })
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
    param([string]$TrayDir, [string]$IconPath, $Entries, [string]$StrataTag = '', [string]$EngineVersion = '', [string]$HfIcon = '', [hashtable]$DbNoMap = @{})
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
                if (Test-Path -LiteralPath ([string]$o.config)) { $models += $o }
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
    $manifest = [ordered]@{
        version    = $ScriptVersion
        projectUrl = $repoBase
        releaseUrl = ($repoBase + '/releases/latest')
        strataTag  = $strataTag
        strataUrl  = $strataUrl
        engine     = $engineVer
        installer  = $PSCommandPath
        icon       = $(if ($IconPath) { $IconPath } else { '' })
        hfIcon     = $(if ($HfIcon) { $HfIcon } else { '' })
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
    $builds = @(Get-ChildItem -LiteralPath $RootDir -Directory -Filter 'Strata-*-avx-cuda-*' -ErrorAction SilentlyContinue)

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

function Remove-OldBuildFolders([string]$RootDir, [string]$CurrentDir) {
    # Asks once, then deletes every other build folder, its running processes and shortcuts that point to it.
    $old = @(Get-ChildItem -LiteralPath $RootDir -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^Strata-\d+(\.\d+)+-avx-cuda-\d+(\.\d+)+$' -and $_.FullName -ne $CurrentDir })
    if ($old.Count -eq 0) { return }
    Write-Host ''
    Write-Host '  Previous version(s):' -ForegroundColor Yellow
    foreach ($d in $old) {
        $bytes = (Get-ChildItem -LiteralPath $d.FullName -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
        Write-Host ('    {0}  ({1})' -f $d.FullName, (Format-Size ([double]$bytes))) -ForegroundColor White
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
                @('powershell.exe', 'cmd.exe', 'python.exe', 'strata.exe', 'strata-vision.exe') -contains $_.Name -and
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
        Write-Status warn 'AVX build' 'No AVX2: the engine is compiled on this PC for AVX (STRATA_ISA_FLOOR=avx), once. The CPU share of the experts runs slower than on an AVX2 CPU.'
    }

    $smi = Get-NvidiaSmi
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
    if ($gpuArch -lt 75) {
        Write-Status fail 'GPU' ('{0}, compute capability {1}: this build needs sm_75 (RTX 20xx) or newer' -f $gpuName, $gpuCap)
        $problems++
    } else {
        Write-Status pass 'GPU' ('{0}, {1} GB VRAM' -f $gpuName, $gpuMemGb) -TextColor White -Detail ('Compute Capability {0}, Driver {1}' -f $gpuCap, $driver)
    }
    if ($gpuCount -gt 1) { Write-Status warn 'GPUs' ('{0} NVIDIA GPUs found; GPU 0 is used' -f $gpuCount) }
    if ($gpuMemGb -lt 11) { Write-Status warn 'VRAM' 'Less than 12 GB: the model still runs, more experts stay in RAM (slower)' }

    $ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
    if ($ramGb -lt 24) { Write-Status warn 'RAM' ('{0} GB - about 20 GB of experts are kept in RAM, 32 GB or more is recommended' -f $ramGb) }
    else { Write-Status pass 'RAM' ('{0} GB' -f $ramGb) }

    try {
        $pcie = (& $smi '--query-gpu=pcie.link.gen.gpumax,pcie.link.gen.hostmax,pcie.link.width.current' '--format=csv,noheader,nounits' | Select-Object -First 1) -split ',' | ForEach-Object { $_.Trim() }
        $gen = [math]::Min([int]$pcie[0], [int]$pcie[1])
        if ([int]$pcie[2] -lt 8) { Write-Status warn 'PCIe' ('Gen {0} x{1}: a narrow link slows the expert transfers' -f $gen, $pcie[2]) }
        else { Write-Status pass 'PCIe' ('Gen {0} x{1} (card supports Gen {2}, board Gen {3})' -f $gen, $pcie[1], $pcie[0], $pcie[1]) }
    } catch { Write-Status info 'PCIe' 'Not readable on this driver (skipped)' }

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
    Write-Wrapped ('Folders: {0}\Strata-<version>-avx-cuda-<cuda> and {1}' -f $rootFull, (Join-Path $rootFull 'Strata-data')) 2 'Gray'

    if ($problems -gt 0 -and -not $Force) { throw 'Hardware check failed (see above). Use -Force to continue anyway.' }

    Wait-Screen

    # =========================================================
    Show-ScreenTitle '3' '7' 'MODEL DATABASE AND SELECTION'
    # =========================================================

    if ($Update) {
        $wanted = @(Get-InstalledModels $rootFull)
        if ($wanted.Count -eq 0) { throw "Update: no installed models were found under $rootFull\Strata-data\models." }
        # menu tags: models keep the tag saved in tray.json; older installs get their database
        # number, and models outside the list the first free letter (A, B, C ...)
        $dbNoMap = @{}
        try { foreach ($dm in @(Get-ModelDatabase -Url $modelDbUrl)) { $dbNoMap[$dm.Id] = [int]$dm.No } } catch { }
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
        $models = Get-ModelDatabase -Url $modelDbUrl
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

    # space needed for the chosen models (the chooser already re-asks when it does not fit; this also covers -Model, -Auto and -Update)
    $sizeSum = ($wanted | ForEach-Object { [double]($_.Size -replace '[^\d.]', '') } | Measure-Object -Sum).Sum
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

    # =========================================================
    Show-ScreenTitle '4' '7' 'CONTEXT WINDOW'
    # =========================================================

    # -Context on the command line, or the answer to the question below, applies to ALL installed models
    $contextForAll = $script:BoundParams.ContainsKey('Context')
    if ($script:SkipModels) {
        Write-Status pass 'Context' 'Not set now: it is asked when models are installed'
        Write-Host ''
    } elseif (-not $contextForAll -and -not $Update -and -not $Yes -and -not $Auto) {
        $currentContext = Get-CurrentContext $rootFull
        $Context = Select-ContextSize $(if ($currentContext -gt 0) { $currentContext } else { 131072 })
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
        Write-Wrapped 'Plan: build Strata for AVX + CUDA, without models (add them later by running the installer again).' 2 'White'
    } else {
        Write-Wrapped ('Plan: build Strata for AVX + CUDA, then set up: {0} model(s).' -f @($wanted).Count) 2 'White'
    }
    if (-not $Yes -and -not $Auto -and -not $Update) {
        Write-Host ''
        Write-Host '  [ENTER]  - press to Start' -ForegroundColor Green
        Write-Host '  [Ctrl+C] - press to Cancel' -ForegroundColor Yellow
        [void][Console]::ReadLine()
    }

    if ($Yes -or $Update) { Wait-Screen }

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

    $cudaList = @(Find-Cuda)
    if ($CudaVersion -eq 'latest') {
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

    # =========================================================
    Show-ScreenTitle '6' '7' 'STRATA SOURCES, ENGINE AND ENVIRONMENT'
    # =========================================================

    if ($StrataVersion -eq 'latest') {
        $tags = @()
        foreach ($l in (& git ls-remote --tags --refs $StrataRepo)) {
            if ($l -match 'refs/tags/v(\d+\.\d+\.\d+(?:\.\d+)?)$') { $tags += [pscustomobject]@{ Tag = "v$($Matches[1])"; Ver = [version]$Matches[1] } }
        }
        if ($tags.Count -eq 0) { throw 'Could not read the Strata release tags from GitHub.' }
        $tag = ($tags | Sort-Object Ver | Select-Object -Last 1).Tag
    } else { $tag = 'v' + $StrataVersion.TrimStart('v') }
    $verLabel = $tag.TrimStart('v')
    $dir = Join-Path $rootFull ('Strata-{0}-avx-cuda-{1}' -f $verLabel, $cudaLabel)
    $terminal = Join-Path $dir 'terminal'
    $logDir = Join-Path $dir 'install-logs'
    Write-Status pass 'Release' "Strata $tag"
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

    # ---- engine
    $buildDir = Join-Path $dir 'build-q4lite'
    $strataExe = Join-Path $buildDir 'strata.exe'
    $infoFile = Join-Path $dir 'avx-build.json'
    $current = $false
    if ((Test-Path -LiteralPath $strataExe) -and (Test-Path -LiteralPath $infoFile) -and -not $Rebuild) {
        try {
            $info = Get-Content -LiteralPath $infoFile -Raw | ConvertFrom-Json
            if ($info.tag -eq $tag -and $info.cuda -eq $cudaLabel -and [int]$info.arch -eq $gpuArch) { $current = $true }
        } catch { }
    }
    $env:CUDA_PATH = $cuda.Path
    $env:Path = (Join-Path $cuda.Path 'bin') + ';' + (Join-Path $cuda.Path 'bin\x64') + ';' + $env:Path
    $vcvars = Join-Path $vs 'VC\Auxiliary\Build\vcvars64.bat'
    $jobs = $Jobs
    if ($jobs -le 0) { $jobs = [math]::Max(2, [math]::Min(12, [Environment]::ProcessorCount)) }
    if ($current) {
        Write-Status pass 'Engine' 'Already built for this Strata release, CUDA and GPU (use -Rebuild to compile again)'
    } else {
        if (Test-Path -LiteralPath $buildDir) { Remove-Item -LiteralPath $buildDir -Recurse -Force }
        Write-Status info 'Compile' ('Configuring (GPU architecture sm_{0}) ...' -f $gpuArch)
        $cfgCmd = ('call "{0}" >nul && cd /d "{1}" && cmake -S engine -B build-q4lite -G Ninja -DCMAKE_BUILD_TYPE=Release -DSTRATA_ENABLE_CUDA=ON -DSTRATA_NATIVE_EXPERTS=ON -DSTRATA_Q6K_EXPERTS=ON -DSTRATA_BUILD_TESTS=OFF -DCMAKE_CUDA_ARCHITECTURES={2} -DSTRATA_GEOMETRY=q4_lite -DSTRATA_ISA_FLOOR=avx' -f $vcvars, $dir, $gpuArch)
        [void](Invoke-Tool -What 'configure' -CommandLine $cfgCmd -LogFile (Join-Path $logDir 'cmake-configure.log'))
        Write-Status pass 'Configure' 'Done'
        Write-Status info 'Compile' ('Building with {0} parallel jobs (a few minutes)' -f $jobs)
        $buildCmd = ('call "{0}" >nul && cd /d "{1}" && cmake --build build-q4lite --target strata -j {2}' -f $vcvars, $dir, $jobs)
        $span = Invoke-Tool -What 'compile' -CommandLine $buildCmd -LogFile (Join-Path $logDir 'cmake-build.log')
        Write-Status pass 'Compile' ('Done in {0:N0} min {1:N0} s' -f [math]::Floor($span.TotalMinutes), $span.Seconds)
        @{ tag = $tag; cuda = $cudaLabel; arch = $gpuArch; built = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content -LiteralPath $infoFile -Encoding ASCII
    }
    if (-not (Test-Path -LiteralPath $strataExe)) { throw 'strata.exe was not produced. See install-logs\cmake-build.log.' }
    $engineVersion = 'strata (version not readable)'
    try { $engineVersion = ((& $strataExe --version) | Select-Object -First 1).ToString().Trim() } catch { }
    Write-Status pass 'Engine' ('{0}' -f $engineVersion)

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
            $sources += @(Get-ChildItem -LiteralPath $appEngines -Directory | Where-Object { $_.Name -like '*windows-x86_64-cuda*' -and (Test-Path -LiteralPath (Join-Path $_.FullName 'strata-vision.exe')) } | Sort-Object Name -Descending | ForEach-Object { $_.FullName })
        }
        $sources += @(Get-ChildItem -LiteralPath $rootFull -Directory -Filter 'Strata-*-avx-cuda-*' -ErrorAction SilentlyContinue |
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
        # 3) the official engine package (the picture reader ships inside it): newest cuda13 asset of this release, then the release the engines come from
        if (-not (Get-ChildItem -LiteralPath $visionDir -Recurse -Filter 'strata-vision.exe' -ErrorAction SilentlyContinue) -and $release) {
            $cands = @()
            $best = @($release.assets | Where-Object { $_ -match '^strata-q4-lite-(\d+(?:\.\d+)+)-windows-x86_64-cuda-cuda13\.tar\.gz$' } |
                ForEach-Object { [pscustomobject]@{ Asset = $_; Ver = [version]$Matches[1] } } | Sort-Object Ver -Descending)
            foreach ($b1 in $best) { $cands += [pscustomobject]@{ Tag = $tag; Asset = $b1.Asset } }
            if ($release.engines_from -and $release.engine_version) {
                $cands += [pscustomobject]@{ Tag = [string]$release.engines_from; Asset = ('strata-q4-lite-{0}-windows-x86_64-cuda-cuda13.tar.gz' -f $release.engine_version) }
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

        if ($m.Local) {
            # update mode: the files on disk are used as they are, nothing is downloaded
            $entries = @(Get-ChildItem -LiteralPath $mDir -Filter '*.gguf' | Where-Object { $_.Name -notlike 'trunk40-*' } | Sort-Object Name |
                ForEach-Object { [pscustomobject]@{ Name = $_.Name; Size = $_.Length } })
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
            if (-not ($entries | Where-Object { $_.Name -match '^mmproj' })) {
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
                ($_.Name -notmatch '^mmproj') -and
                ($_.Name -ne $shard1Entry.Name) -and
                ($_.Name -match '(?i)(^|[^A-Za-z0-9])(ple|n-?gram|embed(d|ed|ding)?)([^A-Za-z0-9]|$)')
            } | Select-Object -First 1
        }
        if (-not $pleEntry) { $pleEntry = $shard1Entry }
        $mmprojEntry = $entries | Where-Object { $_.Name -match '^mmproj' } | Select-Object -First 1
        if ($m.PleName) { $hit = $entries | Where-Object { $_.Name -eq $m.PleName } | Select-Object -First 1; if ($hit) { $pleEntry = $hit } }
        if ($m.MmprojName) { $hit = $entries | Where-Object { $_.Name -eq $m.MmprojName } | Select-Object -First 1; if ($hit) { $mmprojEntry = $hit } }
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

        # trunk view
        $trunkOk = $m.Local -or ((Test-Path -LiteralPath $trunkPath) -and ((Get-Item -LiteralPath $trunkPath).Length -gt 0) -and ((Get-Item -LiteralPath $trunkPath).LastWriteTime -ge (Get-Item -LiteralPath $shard1Path).LastWriteTime))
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
        $cfg['gpu'] = 0
        $cfg['gpus_asked'] = $true
        $cfg['shape_title'] = $m.Title
        $cfg['lib_dirs'] = @((Join-Path $cuda.Path 'bin\x64'), (Join-Path $cuda.Path 'bin') | Where-Object { Test-Path -LiteralPath $_ })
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

        # hardware.json for strata_benchmark.py (sw and model parts; hardware itself is auto-detected)
        New-Item -ItemType Directory -Force -Path $filesDir | Out-Null
        @{
            sw    = @{ strata = $verLabel; engine = $engineVersion; installer = $ScriptVersion }
            model = @{ id = $strataModelName; quant = $m.Quant; context = $modelContext }
        } | ConvertTo-Json -Depth 5 | ForEach-Object {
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
    Write-Status pass 'Folder' ('{0} (files shared with the models)' -f $filesDir)
    $launcherPath = Join-Path $dir 'launch.ps1'
    [IO.File]::WriteAllText($launcherPath, $LauncherSource, (New-Object System.Text.UTF8Encoding($false)))
    Write-Status pass 'Launcher' $launcherPath

    $desktop = [Environment]::GetFolderPath('Desktop')
    $iconDir = Join-Path $dataDir 'icons'
    New-Item -ItemType Directory -Force -Path $iconDir | Out-Null
    $iconBase = 'https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/assets/'
    $iconAliases = @{ hy = 'tencent'; hunyuan = 'tencent'; inkling = 'thinkingmachines' }
    function Get-IconFile([string]$Name) {
        $target = Join-Path $iconDir ($Name + '.ico')
        if (Test-Path -LiteralPath $target) { return $target }
        try {
            Invoke-WebRequest -Uri ($iconBase + $Name + '.ico') -OutFile $target -UseBasicParsing -TimeoutSec 20 -ErrorAction Stop
            if ((Get-Item -LiteralPath $target).Length -lt 100) { Remove-Item -LiteralPath $target -Force; return $null }
            return $target
        } catch { Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue; return $null }
    }
    # icon: assets/<vendor>.ico from the repository (first letters of the model id / title),
    # else hugging-face.ico (strata.ico is reserved for the tray and its shortcuts)
    function Resolve-ModelIcon($Def) {
        $icon = $null
        foreach ($src in @($Def.Id, $Def.Title)) {
            $key = ([regex]::Match(([string]$src).ToLower(), '^[a-z]+')).Value
            if (-not $key) { continue }
            if ($iconAliases.ContainsKey($key)) { $key = $iconAliases[$key] }
            $icon = Get-IconFile $key
            if ($icon) { break }
        }
        if (-not $icon) { $icon = Get-IconFile 'hugging-face' }
        return $icon
    }
    foreach ($s in $summary) {
        $linkName = '{0} AVX CUDA {1}' -f $s.Def.Title, $cudaLabel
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

    # ---- benchmark script and the notification-area (tray) menu
    $benchPath = Join-Path $filesDir 'strata_benchmark.py'
    $benchContent = Get-RemoteText -Url $benchmarkUrl
    if ($benchContent) {
        [IO.File]::WriteAllText($benchPath, ($benchContent -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))
        Write-Status pass 'Benchmark' ('{0} (from the repository, editable there)' -f $benchPath)
    } else {
        [IO.File]::WriteAllText($benchPath, ($BenchmarkSource -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))
        Write-Status warn 'Benchmark' ('Repository copy unavailable ({0}): using the built-in copy' -f $script:LastDownloadError)
    }
    $trayNote = ''
    $trayResult = $null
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
            }
        }
        try {
            $engineNum = [regex]::Match([string]$engineVersion, '\d+(?:\.\d+)+').Value
            $trayResult = Install-StrataTray -TrayDir (Join-Path $dataDir 'tray') -IconPath (Get-IconFile 'strata') -Entries $entries -StrataTag $tag -EngineVersion $engineNum -HfIcon (Get-IconFile 'hugging-face') -DbNoMap $dbNoMap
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
    Write-Host ('    Engine          ' + $engineVersion + '  (CUDA ' + $cudaLabel + ', sm_' + $gpuArch + ', AVX)') -ForegroundColor White
    foreach ($s in $summary) { Write-Host ('    Start (Desktop) ' + $s.Bat) -ForegroundColor Cyan }
    if ($trayNote) { Write-Host ('    Tray menu       ' + $trayNote) -ForegroundColor Cyan }
    Write-Host ''
    Write-Host ('    Installer time  {0:N0} min {1:N0} s' -f [math]::Floor($total.TotalMinutes), $total.Seconds) -ForegroundColor DarkGray
    Write-Host ('    Only one model can run at a time (port ' + $Port + ').') -ForegroundColor DarkGray
    Write-Host '  ======================================================================' -ForegroundColor Green

    Show-FinalSummary
    if ($Update -and -not $Auto) {
        # keep the old build while the tray menu may still point to it
        if ($NoTray -or $trayResult) { Remove-OldBuildFolders -RootDir $rootFull -CurrentDir $dir }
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
    Write-Log "Unhandled error: $($_.Exception.Message)" -Type "ERROR"
    Write-Host ''
    Write-Status fail 'Error' $_.Exception.Message
    Write-Wrapped 'Logs: <build folder>\install-logs. The script can be run again: finished steps are skipped and downloads resume.' 25 'DarkGray'
    if ($Auto) { exit 1 }
    Write-Host "`n Press any key..." -ForegroundColor Gray
    $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
    Show-FinalCredits
    exit 1
}