<#
.SYNOPSIS
    Runs the Strata AVX benchmark several times on EVERY built Strata version and writes strata-performance.md.

.DESCRIPTION
    For every build folder  <Root>\Strata-<version>-avx-<cuda|hip>-<x>  (oldest first):
      1. starts the model of that build (launch.ps1 + <ModelId>.json, the same way as the tray menu does),
      2. waits until the server answers,
      3. runs strata_benchmark.py -Runs times in a row (--no-publish: nothing is sent anywhere),
      4. stops the server.
    The benchmark itself keeps its folders in  <Root>\Strata-data\files\benchmark-results\<stamp>-<model>.
    When all builds are done, the mean of the runs of every version is written to
        <Root>\Strata-data\files\strata-performance.md
    (same table as data/strata-performance.md of the Strata-AVX-Installer repository; upload it there by hand)
    and the details (every run, min, max, standard deviation) to
        <Root>\Strata-data\files\performance-run\details.csv

    The run can be interrupted (Ctrl+C) and started again: finished runs are kept in
    <Root>\Strata-data\files\performance-run\state.json and are not repeated (use -Fresh to start over).

    Leave the PC idle while it runs: other load lowers the results.

.PARAMETER Root
    Installation root. Default: C:\AI

.PARAMETER ModelId
    Model to test (id of the run config <build>\<ModelId>.json). Default: qwen4-35b-a3b

.PARAMETER Runs
    Benchmark runs per version. Default: 5

.PARAMETER Mode
    Benchmark mode passed as --mode (quick or full). Default: quick

.PARAMETER Versions
    Only these Strata versions, e.g. -Versions 0.2.33,0.2.36.1. Default: every build found.

.PARAMETER Port
    Server port. Default: 8080

.PARAMETER Benchmark
    Path of strata_benchmark.py. Default: <Root>\Strata-data\files\strata_benchmark.py

.PARAMETER ExpectedBenchmark
    Benchmark version the script was written for (a different one only gives a warning). Default: 1.4.1

.PARAMETER ReadyTimeoutMin
    Minutes to wait for a model to load. Default: 10

.PARAMETER Reference
    Run config used as the template for ALL versions (default: <ModelId>.json of the newest build that has one).
    Older builds usually have no such file; the test config of every build is this template with only exe, cwd, log,
    lib_dirs and port replaced (written to <Root>\Strata-data\files\performance-run\configs, the builds are not changed).

.PARAMETER WarmupRuns
    Benchmark runs made right after the model has started and DISCARDED (the first runs after a start are slower: file cache,
    GPU clocks). Default: 2

.PARAMETER CooldownSec
    Pause between two runs, seconds. Default: 10

.PARAMETER StopRunning
    Stop a model that already listens on the port (otherwise the script stops with a message).

.PARAMETER Fresh
    Forget finished runs of the selected builds and measure them again.

.PARAMETER DryRun
    Only list the detected builds, check the benchmark and the run configs, then exit.
#>
[CmdletBinding()]
param(
    [string]$Root = 'C:\AI',
    [string]$ModelId = 'qwen4-35b-a3b',
    [ValidateRange(1, 50)][int]$Runs = 5,
    [string]$Mode = 'quick',
    [string[]]$Versions = @(),
    [int]$Port = 8080,
    [string]$Benchmark = '',
    [string]$ExpectedBenchmark = '1.4.1',
    [int]$ReadyTimeoutMin = 10,
    [string]$Reference = '',
    [int]$CooldownSec = 10,
    [ValidateRange(0, 10)][int]$WarmupRuns = 2,
    [switch]$StopRunning,
    [switch]$Fresh,
    [switch]$DryRun
)

# v1.0.2 - engine crash detection:
#   - the benchmark writes the engine error into samples[] (field "error") and leaves score.*_8k = null;
#     results[] only contains the sizes that completed, so the 8k error is NOT in results[].
#   - the benchmark can exit with code 0 even when the engine returned HTTP 400 (illegal memory access),
#     so results.json alone is not enough; the benchmark log is checked as well.
#   - a warm-up run that hits an engine crash aborts that version (the engine is broken for the 8k prompt).
#   - Test-ServerAlive checks /v1/models (not just the TCP port): after a CUDA illegal memory access the port
#     stays open but the engine is dead.

$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
$env:PYTHONUTF8 = '1'
$env:PYTHONIOENCODING = 'utf-8'

# ---------------------------------------------------------------- output helpers
function Say([string]$Kind, [string]$Text) {
    $map = @{
        pass = @('[PASS]', 'Green'); warn = @('[WARN]', 'Yellow'); fail = @('[FAIL]', 'Red'); info = @('[ .. ]', 'Cyan')
    }
    Write-Host '  ' -NoNewline
    Write-Host $map[$Kind][0] -ForegroundColor $map[$Kind][1] -NoNewline
    Write-Host ('  ' + $Text) -ForegroundColor $(if ($Kind -eq 'fail') { 'Red' } elseif ($Kind -eq 'warn') { 'Yellow' } else { 'Gray' })
}
function F1([double]$v) { return $v.ToString('0.0', $inv) }

# ---------------------------------------------------------------- paths
$Root = $Root.TrimEnd('\')
$dataDir = Join-Path $Root 'Strata-data'
$filesDir = Join-Path $dataDir 'files'
if (-not $Benchmark) { $Benchmark = Join-Path $filesDir 'strata_benchmark.py' }
$runDir = Join-Path $filesDir 'performance-run'
$logDir = Join-Path $runDir 'logs'
$cfgDir = Join-Path $runDir 'configs'
$stateFile = Join-Path $runDir 'state.json'
$resultsDir = Join-Path (Split-Path -Parent $Benchmark) 'benchmark-results'   # the default --out of the benchmark (next to the script)
$mdFile = Join-Path $filesDir 'strata-performance.md'
$detailsFile = Join-Path $runDir 'details.csv'
$psExe = (Get-Process -Id $PID).Path

Write-Host ''
Write-Host '  STRATA AVX - PERFORMANCE RUN' -ForegroundColor Cyan
Write-Host ('  ' + ('=' * 60)) -ForegroundColor Cyan
Write-Host ''

# ---------------------------------------------------------------- the benchmark script
if (-not (Test-Path -LiteralPath $Benchmark)) {
    Say fail ('Benchmark script not found: ' + $Benchmark + ' (run the installer once, it copies strata_benchmark.py there)')
    exit 1
}
$benchText = Get-Content -LiteralPath $Benchmark -Raw -Encoding UTF8
$benchVer = ''
$bm = [regex]::Match($benchText, '(?m)^BENCH_VERSION\s*=\s*"([^"]+)"')
if ($bm.Success) { $benchVer = $bm.Groups[1].Value }
if (-not $benchVer) { Say warn 'BENCH_VERSION not found in the benchmark script' }
elseif ($benchVer -ne $ExpectedBenchmark) { Say warn ('Benchmark {0} found, this script was written for {1}. Output format and options are checked below.' -f $benchVer, $ExpectedBenchmark) }
else { Say pass ('Benchmark ' + $benchVer + '  ' + $Benchmark) }

# ---------------------------------------------------------------- builds
$rxBuild = '^Strata-(\d+(?:\.\d+)+)-avx-(cuda|hip)-(.+)$'
$builds = @()
foreach ($d in @(Get-ChildItem -LiteralPath $Root -Directory -ErrorAction SilentlyContinue)) {
    $m = [regex]::Match($d.Name, $rxBuild)
    if (-not $m.Success) { continue }
    $ver = $m.Groups[1].Value
    $kind = $m.Groups[2].Value
    $target = $m.Groups[3].Value
    $runtime = if ($kind -eq 'hip') { 'ROCm ' + $target } else { 'CUDA ' + $target }
    $exe = Join-Path $d.FullName 'build-q4lite\strata.exe'
    if (-not (Test-Path -LiteralPath $exe)) {
        $found = @(Get-ChildItem -LiteralPath $d.FullName -Recurse -Filter 'strata.exe' -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch '\\terminal\\' } | Select-Object -First 1)
        if ($found.Count -gt 0) { $exe = $found[0].FullName }
    }
    $builds += [pscustomobject]@{
        Name = $d.Name; Dir = $d.FullName; Version = $ver; Ver = [version]$ver; Kind = $kind; Target = $target; Runtime = $runtime
        Exe = $exe; OwnConfig = (Join-Path $d.FullName ($ModelId + '.json')); Launcher = (Join-Path $d.FullName 'launch.ps1')
        Python = (Join-Path $d.FullName 'terminal\.venv\Scripts\python.exe'); ServerPy = (Join-Path $d.FullName 'terminal\serve\server.py')
        Config = ''; Cfg = $null; Engine = '?'; Problem = ''
        Selected = ($Versions.Count -eq 0 -or (@($Versions | ForEach-Object { $_.TrimStart('v') }) -contains $ver))
    }
}
$builds = @($builds | Sort-Object Ver, Name)
if ($builds.Count -eq 0) { Say fail ('No Strata build found in ' + $Root); exit 1 }
if (@($builds | Where-Object { $_.Selected }).Count -eq 0) { Say fail ('None of the requested versions ({0}) was found in {1}' -f ($Versions -join ', '), $Root); exit 1 }

New-Item -ItemType Directory -Force -Path $logDir | Out-Null
New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null

# ---- one REFERENCE run config for all versions.
$refPath = $Reference
$refBuild = $null
if (-not $refPath) {
    $withCfg = @(Get-ChildItem -LiteralPath $Root -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        $mm = [regex]::Match($_.Name, $rxBuild)
        $p = Join-Path $_.FullName ($ModelId + '.json')
        if ($mm.Success -and (Test-Path -LiteralPath $p)) { [pscustomobject]@{ Ver = [version]$mm.Groups[1].Value; Dir = $_.FullName; Name = $_.Name; Path = $p; Kind = $mm.Groups[2].Value; Target = $mm.Groups[3].Value } }
    } | Sort-Object Ver, Name -Descending)
    if ($withCfg.Count -gt 0) { $refPath = $withCfg[0].Path; $refBuild = $withCfg[0] }
}
if (-not $refPath -or -not (Test-Path -LiteralPath $refPath)) {
    Say fail ('No run config <{0}>.json in any build folder of {1}. Install the model once with the installer (-Model 1) or pass -Reference <config.json>.' -f $ModelId, $Root)
    exit 1
}
try { $refCfg = Get-Content -LiteralPath $refPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch { Say fail ('Reference config unreadable: ' + $_.Exception.Message); exit 1 }
foreach ($need in 'args', 'exe', 'model_name') {
    if (-not $refCfg.PSObject.Properties[$need]) { Say fail ('Reference config has no "' + $need + '": ' + $refPath); exit 1 }
}
Say pass ('Reference run config: ' + $refPath)
Say info ('  args: ' + (@($refCfg.args) -join ' '))
Say info ('  drafting={0}, images={1}, tools={2}, max-context in args: {3}' -f [string]$refCfg.drafting, [bool]$refCfg.vision, [bool]$refCfg.mcp_servers, $(
    $ai = [Array]::IndexOf(@($refCfg.args), '--max-context'); if ($ai -ge 0) { @($refCfg.args)[$ai + 1] } else { '?' }))
$refRuntimeTarget = ''
if ($refBuild) { $refRuntimeTarget = $refBuild.Target }

function Set-Prop($Obj, [string]$Name, $Value) { $Obj | Add-Member -NotePropertyName $Name -NotePropertyValue $Value -Force }

foreach ($b in $builds) {
    if (-not (Test-Path -LiteralPath $b.Exe)) { $b.Problem = 'strata.exe not found (build-q4lite)' }
    elseif (-not (Test-Path -LiteralPath $b.Launcher)) { $b.Problem = 'launch.ps1 missing' }
    elseif (-not (Test-Path -LiteralPath $b.Python)) { $b.Problem = 'Python environment missing' }
    elseif (-not (Test-Path -LiteralPath $b.ServerPy)) { $b.Problem = 'terminal\serve\server.py missing' }
    if ($b.Problem) { continue }
    try {
        $cfg = ConvertTo-Json -InputObject $refCfg -Depth 20 | ConvertFrom-Json
        Set-Prop $cfg 'exe' $b.Exe
        Set-Prop $cfg 'cwd' (Join-Path $b.Dir 'terminal')
        Set-Prop $cfg 'log' (Join-Path $logDir ($b.Name + '-server.log'))
        Set-Prop $cfg 'port' $Port
        if ($cfg.PSObject.Properties['lib_dirs'] -and $b.Kind -eq 'cuda' -and $refRuntimeTarget -and $refRuntimeTarget -ne $b.Target) {
            $mapped = @(@($cfg.lib_dirs) | ForEach-Object { ([string]$_) -replace ('v' + [regex]::Escape($refRuntimeTarget)), ('v' + $b.Target) })
            $existing = @($mapped | Where-Object { Test-Path -LiteralPath $_ })
            if ($existing.Count -gt 0) { Set-Prop $cfg 'lib_dirs' $existing } else { Say warn ('{0}: CUDA {1} folders not found, the reference CUDA libraries are used' -f $b.Version, $b.Target) }
        }
        $b.Config = Join-Path $cfgDir ($b.Name + '.json')
        [IO.File]::WriteAllText($b.Config, (ConvertTo-Json -InputObject $cfg -Depth 20), (New-Object System.Text.UTF8Encoding($false)))
        $b.Cfg = $cfg
    } catch { $b.Problem = 'test config could not be created: ' + $_.Exception.Message; continue }
    try {
        $oldPath = $env:PATH
        try {
            $env:PATH = ((@($b.Cfg.lib_dirs) | Where-Object { $_ }) -join ';') + ';' + $oldPath
            $ErrorActionPreference = 'Continue'
            $line = (& $b.Exe --version 2>&1 | Select-Object -First 1)
            $ErrorActionPreference = 'Stop'
            $em = [regex]::Match([string]$line, '\d+(?:\.\d+)+')
            if ($em.Success) { $b.Engine = $em.Value }
        } finally { $env:PATH = $oldPath; $ErrorActionPreference = 'Stop' }
    } catch { }
}
$usable = @($builds | Where-Object { -not $_.Problem })

Say info ('Builds found: {0}, model {1}, {2} runs each, mode {3}' -f $builds.Count, $ModelId, $Runs, $Mode)
foreach ($b in $builds) {
    if ($b.Problem) { Say warn ('{0,-10} skipped: {1}' -f $b.Version, $b.Problem) }
    else { Say pass ('{0,-10} engine {1,-8} {2,-10} config: {3}' -f $b.Version, $b.Engine, $b.Runtime, $(if (Test-Path -LiteralPath $b.OwnConfig) { 'own config exists, reference is used' } else { 'made from the reference' })) }
}
$toTest = @($usable | Where-Object { $_.Selected })
if ($toTest.Count -eq 0) { Say fail 'None of the selected builds is usable.'; exit 1 }
Say info ('To test now: {0} (the table is always built from all {1} builds found)' -f (($toTest | ForEach-Object { $_.Version }) -join ', '), $builds.Count)

# options the script depends on
$help = ''
try {
    $ErrorActionPreference = 'Continue'
    $help = (& $usable[0].Python $Benchmark --help 2>&1 | ForEach-Object { "$_" }) -join "`n"
} catch { } finally { $ErrorActionPreference = 'Stop' }
foreach ($opt in @('--port', '--no-publish', '--mode')) {
    if ($help -notmatch [regex]::Escape($opt)) {
        Say fail ('The benchmark does not list the option ' + $opt + ' in --help; this script cannot drive it safely (it would publish or prompt). Stopped.')
        exit 1
    }
}
Say pass 'The benchmark lists --port, --mode and --no-publish'

if ($DryRun) { Write-Host ''; Say info 'DryRun: nothing was started.'; exit 0 }

# ---------------------------------------------------------------- state (finished runs)
function Expand-StateItems($Obj) {
    $out = @()
    foreach ($x in @($Obj)) {
        if ($null -eq $x) { continue }
        if ($x -is [System.Array]) { $out += @(Expand-StateItems $x) } else { $out += $x }
    }
    return @($out)
}
function Read-State {
    if (-not (Test-Path -LiteralPath $stateFile)) { return @() }
    try { return @(Expand-StateItems (Get-Content -LiteralPath $stateFile -Raw -Encoding UTF8 | ConvertFrom-Json)) } catch { return @() }
}
$state = @(Read-State)
if ($Fresh) {
    $names = @($toTest | ForEach-Object { $_.Name })
    $state = @($state | Where-Object { $names -notcontains $_.build })
}
$state = @($state | Group-Object { '{0}|{1}' -f $_.build, $_.run } | ForEach-Object { $_.Group | Select-Object -Last 1 })
function Save-State { [IO.File]::WriteAllText($stateFile, (ConvertTo-Json -InputObject @($script:state) -Depth 6), (New-Object System.Text.UTF8Encoding($false))) }

# ---------------------------------------------------------------- server control
function Test-PortOpen([int]$P) {
    $c = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $c.BeginConnect('127.0.0.1', $P, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(500)) { try { $c.EndConnect($iar); return $true } catch { return $false } }
        return $false
    } catch { return $false } finally { $c.Close() }
}
function Get-ServerModel([int]$P) {
    try {
        $r = Invoke-RestMethod -Uri ('http://127.0.0.1:{0}/v1/models' -f $P) -TimeoutSec 3 -ErrorAction Stop
        $e = @($r.data)[0]
        if ($e -and $e.id) {
            $ctx = 0
            if ($e.context_length) { $ctx = [int]$e.context_length } elseif ($e.max_model_len) { $ctx = [int]$e.max_model_len }
            return [pscustomobject]@{ Id = [string]$e.id; Context = $ctx }
        }
    } catch { }
    return $null
}
function Test-ServerAlive([int]$P) {
    # v1.0.1: the server must still answer /v1/models with at least one model; a crash (e.g. CUDA illegal memory access)
    # leaves the port open but the engine dead, so a plain Test-PortOpen is not enough.
    try {
        $r = Invoke-RestMethod -Uri ('http://127.0.0.1:{0}/v1/models' -f $P) -TimeoutSec 5 -ErrorAction Stop
        return ($null -ne $r -and @($r.data).Count -gt 0)
    } catch { return $false }
}
function Stop-Server($Proc, [int]$P) {
    if ($Proc) { try { if (-not $Proc.HasExited) { & taskkill.exe /PID $Proc.Id /T /F 2>&1 | Out-Null } } catch { } }
    $deadline = (Get-Date).AddSeconds(40)
    while ((Test-PortOpen $P) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 500 }
    if (Test-PortOpen $P) {
        try {
            foreach ($c in (Get-NetTCPConnection -LocalPort $P -State Listen -ErrorAction Stop)) { & taskkill.exe /PID $c.OwningProcess /T /F 2>&1 | Out-Null }
        } catch { }
        $deadline = (Get-Date).AddSeconds(20)
        while ((Test-PortOpen $P) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 500 }
    }
    Start-Sleep -Seconds 3   # let the GPU memory be released
}

if (Test-PortOpen $Port) {
    if ($StopRunning) { Say info ('Port {0} is in use: stopping what listens there' -f $Port); Stop-Server $null $Port }
    if (Test-PortOpen $Port) { Say fail ('Port {0} is in use (a model is running?). Stop it first (tray menu or close its window), or use -StopRunning.' -f $Port); exit 1 }
}

# ---------------------------------------------------------------- driver and GPU (the same for all builds)
$driver = '?'; $gpuName = ''
try {
    $smi = (Get-Command nvidia-smi -ErrorAction Stop).Source
    $q = (& $smi '--query-gpu=name,driver_version' '--format=csv,noheader' | Select-Object -First 1)
    $parts = @(([string]$q) -split ',' | ForEach-Object { $_.Trim() })
    if ($parts.Count -ge 2) { $gpuName = $parts[0]; $driver = $parts[1] }
} catch { }
Say info ('GPU: {0}, driver {1}' -f $(if ($gpuName) { $gpuName } else { 'not detected' }), $driver)

# ---------------------------------------------------------------- hardware.json (the benchmark records the Strata version from it)
$hjPath = Join-Path (Split-Path -Parent $Benchmark) 'hardware.json'
function Set-HardwareJson([string]$Strata, [string]$Engine, [string]$ModelName, [int]$Context) {
    try {
        $hj = $null
        if (Test-Path -LiteralPath $hjPath) { try { $hj = Get-Content -LiteralPath $hjPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }
        if (-not $hj) { $hj = New-Object PSObject }
        foreach ($k in 'sw', 'model') { if (-not $hj.PSObject.Properties[$k]) { Add-Member -InputObject $hj -NotePropertyName $k -NotePropertyValue (New-Object PSObject) } }
        $hj.sw | Add-Member -NotePropertyName strata -NotePropertyValue $Strata -Force
        if ($Engine -and $Engine -ne '?') { $hj.sw | Add-Member -NotePropertyName engine -NotePropertyValue $Engine -Force }
        $hj.model | Add-Member -NotePropertyName id -NotePropertyValue $ModelName -Force
        if ($Context -gt 0) { $hj.model | Add-Member -NotePropertyName context -NotePropertyValue $Context -Force }
        [IO.File]::WriteAllText($hjPath, ($hj | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
    } catch { Say warn ('hardware.json not updated: ' + $_.Exception.Message) }
}

# ---------------------------------------------------------------- one benchmark run
function Invoke-BenchRun($Build, [string]$Index, [string]$ModelName) {
    $before = @{}
    if (Test-Path -LiteralPath $resultsDir) { foreach ($d in (Get-ChildItem -LiteralPath $resultsDir -Directory)) { $before[$d.Name] = $true } }
    $log = Join-Path $logDir ('{0}-run{1}.log' -f $Build.Name, $Index)
    $argList = @($Benchmark, '--port', [string]$Port, '--mode', $Mode, '--no-publish')
    Set-Content -LiteralPath $log -Value ('> ' + $Build.Python + ' ' + ($argList -join ' ')) -Encoding UTF8
    try {
        $ErrorActionPreference = 'Continue'
        & $Build.Python @argList 2>&1 | ForEach-Object {
            $l = "$_"
            Add-Content -LiteralPath $log -Value $l -Encoding UTF8
            if ($l.Trim()) { Write-Host ('        ' + $l) -ForegroundColor DarkGray }
        }
        $exit = $LASTEXITCODE
    } finally { $ErrorActionPreference = 'Stop' }

    # v1.0.2: the benchmark can exit with code 0 even when the engine returned HTTP 400 (illegal memory access).
    # Check the benchmark log first, independently of results.json.
    $benchLogText = ''
    try { $benchLogText = (Get-Content -LiteralPath $log -Raw -ErrorAction SilentlyContinue) } catch { }
    if ($benchLogText -match 'illegal memory access|PLE rows.{0,40}upload failed') {
        return [pscustomobject]@{ Ok = $false; Error = 'engine error during the benchmark (illegal memory access in PLE upload); see ' + $log; EngineCrash = $true; ServerDead = $true }
    }

    if ($exit -ne 0) {
        # v1.0.1: an engine crash makes the benchmark exit with code 2 and "The server lists no model".
        if ($benchLogText -match 'The server lists no model|Connection refused|HTTP 400') {
            return [pscustomobject]@{ Ok = $false; Error = ('engine stopped answering during the benchmark (exit {0}); see {1}' -f $exit, $log); EngineCrash = $true; ServerDead = $true }
        }
        return [pscustomobject]@{ Ok = $false; Error = ('the benchmark exited with code {0} (log: {1})' -f $exit, $log); EngineCrash = $false }
    }
    $new = @()
    if (Test-Path -LiteralPath $resultsDir) { $new = @(Get-ChildItem -LiteralPath $resultsDir -Directory | Where-Object { -not $before.ContainsKey($_.Name) } | Sort-Object LastWriteTime -Descending) }
    if ($new.Count -eq 0) { return [pscustomobject]@{ Ok = $false; Error = 'no new folder in benchmark-results'; EngineCrash = $false } }
    $rf = Join-Path $new[0].FullName 'results.json'
    if (-not (Test-Path -LiteralPath $rf)) { return [pscustomobject]@{ Ok = $false; Error = ('no results.json in ' + $new[0].FullName); EngineCrash = $false } }
    try { $res = Get-Content -LiteralPath $rf -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return [pscustomobject]@{ Ok = $false; Error = ('results.json unreadable: ' + $_.Exception.Message); EngineCrash = $false } }
    $dec = $null; $pre = $null
    if ($res.PSObject.Properties['score'] -and $res.score) { $dec = $res.score.decode_tps_8k; $pre = $res.score.prefill_tps_8k }
    if ($null -eq $dec -or $null -eq $pre) {
        # v1.0.2: the benchmark writes the engine error into samples[] (field "error") and leaves score.*_8k = null.
        # results[] only has the sizes that completed, so it does not contain the 8k error.
        $srvErr = ''
        foreach ($arrName in 'samples', 'results') {
            if ($res.PSObject.Properties[$arrName] -and $res.$arrName) {
                foreach ($rr in @($res.$arrName)) {
                    if ($rr -and $rr.PSObject.Properties['error'] -and $rr.error) { $srvErr = [string]$rr.error; break }
                    if ($rr -and $rr.PSObject.Properties['skipped'] -and $rr.skipped) { $srvErr = [string]$rr.skipped; break }
                }
            }
            if ($srvErr) { break }
        }
        if ($srvErr -match 'illegal memory access|PLE rows|HTTP 400') {
            return [pscustomobject]@{ Ok = $false; Error = ('engine error during the 8k test: ' + $srvErr); EngineCrash = $true; ServerDead = $true }
        }
        if ($srvErr) {
            return [pscustomobject]@{ Ok = $false; Error = ('8k test not completed: ' + $srvErr); EngineCrash = $false }
        }
        $keys = (@($res.PSObject.Properties | ForEach-Object { $_.Name }) -join ', ')
        return [pscustomobject]@{ Ok = $false; Error = ('results.json has no score.decode_tps_8k / prefill_tps_8k (top-level keys: {0}); the 8k test may have been skipped or the format changed' -f $keys); EngineCrash = $false }
    }
    $swStrata = ''
    if ($res.PSObject.Properties['sw'] -and $res.sw -and $res.sw.strata) { $swStrata = [string]$res.sw.strata }
    return [pscustomobject]@{
        Ok = $true; Decode = [double]$dec; Prefill = [double]$pre; Folder = $new[0].Name; SwStrata = $swStrata
        Driver = $(if ($res.PSObject.Properties['hw'] -and $res.hw -and $res.hw.driver) { [string]$res.hw.driver } else { '' })
        Gpu = $(if ($res.PSObject.Properties['hw'] -and $res.hw -and $res.hw.gpu) { [string]$res.hw.gpu } else { '' })
        EngineCrash = $false; ServerDead = $false
    }
}

# ---------------------------------------------------------------- main loop
$startAll = Get-Date
$lastContext = 0
$i = 0
foreach ($b in $toTest) {
    $i++
    $have = @($state | Where-Object { $_.build -eq $b.Name }).Count
    Write-Host ''
    Write-Host ('  [{0}/{1}] Strata {2}  ({3}, engine {4})' -f $i, $toTest.Count, $b.Version, $b.Runtime, $b.Engine) -ForegroundColor Cyan
    if ($have -ge $Runs) { Say pass ('{0} runs already done, skipped' -f $have); continue }

    $title = 'Strata performance run ' + $b.Version
    $argLine = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Config "{1}" -Title "{2}" -Version "{3}" -FilesDir "{4}" -Web "Off" -Port {5} -NoOpen' -f `
        $b.Launcher, $b.Config, $title, $b.Version, $filesDir, $Port
    $proc = $null
    try {
        Say info 'Starting the model ...'
        $proc = Start-Process -FilePath $psExe -ArgumentList $argLine -WorkingDirectory $b.Dir -WindowStyle Minimized -PassThru
        $deadline = (Get-Date).AddMinutes($ReadyTimeoutMin)
        $srv = $null
        while ((Get-Date) -lt $deadline) {
            if ($proc.HasExited) { break }
            $srv = Get-ServerModel $Port
            if ($srv) { break }
            Start-Sleep -Seconds 3
        }
        if (-not $srv) {
            if ($proc.HasExited) { Say fail ('The launcher closed (exit code {0}) before the server was ready. Version skipped.' -f $proc.ExitCode) }
            else { Say fail ('The model did not become ready within {0} min. Version skipped.' -f $ReadyTimeoutMin) }
            if (Test-Path -LiteralPath $b.Cfg.log) {
                Say info ('Last lines of ' + $b.Cfg.log + ':')
                foreach ($tl in @(Get-Content -LiteralPath $b.Cfg.log -Tail 8 -ErrorAction SilentlyContinue)) { Write-Host ('        ' + $tl) -ForegroundColor DarkGray }
            }
            continue
        }
        $lastContext = $srv.Context
        $expected = [string]$b.Cfg.model_name
        if ($expected -and $srv.Id -ne $expected) { Say warn ('The server reports model "{0}", the run config says "{1}"' -f $srv.Id, $expected) }
        Say pass ('Ready: {0}, context {1}' -f $srv.Id, $srv.Context)
        Set-HardwareJson -Strata $b.Version -Engine $b.Engine -ModelName $srv.Id -Context $srv.Context
        Start-Sleep -Seconds 5
        if ($have -gt 0) { Say info ('Resuming: {0} of {1} runs of this version are already done' -f $have, $Runs) }

        # v1.0.1: a warm-up that hits an engine error (HTTP 400 illegal memory access) must abort this version,
        # not be silently retried; the engine is broken for the 8k prompt size.
        $warmupCrash = $false
        for ($w = 1; $w -le $WarmupRuns; $w++) {
            if (-not (Test-ServerAlive $Port)) {
                Say fail ('The server stopped responding before warm-up {0} (engine crash?). This version is abandoned.' -f $w)
                $warmupCrash = $true
                break
            }
            Say info ('Warm-up run {0}/{1} (not counted)' -f $w, $WarmupRuns)
            $wr = Invoke-BenchRun -Build $b -Index ('warmup' + $w) -ModelName $srv.Id
            if ($wr.Ok) {
                Say info ('Warm-up {0}: Decode 8k {1} t/s, Prefill 8k {2} t/s (discarded)' -f $w, (F1 $wr.Decode), (F1 $wr.Prefill))
            } elseif ($wr.EngineCrash) {
                Say fail ('Warm-up {0} hit an engine error: {1}. This version is abandoned.' -f $w, $wr.Error)
                $warmupCrash = $true
                break
            } else {
                Say warn ('Warm-up run failed: ' + $wr.Error)
            }
            Start-Sleep -Seconds $CooldownSec
        }
        if ($warmupCrash) { continue }

        $failedInRow = 0
        $idx = $have
        while ($idx -lt $Runs) {
            if (-not (Test-ServerAlive $Port)) {
                Say fail ('The server stopped responding before run {0} (engine crash?). This version is abandoned.' -f ($idx + 1))
                break
            }
            $n = $idx + 1
            Say info ('Run {0}/{1}' -f $n, $Runs)
            $r = Invoke-BenchRun -Build $b -Index $n -ModelName $srv.Id
            if (-not $r.Ok) {
                $failedInRow++
                Say fail ('Run {0} failed: {1}' -f $n, $r.Error)
                if ($r.EngineCrash) {
                    Say fail 'The engine returned an error during the benchmark (not a runner problem). This version is abandoned.'
                    break
                }
                if ($failedInRow -ge 2) { Say fail 'Two failures in a row: this version is abandoned (finished runs are kept).'; break }
                Start-Sleep -Seconds $CooldownSec
                continue
            }
            $failedInRow = 0
            if ($r.SwStrata -and $r.SwStrata -ne $b.Version) { Say warn ('results.json says Strata {0}, the build is {1}' -f $r.SwStrata, $b.Version) }
            Say pass ('Run {0}/{1}: Decode 8k {2} t/s, Prefill 8k {3} t/s  ({4})' -f $n, $Runs, (F1 $r.Decode), (F1 $r.Prefill), $r.Folder)
            $state += [pscustomobject]@{
                build = $b.Name; version = $b.Version; run = $n; decode = $r.Decode; prefill = $r.Prefill; folder = $r.Folder
                context = $srv.Context; driver = $(if ($r.Driver) { $r.Driver } else { $driver }); gpu = $(if ($r.Gpu) { $r.Gpu } else { $gpuName })
                date = (Get-Date).ToString('s'); error = ''
            }
            Save-State
            $idx++
            if ($idx -lt $Runs) { Start-Sleep -Seconds $CooldownSec }
        }
    } finally {
        Say info 'Stopping the model ...'
        Stop-Server $proc $Port
    }
}

# ---------------------------------------------------------------- results
function Get-Mean([double[]]$v) { return ($v | Measure-Object -Average).Average }
function Get-Sd([double[]]$v) {
    if ($v.Count -lt 2) { return 0.0 }
    $m = Get-Mean $v
    $s = 0.0; foreach ($x in $v) { $s += [math]::Pow($x - $m, 2) }
    return [math]::Sqrt($s / ($v.Count - 1))
}
$rows = @(); $details = @()
foreach ($b in $builds) {
    $mine = @($state | Where-Object { $_.build -eq $b.Name })
    $row = [pscustomobject]@{ Version = $b.Version; Ver = $b.Ver; Engine = $b.Engine; Driver = $driver; Runtime = $b.Runtime; Decode = $null; Prefill = $null; Runs = $mine.Count }
    if ($mine.Count -gt 0 -and $mine[0].driver) { $row.Driver = [string]$mine[0].driver }
    if ($mine.Count -ge $Runs) {
        $dv = [double[]]@($mine | ForEach-Object { [double]$_.decode })
        $pv = [double[]]@($mine | ForEach-Object { [double]$_.prefill })
        $row.Decode = Get-Mean $dv; $row.Prefill = Get-Mean $pv
        $details += [pscustomobject]@{
            version = $b.Version; runtime = $b.Runtime; engine = $b.Engine; driver = $row.Driver; runs = $mine.Count
            decode_mean = (F1 $row.Decode); decode_min = (F1 ($dv | Measure-Object -Minimum).Minimum); decode_max = (F1 ($dv | Measure-Object -Maximum).Maximum); decode_sd = (F1 (Get-Sd $dv))
            prefill_mean = (F1 $row.Prefill); prefill_min = (F1 ($pv | Measure-Object -Minimum).Minimum); prefill_max = (F1 ($pv | Measure-Object -Maximum).Maximum); prefill_sd = (F1 (Get-Sd $pv))
            decode_runs = (($dv | ForEach-Object { F1 $_ }) -join ' '); prefill_runs = (($pv | ForEach-Object { F1 $_ }) -join ' ')
        }
    }
    $rows += $row
}
$rows = @($rows | Sort-Object @{ Expression = { $_.Ver }; Descending = $true }, Runtime)

Write-Host ''
Write-Host ('  ' + ('=' * 60)) -ForegroundColor Green
Write-Host '  RESULTS (mean of the runs)' -ForegroundColor Green
Write-Host ''
Write-Host ('  {0,-10} {1,-8} {2,-10} {3,12} {4,13}   {5}' -f 'Strata', 'Engine', 'Runtime', 'Decode 8k', 'Prefill 8k', 'Spread (decode)') -ForegroundColor White
foreach ($r in $rows) {
    if ($null -eq $r.Decode) {
        Write-Host ('  {0,-10} {1,-8} {2,-10} {3,12} {4,13}   {5}' -f $r.Version, $r.Engine, $r.Runtime, '?', '?', ('not complete: {0}/{1} runs' -f $r.Runs, $Runs)) -ForegroundColor Yellow
        continue
    }
    $d = $details | Where-Object { $_.version -eq $r.Version -and $_.runtime -eq $r.Runtime } | Select-Object -First 1
    $spread = ''; $col = 'Gray'
    if ($d) {
        $rel = 0.0
        if ([double]$r.Decode -gt 0) { $rel = ([double]$d.decode_max.Replace(',', '.') - [double]$d.decode_min.Replace(',', '.')) / [double]$r.Decode * 100 }
        $spread = ('{0} - {1} ({2}%)' -f $d.decode_min, $d.decode_max, (F1 $rel))
        if ($rel -gt 5) { $col = 'Yellow'; $spread += '  high spread, repeat' }
    }
    Write-Host ('  {0,-10} {1,-8} {2,-10} {3,12} {4,13}   {5}' -f $r.Version, $r.Engine, $r.Runtime, (F1 $r.Decode), (F1 $r.Prefill), $spread) -ForegroundColor $col
}

# ---------------------------------------------------------------- strata-performance.md
function Format-Ctx([int]$t) {
    if ($t -le 0) { return '?' }
    if ($t % 1048576 -eq 0) { return ([string]($t / 1048576)) + 'M' }
    return ([string][math]::Round($t / 1024)) + 'K'
}
if ($lastContext -le 0 -and $state.Count -gt 0) { $lastContext = [int]@($state)[-1].context }
$modelLine = '- Model: `' + $ModelId + '`, context ' + (Format-Ctx $lastContext) + '.'
if ($ModelId -eq 'qwen4-35b-a3b') {
    $modelLine = '- Model: [Qwen4 35B A3B (IQ4_XS)](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF), `qwen4-35b-a3b`, `UD-IQ4_XS`, context ' + (Format-Ctx $lastContext) + '.'
}
$gpuForMd = $gpuName
if (-not $gpuForMd -and $state.Count -gt 0) { $gpuForMd = [string]$state[0].gpu }
if (-not $gpuForMd) { $gpuForMd = '?' }
$benchLabel = $(if ($benchVer) { $benchVer } else { '?' })

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine('# Strata Performance Chart')
[void]$md.AppendLine('')
[void]$md.AppendLine('Latest Update = ' + (Get-Date -Format 'yyyy-MM-dd'))
[void]$md.AppendLine('')
[void]$md.AppendLine('Speed of the Strata engine per Strata release, as measured with the [Strata AVX Installer](https://github.com/FirstEverTech/Strata-AVX-Installer). The installer reads this table: a version passes the performance check with at least 95% of the best **Decode 8k** among the rows that have a measured value for the GPU backend of the PC (CUDA or ROCm).')
[void]$md.AppendLine('')
[void]$md.AppendLine('## Test setup')
[void]$md.AppendLine('')
[void]$md.AppendLine('Every row is measured the same way:')
[void]$md.AppendLine('')
[void]$md.AppendLine($modelLine)
[void]$md.AppendLine(('- Benchmark: the built-in `strata_benchmark.py` {0} (mode `{1}`, 8k test), run {2} times in a row on one loaded model; each value is the **mean of {2} runs** (Decode = tokens/s of generation, Prefill = tokens/s of prompt processing).' -f $benchLabel, $Mode, $Runs))
[void]$md.AppendLine(('- PC: {0}, Strata AVX build (`STRATA_ISA_FLOOR=avx`).' -f $gpuForMd))
[void]$md.AppendLine('- `?` = not tested yet (or the run was not complete). Such a row is ignored by the performance check.')
[void]$md.AppendLine('- Driver Version: the GPU driver installed during the measurement. GPU Runtime: `CUDA x.y` (NVIDIA) or `ROCm` (AMD Radeon).')
[void]$md.AppendLine('')
[void]$md.AppendLine('## Results')
[void]$md.AppendLine('')
[void]$md.AppendLine('| Strata Version | Strata Engine | Driver Version | GPU Runtime | Decode 8k (t/s) | Prefill 8k (t/s) |')
[void]$md.AppendLine('|----------------|---------------|----------------|-------------|-----------------|------------------|')
foreach ($r in $rows) {
    $dec = '?'; $pre = '?'
    if ($null -ne $r.Decode) { $dec = F1 $r.Decode; $pre = F1 $r.Prefill }
    [void]$md.AppendLine(('| [{0}](https://github.com/Niko1221/Strata/releases/tag/v{0}) | {1} | {2} | {3} | {4} | {5} |' -f $r.Version, $r.Engine, $r.Driver, $r.Runtime, $dec, $pre))
}
[IO.File]::WriteAllText($mdFile, ($md.ToString() -replace "`r`n", "`n"), (New-Object System.Text.UTF8Encoding($false)))
if ($details.Count -gt 0) { $details | Export-Csv -LiteralPath $detailsFile -NoTypeInformation -Encoding UTF8 }

$took = (Get-Date) - $startAll
Write-Host ''
Say pass ('Table: ' + $mdFile)
if ($details.Count -gt 0) { Say pass ('Details (every run, min, max, standard deviation): ' + $detailsFile) }
Say pass ('Benchmark folders: ' + $resultsDir)
Say info ('Time: {0:N0} min' -f [math]::Round($took.TotalMinutes))
$incomplete = @($rows | Where-Object { $null -eq $_.Decode })
if ($incomplete.Count -gt 0) { Say warn ('Not complete: {0}. Run the script again to continue them.' -f (($incomplete | ForEach-Object { $_.Version }) -join ', ')) }
Write-Host ''