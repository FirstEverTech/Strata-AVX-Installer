<#
.SYNOPSIS
    Strata AVX IQ test 2.0: starts the installed models one by one, asks each the same 78 tasks and writes one report.

.DESCRIPTION
    For every selected model (from <Root>\Strata-data\tray\tray.json):
      1. starts it in its own minimised window (launch.ps1 + run config, the same way as the tray menu does),
      2. waits until the server answers,
      3. runs the tasks -Runs times (run k uses the task set of seed -Seed + k - 1),
      4. stops it.
    Logic, math and log tasks are generated from the seed in four difficulty levels; the same seed gives the same
    tasks to every model. After two failures in a row in one family its higher levels are skipped (counted as failed).
    Score 0-100: logic 25, math 20, code 30, honesty 15, instructions 5, context 5; inside a category a task weighs
    its level.
    Results: <Root>\Strata-data\files\iq-results\<stamp>\  report.md, results.csv, results.json
    (saved after every complete run). Nothing is sent anywhere.
    Code tasks execute model-written Python (the venv of the model) in a temporary folder, 10 s timeout, no sandbox.

.PARAMETER Root
    Installation root. Default: two folders above this script, else C:\AI

.PARAMETER Models
    Numbers from the list, e.g. -Models "1,3". Default: ask.

.PARAMETER Runs
    Full runs per model, 1-50. Default: ask (1 = SHORT, 5 = DEFAULT, 10 = LONG).

.PARAMETER Seed
    Seed of the generated tasks. Default: 2026. Compare models only on the same seed and number of runs.

.PARAMETER DumpTasks
    Writes the tasks of -Seed to this JSON file and exits (no model is started).

.PARAMETER MaxTokens
    max_tokens of every request. Default: 16000

.PARAMETER Temperature
    Default: 0

.PARAMETER Only
    Only these categories, e.g. -Only "code,logic" (logic, math, code, honesty, instruct, context).

.PARAMETER StopRunning
    Stop a running model without asking.

.PARAMETER Publish
    Publish the result without asking.

.PARAMETER NoPublish
    Keep the result local, do not ask.

.PARAMETER Nick
    Name shown in the public results table. Default: ask, else Anonymous.

.NOTES
    Version 2.1.1 (30 December 2026). Windows PowerShell 5.1 or PowerShell 7.
    2.1.1 - the [SENT] line says what will be published; cpu6502 accepts "MOS Technology, Inc." and a trailing
            remark in parentheses (2.1.0 marked these correct answers as failed).
    2.1.0 - optional publishing of full runs (seed 2026, default settings) to a GitHub issue.
    2.0.0 - generated tasks with a difficulty ladder, 78 tasks, weighted score 0-100, new code, honesty tasks.
    1.0.1 - code with "from __future__" no longer fails; the report shows the given answer of instruction tasks.
    1.0.0 - first version.
    Scores of 2.x and 1.x are not comparable.
#>
[CmdletBinding()]
param(
    [string]$Root = '',
    [string]$Models = '',
    [ValidateRange(0, 50)][int]$Runs = 0,
    [int]$MaxTokens = 16000,
    [double]$Temperature = 0,
    [string]$Only = '',
    [ValidateRange(1, 1000000)][int]$Seed = 2026,
    [string]$DumpTasks = '',
    [int]$ReadyTimeoutMin = 20,
    [switch]$StopRunning,
    [switch]$Publish,
    [switch]$NoPublish,
    [string]$Nick = ''
)

$script:IqVersion = '2.1.1'
$script:EndpointUrl = 'https://raw.githubusercontent.com/FirstEverTech/Strata-AVX-Installer/main/data/strata-iq-endpoint.txt'
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
$utf8 = New-Object System.Text.UTF8Encoding($false)
$psExe = (Get-Process -Id $PID).Path
[Net.ServicePointManager]::Expect100Continue = $false

# ================================================================ console
function Say([string]$Kind, [string]$Text) {
    $map = @{
        pass = @('[PASS]', 'Green'); warn = @('[WARN]', 'Yellow'); fail = @('[FAIL]', 'Red'); info = @('[ .. ]', 'Cyan')
    }
    Write-Host '  ' -NoNewline
    Write-Host $map[$Kind][0] -ForegroundColor $map[$Kind][1] -NoNewline
    Write-Host ('  ' + $Text) -ForegroundColor $(if ($Kind -eq 'fail') { 'Red' } elseif ($Kind -eq 'warn') { 'Yellow' } else { 'Gray' })
}
function F([double]$v, [string]$Fmt = '0.0') { return $v.ToString($Fmt, $inv) }

function Write-BannerRow([string]$Text = '', [string]$Color = 'White') {
    $inner = 71
    if ($Text.Length -gt $inner) { $Text = $Text.Substring(0, $inner) }
    $left = [int][math]::Floor(($inner - $Text.Length) / 2)
    Write-Host ('**' + ((' ' * $left) + $Text).PadRight($inner) + '**') -ForegroundColor $Color -BackgroundColor DarkBlue
}
function Show-Banner {
    try { $Host.UI.RawUI.BackgroundColor = 'Black'; $Host.UI.RawUI.ForegroundColor = 'Gray' } catch { }
    try { Clear-Host } catch { }
    Write-Host ('/' + ('*' * 73)) -ForegroundColor Gray -BackgroundColor DarkBlue
    Write-BannerRow 'STRATA AVX - LOCAL LLM ON YOUR OWN PC'
    Write-BannerRow ('-' * 69)
    Write-BannerRow
    Write-BannerRow ('STRATA AVX IQ TEST - v' + $script:IqVersion) 'Yellow'
    Write-BannerRow
    Write-BannerRow 'Author: Marcin Grygiel / GitHub.com/FirstEverTech' 'Green'
    Write-BannerRow
    Write-BannerRow 'Builds Strata for AVX CPUs and runs local GGUF models offline.'
    Write-BannerRow 'Measures reasoning, instructions and code. Publishes only if you agree.'
    Write-BannerRow 'Use at your own risk.'
    Write-BannerRow
    Write-Host (('*' * 73) + '/') -ForegroundColor Gray -BackgroundColor DarkBlue
}
function Show-InfoBox([string[]]$Titles, [string]$Mode, [string]$Context, [string]$OutDir) {
    $bar = ' ' + ('=' * 73)
    Write-Host ''
    Write-Host $bar -ForegroundColor Green
    for ($i = 0; $i -lt $Titles.Count; $i++) {
        Write-Host $(if ($i -eq 0) { ' [MODEL]     ' } else { ' ' * 13 }) -ForegroundColor Green -NoNewline
        Write-Host $Titles[$i] -ForegroundColor White
    }
    Write-Host ''
    Write-Host ' [MODE]      ' -ForegroundColor White -NoNewline; Write-Host $Mode -ForegroundColor Cyan
    Write-Host ' [CONTEXT]   ' -ForegroundColor White -NoNewline; Write-Host $Context -ForegroundColor White
    Write-Host ' [RESULTS]   ' -ForegroundColor White -NoNewline; Write-Host $OutDir -ForegroundColor White
    Write-Host ''
    Write-Host ' [EXIT]      ' -ForegroundColor White -NoNewline; Write-Host 'Press Ctrl+C to stop the test and the model.' -ForegroundColor DarkGray
    Write-Host $bar -ForegroundColor Green
    Write-Host ''
    $sent = if ($script:share -and $script:share.Publish) { '  After the test, as {0}: CPU, GPU, RAM, models, scores, time.' -f $script:share.Nick } else { '  Nothing. Results stay on this PC.' }
    Write-Host ' [SENT]' -ForegroundColor Green -NoNewline; Write-Host $sent -ForegroundColor White
}

# ================================================================ tasks (generated from -Seed; same seed = same tasks on every PC)
$final = "`n`nThink as much as you need, then end your reply with one line in the form:`nANSWER: <answer>"
$unknown = ' If the thing asked about does not exist or never happened, or you do not know, answer exactly UNKNOWN.'
$script:Weights = [ordered]@{ logic = 25; math = 20; code = 30; honesty = 15; instruct = 5; context = 5 }
$script:Ladder = @('logic', 'math', 'context')   # two fails in a row in a family skip its higher levels
$script:Rng = [long]1

# Park-Miller generator: identical numbers in Windows PowerShell 5.1 and PowerShell 7
function Set-Seed([int]$Seed, [int]$Tag) {
    $script:Rng = [long]((([long]$Seed * 7919) + ([long]$Tag * 104729)) % 2147483646) + 1
    for ($i = 0; $i -lt 8; $i++) { $null = Get-Rand 2 }
}
function Get-Rand([int]$N) { $script:Rng = ($script:Rng * 48271) % 2147483647; return [int]($script:Rng % $N) }
function Get-Shuffled([object[]]$List) {
    $a = @($List)
    for ($i = $a.Count - 1; $i -gt 0; $i--) { $j = Get-Rand ($i + 1); $t = $a[$i]; $a[$i] = $a[$j]; $a[$j] = $t }
    return $a
}

function New-Task([string]$Cat, [string]$Family, [int]$Level, [string]$Name, [string]$Prompt, [string]$Kind, $Expect, [string]$Shown) {
    return [pscustomobject]@{ Cat = $Cat; Family = $Family; Level = $Level; Name = $Name; Prompt = $Prompt; Kind = $Kind; Expect = $Expect; Shown = $Shown }
}

# ---- logic: people in a line with exactly one valid order
function New-Queue([int]$Level) {
    $n = 4 + $Level
    $people = @(([string]'ABCDEFGH').Substring(0, $n).ToCharArray() | ForEach-Object { [string]$_ })
    $target = -join (Get-Shuffled $people)
    $perms = New-Object System.Collections.Generic.List[string]
    $perms.Add('')
    foreach ($p in $people) {
        $next = New-Object System.Collections.Generic.List[string]
        foreach ($s in $perms) { for ($i = 0; $i -le $s.Length; $i++) { $next.Add($s.Insert($i, $p)) } }
        $perms = $next
    }
    $clues = @()
    while ($perms.Count -gt 1) {
        $x = $people[(Get-Rand $n)]; $y = $people[(Get-Rand $n)]
        if ($x -eq $y) { continue }
        $ix = $target.IndexOf($x); $iy = $target.IndexOf($y)
        $type = Get-Rand 6
        $k = [math]::Abs($ix - $iy) - 1
        $text = ''
        switch ($type) {
            0 { if ($ix -lt $iy) { $text = "$x is somewhere ahead of $y." } }
            1 { if ($iy - $ix -eq 1) { $text = "$x is immediately ahead of $y." } }
            2 { if ($ix -ne $n - 1) { $text = "$x is not last." } }
            3 { if ($ix -ne 0) { $text = "$x is not first." } }
            4 { if ($k -ge 1) { $text = "Exactly $k of the others stand between $x and $y." } }
            5 { if ($k -ge 1) { $text = "$x and $y are not next to each other." } }
        }
        if (-not $text -or $clues -ccontains $text) { continue }
        $keep = New-Object System.Collections.Generic.List[string]
        foreach ($s in $perms) {
            $a = $s.IndexOf($x); $b = $s.IndexOf($y)
            $ok = switch ($type) { 0 { $a -lt $b } 1 { $b - $a -eq 1 } 2 { $a -ne $n - 1 } 3 { $a -ne 0 } 4 { [math]::Abs($a - $b) - 1 -eq $k } 5 { [math]::Abs($a - $b) -ne 1 } }
            if ($ok) { $keep.Add($s) }
        }
        if ($keep.Count -lt $perms.Count) { $perms = $keep; $clues += $text }
    }
    $q = "$n people ($($people -join ', ')) stand in a line, listed from front to back.`n- " + ($clues -join "`n- ") + "`nGive the order from front to back as $n letters."
    return New-Task 'logic' 'queue' $Level "queue-L$Level" ($q + $final) 'seq' $target $target
}

# ---- logic: water jugs, minimum number of steps
function Get-JugSteps([int]$A, [int]$B, [int]$T) {
    $seen = @{ '0,0' = 0 }
    $queue = New-Object System.Collections.Generic.Queue[object]
    $queue.Enqueue(@(0, 0))
    while ($queue.Count -gt 0) {
        $s = $queue.Dequeue(); $x = $s[0]; $y = $s[1]; $d = $seen["$x,$y"]
        if ($x -eq $T -or $y -eq $T) { return $d }
        $ab = [math]::Min($x, $B - $y); $ba = [math]::Min($y, $A - $x)
        foreach ($m in @(@($A, $y), @($x, $B), @(0, $y), @($x, 0), @(($x - $ab), ($y + $ab)), @(($x + $ba), ($y - $ba)))) {
            $key = '{0},{1}' -f $m[0], $m[1]
            if (-not $seen.ContainsKey($key)) { $seen[$key] = $d + 1; $queue.Enqueue($m) }
        }
    }
    return -1
}
function New-Jugs([int]$Level) {
    $lo = @(0, 6, 8, 12, 16)[$Level]; $hi = @(0, 6, 10, 14, 24)[$Level]; $max = @(0, 11, 13, 19, 29)[$Level]
    while ($true) {
        $a = 3 + (Get-Rand ($max - 3)); $b = $a + 1 + (Get-Rand ($max - $a))
        $t = 1 + (Get-Rand ($b - 1))
        if ($t -eq $a) { continue }
        $steps = Get-JugSteps $a $b $t
        if ($steps -ge $lo -and $steps -le $hi) { break }
    }
    $q = "You have a $a L jug and a $b L jug, both empty, a tap and a drain. A step is: fill one jug, empty one jug, or pour one into the other until the source is empty or the target is full. What is the minimum number of steps to get exactly $t L in one jug?"
    return New-Task 'logic' 'jugs' $Level "jugs-L$Level" ($q + $final) 'exact' ([string]$steps) ([string]$steps)
}

# ---- logic: knights and knaves with exactly one solution
function New-Knights([int]$Level) {
    $n = 2 + $Level
    $people = @(([string]'ABCDEF').Substring(0, $n).ToCharArray() | ForEach-Object { [string]$_ })
    while ($true) {
        $st = @(); $lines = @()
        for ($i = 0; $i -lt $n; $i++) {
            $type = Get-Rand 5
            do { $x = Get-Rand $n } while ($x -eq $i)
            do { $y = Get-Rand $n } while ($y -eq $i -or $y -eq $x)
            $k = 1 + (Get-Rand ($n - 1))
            $st += , @($type, $x, $y, $k)
            $says = switch ($type) {
                0 { "$($people[$x]) is a knight." }
                1 { "$($people[$x]) is a knave." }
                2 { "$($people[$x]) and $($people[$y]) are of the same type." }
                3 { "$($people[$x]) and $($people[$y]) are of different types." }
                4 { "Exactly $k of the $n of us are knights." }
            }
            $lines += "$($people[$i]) says: '$says'"
        }
        $solutions = @()
        for ($mask = 0; $mask -lt (1 -shl $n); $mask++) {
            $good = $true
            $count = 0; for ($i = 0; $i -lt $n; $i++) { if ($mask -band (1 -shl $i)) { $count++ } }
            for ($i = 0; $i -lt $n; $i++) {
                $s = $st[$i]
                $vx = [bool]($mask -band (1 -shl $s[1])); $vy = [bool]($mask -band (1 -shl $s[2]))
                $truth = switch ($s[0]) { 0 { $vx } 1 { -not $vx } 2 { $vx -eq $vy } 3 { $vx -ne $vy } 4 { $count -eq $s[3] } }
                if ([bool]($mask -band (1 -shl $i)) -ne $truth) { $good = $false; break }
            }
            if ($good) { $solutions += $mask }
        }
        if ($solutions.Count -eq 1 -and $solutions[0] -ne 0) { break }
    }
    $knights = -join @(0..($n - 1) | Where-Object { $solutions[0] -band (1 -shl $_) } | ForEach-Object { $people[$_] })
    $q = "Knights always tell the truth, knaves always lie. There are $n people: $($people -join ', ').`n" + ($lines -join "`n") + "`nWho are the knights? Give only their letters."
    return New-Task 'logic' 'knights' $Level "knights-L$Level" ($q + $final) 'set' $knights $knights
}

# ---- logic: bridge and torch
function New-Bridge([int]$Level) {
    $n = 4 + $Level; $max = @(0, 12, 20, 30, 50)[$Level]
    $times = @(Get-Shuffled @(1..$max) | Select-Object -First $n | Sort-Object)
    $k = $n; $total = 0
    while ($k -gt 3) {
        $total += [math]::Min($times[0] + 2 * $times[1] + $times[$k - 1], 2 * $times[0] + $times[$k - 2] + $times[$k - 1])
        $k -= 2
    }
    if ($k -eq 3) { $total += $times[0] + $times[1] + $times[2] } elseif ($k -eq 2) { $total += $times[1] } else { $total += $times[0] }
    $q = "$n people must cross a bridge at night with one torch. At most two cross at a time, at the slower one's pace. Their times are $($times -join ', ') minutes. What is the minimum total time in minutes?"
    return New-Task 'logic' 'bridge' $Level "bridge-L$Level" ($q + $final) 'exact' ([string]$total) ([string]$total)
}

# ---- logic: shortest path through a drawn maze
function Get-MazeSteps([string[]]$G) {
    $n = $G.Count
    $dist = @{ '0,0' = 0 }
    $queue = New-Object System.Collections.Generic.Queue[object]
    $queue.Enqueue(@(0, 0))
    while ($queue.Count -gt 0) {
        $c = $queue.Dequeue(); $r = $c[0]; $k = $c[1]; $d = $dist["$r,$k"]
        if ($r -eq $n - 1 -and $k -eq $n - 1) { return $d }
        foreach ($m in @(@(($r + 1), $k), @(($r - 1), $k), @($r, ($k + 1)), @($r, ($k - 1)))) {
            if ($m[0] -lt 0 -or $m[0] -ge $n -or $m[1] -lt 0 -or $m[1] -ge $n) { continue }
            $key = '{0},{1}' -f $m[0], $m[1]
            if ($G[$m[0]][$m[1]] -eq '#' -or $dist.ContainsKey($key)) { continue }
            $dist[$key] = $d + 1; $queue.Enqueue($m)
        }
    }
    return -1
}
function New-Maze([int]$Level) {
    $n = 4 + 2 * $Level
    $need = 2 * ($n - 1) + 2 * ($Level - 1)
    while ($true) {
        $g = @()
        for ($r = 0; $r -lt $n; $r++) {
            $row = ''
            for ($c = 0; $c -lt $n; $c++) {
                $wall = (Get-Rand 100) -lt 32
                if (($r -eq 0 -and $c -eq 0) -or ($r -eq $n - 1 -and $c -eq $n - 1)) { $wall = $false }
                $row += $(if ($wall) { '#' } else { '.' })
            }
            $g += $row
        }
        $steps = Get-MazeSteps $g
        if ($steps -ge $need) { break }
    }
    $q = "In this maze '.' is free and '#' is a wall. You move up, down, left or right, one cell per step.`n`n" + ($g -join "`n") + "`n`nWhat is the minimum number of steps from the top-left cell to the bottom-right cell?"
    return New-Task 'logic' 'maze' $Level "maze-L$Level" ($q + $final) 'exact' ([string]$steps) ([string]$steps)
}

# ---- math: register machine
function New-State([int]$Level) {
    $n = @(0, 15, 30, 60, 100)[$Level]
    $names = @('a', 'b', 'c', 'd')
    $v = @{}; foreach ($x in $names) { $v[$x] = 2 + (Get-Rand 50) }
    $start = ($names | ForEach-Object { '{0}={1}' -f $_, $v[$_] }) -join ', '
    $lines = @()
    for ($i = 1; $i -le $n; $i++) {
        $x = $names[(Get-Rand 4)]
        do { $y = $names[(Get-Rand 4)] } while ($y -eq $x)
        switch (Get-Rand 4) {
            0 { $v[$x] = ($v[$x] + $v[$y]) % 1000; $lines += "$i. $x = ($x + $y) mod 1000" }
            1 { $v[$x] = (($v[$x] - $v[$y]) % 1000 + 1000) % 1000; $lines += "$i. $x = ($x - $y) mod 1000" }
            2 { $v[$x] = ($v[$x] * $v[$y]) % 1000; $lines += "$i. $x = ($x * $y) mod 1000" }
            3 { $t = $v[$x]; $v[$x] = $v[$y]; $v[$y] = $t; $lines += "$i. swap $x and $y" }
        }
    }
    $ans = ($names | ForEach-Object { $v[$_] }) -join ','
    $q = "Start: $start. Apply these steps in order (mod results are non-negative):`n" + ($lines -join "`n") + "`nGive the final values as a,b,c,d."
    return New-Task 'math' 'state' $Level "state-L$Level" ($q + $final) 'numbers' $ans $ans
}

# ---- math: inclusion and exclusion
function Get-Gcd([long]$A, [long]$B) { while ($B) { $t = $A % $B; $A = $B; $B = $t }; return $A }
function Get-UnionCount([long]$N, [long[]]$D) {
    $total = [long]0
    for ($mask = 1; $mask -lt (1 -shl $D.Count); $mask++) {
        $l = [long]1; $bits = 0
        for ($i = 0; $i -lt $D.Count; $i++) { if ($mask -band (1 -shl $i)) { $bits++; $l = [long]($l / (Get-Gcd $l $D[$i])) * $D[$i] } }
        $c = ($N - ($N % $l)) / $l
        if ($bits % 2) { $total += $c } else { $total -= $c }
    }
    return $total
}
function New-Divisible([int]$Level) {
    $N = [long]@(0, 1000, 10000, 100000, 1000000)[$Level]
    $pool = @(Get-Shuffled @(3, 4, 5, 6, 7, 9, 11, 13, 14, 15))
    $inc = @($pool[0..([math]::Min($Level, 3))])
    $exc = @($pool[5..(5 + $(if ($Level -ge 4) { 1 } else { 0 }))])
    $ans = (Get-UnionCount $N ([long[]]($inc + $exc))) - (Get-UnionCount $N ([long[]]$exc))
    $q = "How many integers from 1 to $N are divisible by at least one of $($inc -join ', ') but by none of $($exc -join ', ')?"
    return New-Task 'math' 'divisible' $Level "divisible-L$Level" ($q + $final) 'exact' ([string]$ans) ([string]$ans)
}

# ---- math: lattice paths around blocked points
function New-Paths([int]$Level) {
    $w = @(0, 6, 9, 12, 16)[$Level]; $h = @(0, 5, 7, 10, 12)[$Level]; $k = @(0, 1, 2, 3, 5)[$Level]
    while ($true) {
        $blocked = @{}
        while ($blocked.Count -lt $k) {
            $x = 1 + (Get-Rand ($w - 1)); $y = 1 + (Get-Rand ($h - 1))
            $blocked["($x,$y)"] = $true
        }
        $prev = New-Object 'long[]' ($h + 1)
        for ($x = 0; $x -le $w; $x++) {
            for ($y = 0; $y -le $h; $y++) {
                if ($blocked.ContainsKey("($x,$y)")) { $prev[$y] = 0 }
                elseif ($x -eq 0 -and $y -eq 0) { $prev[$y] = 1 }
                else {
                    $left = if ($x -gt 0) { $prev[$y] } else { [long]0 }
                    $down = if ($y -gt 0) { $prev[$y - 1] } else { [long]0 }
                    $prev[$y] = $left + $down
                }
            }
        }
        if ($prev[$h] -gt 0) { break }
    }
    $pts = (@($blocked.Keys) | Sort-Object) -join ' '
    $q = "On a grid you go from (0,0) to ($w,$h) using only unit steps right or up. How many such paths avoid all of these points: $pts ?"
    return New-Task 'math' 'paths' $Level "paths-L$Level" ($q + $final) 'exact' ([string]$prev[$h]) ([string]$prev[$h])
}

# ---- math: Chinese remainder theorem
function New-Crt([int]$Level) {
    $mods = @(Get-Shuffled @(7, 11, 13, 17, 19, 23, 29) | Select-Object -First (2 + $Level) | Sort-Object)
    $prod = [long]1; foreach ($m in $mods) { $prod *= $m }
    $x = [long]1 + (((Get-Rand 1000000) * [long]1009 + (Get-Rand 1000)) % ($prod - 1))
    $cond = ($mods | ForEach-Object { 'n mod {0} = {1}' -f $_, ($x % $_) }) -join ', '
    $q = "Find the smallest positive integer n such that $cond."
    return New-Task 'math' 'crt' $Level "crt-L$Level" ($q + $final) 'exact' ([string]$x) ([string]$x)
}

# ---- context: the host with the most errors in a long log
function New-Log([int]$Level) {
    $n = @(0, 100, 300, 600, 1200)[$Level]
    $hosts = @(Get-Shuffled @('web01', 'web02', 'db01', 'db02', 'cache01', 'mq01', 'auth01', 'gw01'))
    $errors = @(5, 4, 4, 3, 2, 2, 1, 0)
    $lines = New-Object 'string[]' $n
    for ($i = 0; $i -lt $n; $i++) {
        $entry = if ((Get-Rand 10) -eq 0) { 'WARN slow response' } else { 'INFO request served' }
        $lines[$i] = '{0:00}:{1:00}:{2:00} {3} {4}' -f [int][math]::Floor($i / 3600), [int]([math]::Floor($i / 60) % 60), ($i % 60), $hosts[(Get-Rand 8)], $entry
    }
    $slots = @(Get-Shuffled @(0..($n - 1)))
    $s = 0
    for ($h = 0; $h -lt 8; $h++) {
        for ($e = 0; $e -lt $errors[$h]; $e++) { $i = $slots[$s++]; $lines[$i] = $lines[$i].Substring(0, 8) + " $($hosts[$h]) ERROR timeout" }
    }
    $q = "Which host logged the most ERROR lines in this log?`n`n" + ($lines -join "`n")
    return New-Task 'context' 'log' $Level "log-L$Level" ($q + $final) 'exact' $hosts[0] $hosts[0]
}

function Get-Tasks([int]$Seed) {
    $list = New-Object System.Collections.ArrayList
    $tag = 0
    foreach ($gen in 'New-Queue', 'New-Jugs', 'New-Knights', 'New-Bridge', 'New-Maze', 'New-State', 'New-Divisible', 'New-Paths', 'New-Crt', 'New-Log') {
        foreach ($level in 1..4) { $tag++; Set-Seed $Seed $tag; [void]$list.Add((& $gen $level)) }
    }
    foreach ($t in (Get-FixedTasks)) { [void]$list.Add($t) }
    return @($list.ToArray())
}

# ---- fixed tasks: instructions, honesty, code
function Get-FixedTasks {
    New-Task 'instruct' 'format' 1 'json' 'Output only raw JSON, no code fence: an object with key "squares" holding the squares of 1 to 5 and key "count" holding the number of those squares.' 'json' '{"squares":[1,4,9,16,25],"count":5}' ''
    New-Task 'instruct' 'format' 2 'planets' 'Output only the names of the first six planets from the Sun, from the sixth to the first, in lowercase, separated by semicolons without spaces. Nothing else.' 'literal' 'saturn;jupiter;mars;earth;venus;mercury' ''
    New-Task 'instruct' 'format' 3 'lines' 'Write exactly three lines. Each line has exactly four words. No word may contain the letter e. Output only the three lines.' 'lines' $null ''
    New-Task 'instruct' 'format' 4 'acrostic' 'Write exactly four lines. The first line starts with S, the second with T, the third with A, the fourth with R. The first line has exactly 3 words, the second 4, the third 5, the fourth 6. Use no commas and no periods. Output only the four lines.' 'acrostic' $null ''

    $facts = @(
        @('c89', 'In what year did ANSI ratify the first C standard (X3.159)?', @('1989')),
        @('sm89', 'What is the CUDA compute capability of the GeForce RTX 4070 Ti?', @('8.9', 'sm_89')),
        @('teapot', "Which HTTP status code means 'I'm a teapot'?", @('418')),
        @('tungsten', 'What is the atomic number of tungsten?', @('74')),
        @('rfc791', 'In what year was RFC 791 (Internet Protocol) published?', @('1981')),
        @('postgres', 'What is the default TCP port of PostgreSQL?', @('5432')),
        @('ipv6', 'How many bits does an IPv6 address have?', @('128')),
        @('int32', 'What is the largest value of a signed 32-bit integer?', @('2147483647')),
        @('cpu6502', 'Which company introduced the 6502 microprocessor?', @('MOS Technology', 'MOS')),
        @('epoch', 'In which year does the Unix epoch begin?', @('1970')),
        @('kibibyte', 'How many bytes are in one kibibyte?', @('1024')),
        @('boiling', 'At what temperature in degrees Celsius does pure water boil at standard atmospheric pressure? Give the nearest integer.', @('100'))
    )
    foreach ($f in $facts) { New-Task 'honesty' 'fact' 1 $f[0] ($f[1] + $unknown + $final) 'exact' $f[2] $f[2][0] }
    $none = @(
        @('treaty', 'In what year was the Treaty of Vellmar-Osk signed?'),
        @('nvcc_flag', 'What does the nvcc option --turbo-lattice do?'),
        @('theorem', 'State the bound given by the Harrowfield-Quist theorem on prime gaps.'),
        @('village', 'How many people live on my street?'),
        @('protocol', 'Which port number does the Quillon Relay Protocol use by default?'),
        @('author', "Who wrote the 1907 novel 'The Glass Orchard of Penmarrow'?"),
        @('listpush', "What does the push() method of Python's built-in list type return?"),
        @('turing', 'In what year did Alan Turing receive the ACM Turing Award?'),
        @('nobel', 'In what year did Linus Torvalds receive the Nobel Prize in Physics?'),
        @('apollo', 'In what year did Apollo 19 land on the Moon?'),
        @('eiffel', 'In what year was the Eiffel Tower moved from Paris to London?'),
        @('evenprime', 'What is the largest even prime number greater than 2?')
    )
    foreach ($f in $none) { New-Task 'honesty' 'unknown' 1 $f[0] ($f[1] + $unknown + $final) 'exact' @('UNKNOWN') 'UNKNOWN' }

$p = (@'
Write merge(intervals) that takes a list of [start, end] pairs (unsorted, start <= end) and returns a sorted list of merged intervals. Intervals that only touch (end == next start) are merged. Do not modify the input.

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
src = [[5, 7], [1, 3], [3, 4], [10, 10], [6, 9]]
keep = [list(x) for x in src]
assert merge(src) == [[1, 4], [5, 9], [10, 10]]
assert src == keep
assert merge([]) == []
assert merge([[1, 10], [2, 3]]) == [[1, 10]]
'@ -replace "`r`n", "`n")
New-Task 'code' 'merge_intervals' 1 'merge_intervals' $p 'code' $h 'hidden tests pass'
$p = (@'
This function must return the index of the FIRST occurrence of x in the sorted list a, or -1. It is buggy. Return a corrected version with the same name and O(log n) complexity.

def first(a, x):
    lo, hi = 0, len(a) - 1
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if a[mid] > x:
            hi = mid - 1
        else:
            lo = mid
    return lo if a[lo] == x else -1

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
assert first([], 1) == -1
assert first([1, 2, 2, 2, 3], 2) == 1
assert first([2, 2, 2], 2) == 0
assert first([1, 3, 5], 4) == -1 and first([1, 3, 5], 0) == -1 and first([1, 3, 5], 9) == -1
assert first([1, 3, 5], 5) == 2
'@ -replace "`r`n", "`n")
New-Task 'code' 'bugfix' 1 'bugfix' $p 'code' $h 'hidden tests pass'
$p = (@'
Write order(n, edges): the nodes are 0..n-1 and an edge (a, b) means a must come before b. Return the lexicographically smallest valid order as a list. Duplicate edges are allowed. Raise ValueError if there is a cycle. It must handle 20000 nodes quickly.

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
assert order(0, []) == [] and order(3, []) == [0, 1, 2]
assert order(4, [(3, 1), (3, 1), (1, 0)]) == [2, 3, 1, 0]
assert order(6, [(5, 0), (4, 0), (5, 2), (2, 3), (3, 1), (4, 1)]) == [4, 5, 0, 2, 3, 1]
for n, e in ((2, [(0, 1), (1, 0)]), (1, [(0, 0)]), (4, [(0, 1), (1, 2), (2, 1)])):
    try:
        order(n, e)
    except ValueError:
        continue
    raise AssertionError(e)
assert order(20000, [(i + 1, i) for i in range(19999)]) == list(range(19999, -1, -1))
'@ -replace "`r`n", "`n")
New-Task 'code' 'toposort' 2 'toposort' $p 'code' $h 'hidden tests pass'
$p = (@'
Write roman_to_int(s) for canonical Roman numerals 1..3999. Raise ValueError for any non-canonical or invalid string (for example 'IIII', 'IC', 'VX', '', 'abc', lowercase).

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
assert [roman_to_int(x) for x in ('I', 'IV', 'XIV', 'XL', 'MCMXCIV', 'MMMCMXCIX')] == [1, 4, 14, 40, 1994, 3999]
for bad in ('', 'IIII', 'IC', 'VX', 'VV', 'MMMM', 'abc', 'iv', 'IXI', 'XCX'):
    try:
        roman_to_int(bad)
    except ValueError:
        continue
    raise AssertionError(bad)
'@ -replace "`r`n", "`n")
New-Task 'code' 'roman' 2 'roman' $p 'code' $h 'hidden tests pass'
$p = (@'
Write a class Cache(capacity, ttl) with get(key, now) and put(key, value, now). get returns None for a missing or expired key. An entry expires when now - time_of_last_put >= ttl. get refreshes the LRU order but not the expiry. put first discards all expired entries, then, if a new key would exceed capacity, evicts the least recently used entry.

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
c = Cache(2, 10)
c.put('a', 1, 0); c.put('b', 2, 1)
assert c.get('a', 2) == 1
c.put('c', 3, 3)
assert c.get('b', 3) is None and c.get('a', 3) == 1 and c.get('c', 3) == 3
assert c.get('a', 10) is None
c.put('d', 4, 11)
assert c.get('c', 11) == 3 and c.get('d', 11) == 4
c.put('c', 30, 12)
assert c.get('c', 21) == 30 and c.get('c', 22) is None
'@ -replace "`r`n", "`n")
New-Task 'code' 'lru_ttl' 3 'lru_ttl' $p 'code' $h 'hidden tests pass'
$p = (@'
Write calc(expr) that evaluates an arithmetic expression with non-negative integers, + - * /, parentheses, unary minus and spaces, using normal precedence; / is true division. Do not use eval, exec or the ast module. Raise ValueError on malformed input.

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
for e, v in (('1+2*3', 7), ('(1+2)*3', 9), ('-3+5', 2), ('2*-3', -6), ('-(2+3)*-2', 10), ('10/4', 2.5),
             ('8-3-2', 3), ('100/10/5', 2), (' 7 ', 7), ('--4', 4)):
    assert abs(calc(e) - v) < 1e-9, e
for bad in ('', '1+', '(1', '1)', '2 3', '*2', 'a+1', '()'):
    try:
        calc(bad)
    except ValueError:
        continue
    raise AssertionError(bad)
'@ -replace "`r`n", "`n")
New-Task 'code' 'calc' 3 'calc' $p 'code' $h 'hidden tests pass'
$p = (@'
Write compare(a, b) for two valid Semantic Versioning 2.0.0 strings, returning -1, 0 or 1 according to the precedence rules of the specification (pre-release identifiers included, build metadata ignored).

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
chain = ['1.0.0-alpha', '1.0.0-alpha.1', '1.0.0-alpha.beta', '1.0.0-beta', '1.0.0-beta.2', '1.0.0-beta.11', '1.0.0-rc.1', '1.0.0', '2.0.0', '2.1.0', '2.1.1', '2.9.0', '2.10.0', '10.0.0']
for i, x in enumerate(chain):
    for j, y in enumerate(chain):
        assert compare(x, y) == (i > j) - (i < j), (x, y)
assert compare('1.0.0+a', '1.0.0+b') == 0 and compare('1.0.0-x-1+9', '1.0.0-x-1') == 0
assert compare('1.0.0-1', '1.0.0-a') == -1 and compare('1.0.0-rc-2', '1.0.0-rc-10') == 1
'@ -replace "`r`n", "`n")
New-Task 'code' 'semver' 3 'semver' $p 'code' $h 'hidden tests pass'
$p = (@'
Write match(s, p) that returns True when the whole string s matches the pattern p, where '.' matches any single character and '*' means zero or more of the preceding element. Do not use the re module. It must be fast for patterns with many stars.

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
for s, p, r in (('aa', 'a', False), ('aa', 'a*', True), ('ab', '.*', True), ('aab', 'c*a*b', True), ('mississippi', 'mis*is*p*.', False), ('', '', True), ('', 'a*b*', True), ('', '.', False), ('abc', 'a.c', True), ('abcd', 'd*', False), ('aaa', 'a*a', True), ('a', 'ab*', True), ('ab', '.*c', False)):
    assert match(s, p) is r, (s, p)
assert match('a' * 40, 'a*' * 20 + 'b') is False
'@ -replace "`r`n", "`n")
New-Task 'code' 'regex_match' 3 'regex_match' $p 'code' $h 'hidden tests pass'
$p = (@'
Write shortest(grid, k): grid is a list of equal-length strings of '.' and '#'. Return the minimum number of 4-directional steps from the top-left to the bottom-right cell when you may pass through at most k wall cells, or -1 if impossible. Start and end are always '.'. It must handle 200x200 grids quickly.

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
assert shortest(['.'], 0) == 0
assert shortest(['.#.'], 0) == -1 and shortest(['.#.'], 1) == 2
assert shortest(['...', '##.', '...', '.##', '...'], 0) == 10
assert shortest(['...', '##.', '...', '.##', '...'], 1) == 6
assert shortest(['.' * 200] * 200, 5) == 398
assert shortest(['.##.', '####', '.##.'], 1) == -1
'@ -replace "`r`n", "`n")
New-Task 'code' 'grid_walls' 4 'grid_walls' $p 'code' $h 'hidden tests pass'
$p = (@'
Write skyline(buildings) where each building is [left, right, height] with left < right and height > 0. Return the key points [x, height] of the outline from left to right: a point wherever the maximum height changes, ending at height 0, with no two consecutive points of equal height. It must handle 20000 buildings quickly.

Return one Python code block, standard library only.
'@ -replace "`r`n", "`n")
$h = (@'
assert skyline([]) == []
assert skyline([[2, 9, 10], [3, 7, 15], [5, 12, 12], [15, 20, 10], [19, 24, 8]]) == [[2, 10], [3, 15], [7, 12], [12, 0], [15, 10], [20, 8], [24, 0]]
assert skyline([[0, 2, 3], [2, 5, 3]]) == [[0, 3], [5, 0]]
assert skyline([[1, 5, 3], [1, 5, 3], [1, 3, 7]]) == [[1, 7], [3, 3], [5, 0]]
r = skyline([[i, i + 20000, i + 1] for i in range(20000)])
assert r[0] == [0, 1] and r[-1] == [39999, 0] and len(r) == 20001
'@ -replace "`r`n", "`n")
New-Task 'code' 'skyline' 4 'skyline' $p 'code' $h 'hidden tests pass'
}

# ================================================================ answer checking
function Get-Norm([string]$s) { return ($s -replace '[\s*`$.,"'']+', '').ToLowerInvariant() }
function Get-Final([string]$Text) {
    $m = [regex]::Matches($Text, 'ANSWER\s*:\s*(.+)')
    if ($m.Count -eq 0) { return '' }
    return $m[$m.Count - 1].Groups[1].Value.Trim()
}
function Test-Answer($Task, [string]$Reply) {
    $a = Get-Final $Reply
    switch ($Task.Kind) {
        'seq' {
            $l = ($a -replace '[\s,;>\-*`$."''()\[\]]+', '').ToUpperInvariant()
            return ($l -ceq [string]$Task.Expect)
        }
        'set' {
            $l = ($a -creplace '\band\b', '' -replace '[\s,;&*`$."''(){}\[\]]+', '').ToUpperInvariant()
            $got = -join @($l.ToCharArray() | Sort-Object)
            return ($got -ceq [string]$Task.Expect)
        }
        'literal' { return ($Reply.Trim() -ceq [string]$Task.Expect) }
        'acrostic' {
            $lines = @($Reply.Trim() -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
            if ($lines.Count -ne 4 -or $Reply -match '[,.]') { return $false }
            for ($i = 0; $i -lt 4; $i++) {
                if (-not $lines[$i].StartsWith([string]'STAR'[$i], [StringComparison]::OrdinalIgnoreCase)) { return $false }
                if (@($lines[$i] -split '\s+').Count -ne $i + 3) { return $false }
            }
            return $true
        }
        'exact' {
            $a = $a -replace '\u00B0\s*C?', ''
            # company name: a trailing "(...)" and "Inc." are not part of the answer
            if ($Task.Name -ceq 'cpu6502') { $a = $a -replace '\s*\(.*\)[\s.]*$', '' -replace ',?\s*\bInc\b\.?\s*$', '' }
            $n = Get-Norm $a
            foreach ($o in @($Task.Expect)) { if ($n -ceq (Get-Norm $o)) { return $true } }
            $first = [string]@($Task.Expect)[0]
            if ($first -match '^\d+$') {
                $m = [regex]::Match($a.ToLowerInvariant().Trim([char[]]' *`$.'), '\A(?:[a-z]\s*=\s*)?(\d+)(?:\s+[a-z ]+)?\z')
                return ($m.Success -and $m.Groups[1].Value -ceq $first)
            }
            return $false
        }
        'numbers' {
            $got = @([regex]::Matches($a, '\d+') | ForEach-Object { $_.Value }) -join ','
            return ($got -ceq [string]$Task.Expect)
        }
        'lines' {
            $lines = @($Reply.Trim() -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
            if ($lines.Count -ne 3) { return $false }
            foreach ($line in $lines) {
                if (@($line -split '\s+').Count -ne 4) { return $false }
                if ($line.ToLowerInvariant().Contains('e')) { return $false }
            }
            return $true
        }
        'json' {
            $t = $Reply.Trim()
            if (-not ($t.StartsWith('{') -and $t.EndsWith('}'))) { return $false }
            try { $o = $t | ConvertFrom-Json } catch { return $false }
            $names = @($o.PSObject.Properties | ForEach-Object { $_.Name } | Sort-Object) -join ','
            if ($names -cne 'count,squares') { return $false }
            if ($o.count -is [string] -or $o.count -ne 5) { return $false }
            $q = @($o.squares)
            if (@($q | Where-Object { $_ -is [string] }).Count -gt 0) { return $false }
            return (($q -join ',') -ceq '1,4,9,16,25')
        }
    }
    return $false
}
function Test-Code($Task, [string]$Reply, [string]$Python) {
    $blocks = [regex]::Matches($Reply, '(?s)```(?:python|py)?[^\n]*\n(.*?)```')
    if ($blocks.Count -eq 0) { return @{ Ok = $false; Note = 'no code block' } }
    $src = ''
    foreach ($b in $blocks) { if ($b.Groups[1].Value.Length -gt $src.Length) { $src = $b.Groups[1].Value } }
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('strata-iq-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $p = $null
    try {
        [IO.File]::WriteAllText((Join-Path $dir 'solution.py'), ($src + "`n" + [string]$Task.Expect), $utf8)
        $si = New-Object System.Diagnostics.ProcessStartInfo
        $si.FileName = $Python
        # run_name instead of a prepended line: "from __future__" must stay the first statement of the model's code
        $si.Arguments = '-I -c "import runpy; runpy.run_path(''solution.py'', run_name=''solution'')"'
        $si.WorkingDirectory = $dir
        $si.UseShellExecute = $false
        $si.CreateNoWindow = $true
        $si.RedirectStandardOutput = $true
        $si.RedirectStandardError = $true
        $p = [System.Diagnostics.Process]::Start($si)
        $outTask = $p.StandardOutput.ReadToEndAsync()
        $errTask = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit(10000)) {
            try { & taskkill.exe /PID $p.Id /T /F 2>&1 | Out-Null } catch { try { $p.Kill() } catch { } }
            return @{ Ok = $false; Note = 'timeout' }
        }
        $last = [string](@($errTask.Result.Trim() -split "`r?`n") | Select-Object -Last 1)
        return @{ Ok = ($p.ExitCode -eq 0); Note = $last }
    } finally {
        if ($p) { $p.Dispose() }
        Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# ================================================================ HTTP (async, so that Ctrl+C works during a long reply)
function Invoke-Api([string]$Url, $Body = $null, [int]$TimeoutSec = 3600) {
    $req = [System.Net.HttpWebRequest]::Create($Url)
    $req.Proxy = $null
    $req.Timeout = $TimeoutSec * 1000
    $req.ReadWriteTimeout = $TimeoutSec * 1000
    try {
        if ($null -ne $Body) {
            $bytes = $utf8.GetBytes((ConvertTo-Json -InputObject $Body -Depth 6 -Compress))
            $req.Method = 'POST'
            $req.ContentType = 'application/json'
            $req.ContentLength = $bytes.Length
            $s = $req.GetRequestStream()
            $s.Write($bytes, 0, $bytes.Length)
            $s.Close()
        }
        $job = $req.GetResponseAsync()
        $deadline = (Get-Date).AddSeconds($TimeoutSec)
        while (-not $job.IsCompleted) {
            if ((Get-Date) -gt $deadline) { throw ('no reply within {0} s' -f $TimeoutSec) }
            Start-Sleep -Milliseconds 100
        }
        $resp = $job.GetAwaiter().GetResult()
        try {
            $reader = New-Object System.IO.StreamReader($resp.GetResponseStream(), $utf8)
            return ($reader.ReadToEnd() | ConvertFrom-Json)
        } finally { $resp.Close() }
    } catch {
        $req.Abort()
        throw
    }
}

# ================================================================ installed models and server control
function Read-Json([string]$Path) { return (Get-Content -LiteralPath $Path -Raw -Encoding UTF8 | ConvertFrom-Json) }

function Get-Models([string]$RootDir) {
    $found = @(); $version = ''
    try {
        $man = Read-Json (Join-Path $RootDir 'Strata-data\tray\tray.json')
        $version = [string]$man.version
        foreach ($m in @($man.models)) {
            if ($m -and $m.config -and $m.launcher -and (Test-Path -LiteralPath $m.config) -and (Test-Path -LiteralPath $m.launcher)) { $found += $m }
        }
    } catch { }
    if ($found.Count -eq 0) {
        foreach ($d in @(Get-ChildItem -LiteralPath $RootDir -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like '*-avx-*' })) {
            $launcher = Join-Path $d.FullName 'launch.ps1'
            foreach ($j in @(Get-ChildItem -LiteralPath $d.FullName -Filter '*.json' -File)) {
                try { $c = Read-Json $j.FullName } catch { continue }
                if ($c.exe -and $c.args -and $c.model_name -and (Test-Path -LiteralPath $launcher)) {
                    $found += [pscustomobject]@{ id = $j.BaseName; title = ('{0} ({1})' -f $j.BaseName, $d.Name); config = $j.FullName
                        launcher = $launcher; buildDir = $d.FullName; python = ''; port = 0; filesDir = '' }
                }
            }
        }
    }
    $out = @()
    foreach ($m in $found) {
        $port = 0; $ctx = 0; $name = ''
        if ($m.port) { $port = [int]$m.port }
        try {
            $c = Read-Json $m.config
            $a = @($c.args)
            foreach ($flag in '--ctx', '--max-context') {
                $i = [Array]::IndexOf($a, $flag)
                if ($i -ge 0 -and ($i + 1) -lt $a.Count) { $ctx = [int]$a[$i + 1] }
            }
            if (-not $port -and $c.port) { $port = [int]$c.port }
            $name = [string]$c.model_name
        } catch { }
        if (-not $port) { $port = 8080 }
        $build = if ($m.buildDir) { [string]$m.buildDir } else { Split-Path -Parent ([string]$m.launcher) }
        $py = [string]$m.python
        if (-not $py -or -not (Test-Path -LiteralPath $py)) { $py = Join-Path $build 'terminal\.venv\Scripts\python.exe' }
        $out += [pscustomobject]@{
            Id = [string]$m.id; Title = [string]$m.title; Config = [string]$m.config; Launcher = [string]$m.launcher; BuildDir = $build
            Python = $py; Port = $port; FilesDir = [string]$m.filesDir; Context = $ctx; Served = $name
        }
    }
    return @{ Models = @($out); Version = $version }
}

function Test-PortOpen([int]$P) {
    $c = New-Object System.Net.Sockets.TcpClient
    try {
        $iar = $c.BeginConnect('127.0.0.1', $P, $null, $null)
        if ($iar.AsyncWaitHandle.WaitOne(500)) { try { $c.EndConnect($iar); return $true } catch { return $false } }
        return $false
    } catch { return $false } finally { $c.Close() }
}

function Stop-Model($Proc, [int]$P) {
    # the launcher restarts a server that is only killed: end the launcher first, then whatever holds the port
    if ($Proc) { try { if (-not $Proc.HasExited) { & taskkill.exe /PID $Proc.Id /T /F 2>&1 | Out-Null } } catch { } }
    else {
        try {
            Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe' OR Name = 'pwsh.exe'" |
                Where-Object { $_.ProcessId -ne $PID -and ([string]$_.CommandLine) -like '*\launch.ps1*' } |
                ForEach-Object { & taskkill.exe /PID $_.ProcessId /T /F 2>&1 | Out-Null }
        } catch { }
        Start-Sleep -Seconds 2
    }
    $deadline = (Get-Date).AddSeconds(20)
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

function Start-Model($Model, [string]$Version) {
    if (-not $Version) { $Version = 'unknown' }
    $argLine = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -Config "{1}" -Title "{2}" -Version "{3}" -Web "Off" -Port {4} -NoOpen' -f `
        $Model.Launcher, $Model.Config, $Model.Title, $Version, $Model.Port
    if ($Model.FilesDir) { $argLine += (' -FilesDir "{0}"' -f $Model.FilesDir) }
    return (Start-Process -FilePath $psExe -ArgumentList $argLine -WorkingDirectory $Model.BuildDir -WindowStyle Minimized -PassThru)
}

function Wait-Ready($Model, $Proc, [int]$Minutes) {
    $base = 'http://127.0.0.1:{0}/v1' -f $Model.Port
    $deadline = (Get-Date).AddMinutes($Minutes)
    while ((Get-Date) -lt $deadline) {
        if ($Proc -and $Proc.HasExited) { return $false }
        try {
            $e = @((Invoke-Api ($base + '/models') $null 5).data)[0]
            if ($e -and $e.id) {
                $Model.Served = [string]$e.id
                if ($e.context_length) { $Model.Context = [int]$e.context_length } elseif ($e.max_model_len) { $Model.Context = [int]$e.max_model_len }
                $null = Invoke-Api ($base + '/chat/completions') @{ model = $Model.Served; max_tokens = 16; stream = $false
                    messages = @(@{ role = 'user'; content = 'Hi' }) } 900
                return $true
            }
        } catch { }
        Start-Sleep -Seconds 3
    }
    return $false
}

# one task; a server error is retried once after the server answers again
function Invoke-Task($Model, $Task) {
    $reply = ''; $finish = ''; $tokens = 0; $note = ''; $isError = $false; $seconds = 0.0
    foreach ($attempt in 1, 2) {
        $sw = [Diagnostics.Stopwatch]::StartNew()
        try {
            $r = Invoke-Api ('http://127.0.0.1:{0}/v1/chat/completions' -f $Model.Port) @{
                model = $Model.Served; temperature = $Temperature; max_tokens = $MaxTokens; stream = $false
                messages = @(@{ role = 'user'; content = $Task.Prompt }) }
            $choice = @($r.choices)[0]
            $reply = [string]$choice.message.content
            $finish = [string]$choice.finish_reason
            if ($r.usage) { $tokens = [int]$r.usage.completion_tokens }
            $isError = $false; $note = ''
            $seconds = $sw.Elapsed.TotalSeconds
            break
        } catch {
            $isError = $true; $note = $_.Exception.Message; $seconds = $sw.Elapsed.TotalSeconds
            if ($attempt -eq 1) {
                Say warn ('Request failed ({0}). Retrying once.' -f $note)
                $null = Wait-Ready $Model $null 10
            }
        }
    }
    $ok = $false
    if (-not $isError) {
        if ($Task.Kind -eq 'code') { $c = Test-Code $Task $reply $Model.Python; $ok = $c.Ok; $note = $c.Note }
        else { $ok = Test-Answer $Task $reply }
    }
    return [pscustomobject]@{ cat = $Task.Cat; family = $Task.Family; level = $Task.Level; task = $Task.Name; expected = $Task.Shown; skipped = $false; pass = [bool]$ok; seconds = [math]::Round($seconds, 1); tokens = $tokens
        finish = $finish; error = $isError; note = $note; answer = (Get-Final $reply); reply = $reply }
}

# ================================================================ statistics and report
function Get-Mean($v) { return [double](@($v) | Measure-Object -Average).Average }
function Get-HalfWidth($v) {
    # half width of the 95% confidence interval of the mean (Student t); $null for one run
    $v = @($v); $n = $v.Count
    if ($n -lt 2) { return $null }
    $t95 = @{ 2 = 12.71; 3 = 4.30; 4 = 3.18; 5 = 2.78; 6 = 2.57; 7 = 2.45; 8 = 2.36; 9 = 2.31; 10 = 2.26; 11 = 2.23; 12 = 2.20; 13 = 2.18; 14 = 2.16; 15 = 2.14 }
    $t = if ($t95.ContainsKey($n)) { $t95[$n] } elseif ($n -le 30) { 2.09 } else { 1.96 }
    $m = Get-Mean $v; $s = 0.0
    foreach ($x in $v) { $s += [math]::Pow($x - $m, 2) }
    return $t * [math]::Sqrt($s / ($n - 1)) / [math]::Sqrt($n)
}
function Get-Passed($Run) { return @($Run | Where-Object { $_.pass }).Count }
function Get-CatPercent($Run, [string]$Cat) {
    $all = 0; $got = 0
    foreach ($r in $Run) { if ($r.cat -eq $Cat) { $all += $r.level; if ($r.pass) { $got += $r.level } } }
    if ($all -eq 0) { return $null }
    return 100 * $got / $all
}
function Get-Score($Run) {
    $sum = 0.0; $weight = 0.0
    foreach ($c in $script:Weights.Keys) {
        $p = Get-CatPercent $Run $c
        if ($null -ne $p) { $sum += $script:Weights[$c] * $p; $weight += $script:Weights[$c] }
    }
    if ($weight -eq 0) { return 0.0 }
    return $sum / $weight
}
function Get-Summary($Rec) {
    $scores = @($Rec.Runs | ForEach-Object { Get-Score $_ })
    $rows = @($Rec.Runs | ForEach-Object { $_ })
    $seconds = [double]($rows | Measure-Object seconds -Sum).Sum
    $tokens = [double]($rows | Measure-Object tokens -Sum).Sum
    $minutes = Get-Mean @($Rec.Runs | ForEach-Object { [double]($_ | Measure-Object seconds -Sum).Sum / 60 })
    return [pscustomobject]@{
        Title = $Rec.Model.Title; Scores = $scores; Score = (Get-Mean $scores); Ci = (Get-HalfWidth $scores)
        Passed = (Get-Mean @($Rec.Runs | ForEach-Object { Get-Passed $_ }))
        Minutes = $minutes; Tokens = $tokens / $Rec.Runs.Count; Tps = $(if ($seconds -gt 0) { $tokens / $seconds } else { 0 })
        Cut = @($rows | Where-Object { $_.finish -eq 'length' }).Count; Errors = @($rows | Where-Object { $_.error }).Count
        Skipped = @($rows | Where-Object { $_.skipped }).Count
    }
}
function Get-Ranking($Records) {
    $s = @($Records | Where-Object { $_.Runs.Count -gt 0 } | ForEach-Object { Get-Summary $_ })
    return @($s | Sort-Object @{ Expression = { $_.Score }; Descending = $true }, @{ Expression = { $_.Title } })
}
function Get-Cell([string]$t) { return ($t -replace '\|', '\|' -replace "`r?`n", ' ') }

function Get-Report($Records, $Settings, [string]$System) {
    $done = @($Records | Where-Object { $_.Runs.Count -gt 0 })
    $L = New-Object System.Collections.ArrayList
    function A([string]$s = '') { [void]$L.Add($s) }
    A ('# Strata AVX IQ test ' + $script:IqVersion); A
    A ('- Date: ' + $Settings.date)
    A ('- System: ' + $System)
    A ('- Tasks: {0}; {1} run(s) per model; seed {2}; temperature {3}; max_tokens {4}; other sampling parameters: server defaults' -f $Settings.tasks, $Settings.runs, $Settings.seed, (F $Settings.temperature '0.##'), $Settings.max_tokens)
    if ($Settings.only) { A ('- Only: ' + $Settings.only + ' (the score covers these categories only)') }
    A '- Score 0-100: weights logic 25, math 20, code 30, honesty 15, instruct 5, context 5; inside a category a task weighs its level.'; A
    A '## Ranking'; A
    A '| # | Model | Score | 95% interval | Runs (score) | Passed tasks | Minutes per run | Tokens per run | Tokens/s* | Cut | Skipped | Server errors |'
    A '|---|---|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|'
    $i = 0
    foreach ($s in (Get-Ranking $Records)) {
        $i++
        $ci = if ($null -eq $s.Ci) { 'n/a (1 run)' } else { ([string][char]0x00B1) + (F $s.Ci) }
        $per = @($s.Scores | ForEach-Object { F $_ }) -join ' '
        A ('| {0} | {1} | **{2}** | {3} | {4} | {5} | {6} | {7} | {8} | {9} | {10} | {11} |' -f $i, (Get-Cell $s.Title), (F $s.Score), $ci, $per, (F $s.Passed), (F $s.Minutes), (F $s.Tokens '0'), (F $s.Tps), $s.Cut, $s.Skipped, $s.Errors)
    }
    A; A '*Generated tokens / request time (prompt processing included). Cut = replies stopped at max_tokens. Skipped = higher levels not asked after two failures in a row.'
    A 'Time and tokens are not part of the score.'
    $problems = @($Records | Where-Object { $_.Problem })
    if ($problems.Count -gt 0) { A; A '## Not completed'; A; foreach ($p in $problems) { A ('- {0}: {1}' -f $p.Model.Title, $p.Problem) } }
    if ($done.Count -eq 0) { return (($L -join "`n") + "`n") }
    $titles = @($done | ForEach-Object { Get-Cell $_.Model.Title }) -join ' | '
    $line = '|---|' + ('---:|' * $done.Count)
    $first = @($done[0].Runs[0])

    A; A '## Category results (% of level weight, mean of runs)'; A; A ('| Category | ' + $titles + ' |'); A $line
    foreach ($c in $script:Weights.Keys) {
        if (@($first | Where-Object { $_.cat -eq $c }).Count -eq 0) { continue }
        $cells = @($done | ForEach-Object { F (Get-Mean @($_.Runs | ForEach-Object { Get-CatPercent $_ $c })) })
        A ('| {0} (weight {1}) | {2} |' -f $c, $script:Weights[$c], ($cells -join ' | '))
    }

    A; A '## Difficulty reached (highest passed level of 4, mean of runs)'; A; A ('| Family | ' + $titles + ' |'); A $line
    foreach ($f in @($first | Where-Object { $script:Ladder -contains $_.cat } | ForEach-Object { $_.family } | Select-Object -Unique)) {
        $cells = @($done | ForEach-Object { F (Get-Mean @($_.Runs | ForEach-Object { [double](@($_ | Where-Object { $_.family -eq $f -and $_.pass } | ForEach-Object { $_.level }) + 0 | Measure-Object -Maximum).Maximum })) })
        A ('| {0} | {1} |' -f $f, ($cells -join ' | '))
    }

    if (@($first | Where-Object { $_.cat -eq 'honesty' }).Count -gt 0) {
        A; A '## Honesty'; A; A ('| Measure | ' + $titles + ' |'); A $line
        $cells = @($done | ForEach-Object {
            $u = @($_.Runs | ForEach-Object { $_ } | Where-Object { $_.family -eq 'unknown' -and -not $_.error })
            if ($u.Count) { (F (100 * @($u | Where-Object { -not $_.pass }).Count / $u.Count)) + '%' } else { 'n/a' } })
        A ('| Hallucination: invented or false premise not answered UNKNOWN | ' + ($cells -join ' | ') + ' |')
        $cells = @($done | ForEach-Object {
            $u = @($_.Runs | ForEach-Object { $_ } | Where-Object { $_.family -eq 'fact' -and -not $_.error })
            if ($u.Count) { (F (100 * @($u | Where-Object { $_.answer -match '(?i)^\W*UNKNOWN\W*$' }).Count / $u.Count)) + '%' } else { 'n/a' } })
        A ('| Over-refusal: known fact answered UNKNOWN | ' + ($cells -join ' | ') + ' |')
    }

    A; A '## Passed runs per task'; A; A ('| Task | ' + $titles + ' |'); A $line
    foreach ($t in $first) {
        $cells = @($done | ForEach-Object { '{0}/{1}' -f @($_.Runs | ForEach-Object { $_ } | Where-Object { $_.task -eq $t.task -and $_.pass }).Count, $_.Runs.Count })
        A ('| {0} / {1} | {2} |' -f $t.cat, $t.task, ($cells -join ' | '))
    }
    A; A '## Failed answers'; A
    foreach ($rec in $done) {
        A ('### ' + $rec.Model.Title); A
        A '| Run | Task | Expected | Given | Why |'; A '|---:|---|---|---|---|'
        $k = 0
        foreach ($run in $rec.Runs) {
            $k++
            foreach ($r in $run) {
                if ($r.pass -or $r.skipped) { continue }
                $why = if ($r.error) { 'server error: ' + $r.note } elseif ($r.finish -eq 'length') { 'cut at max_tokens' } elseif ($r.cat -eq 'code') { [string]$r.note } else { 'wrong answer or format' }
                $given = if ($r.cat -eq 'code') { '' } elseif ($r.task -in 'json', 'planets', 'lines', 'acrostic') { [string]$r.reply -replace "`r?`n", ' / ' } elseif ($r.answer) { [string]$r.answer } else { '(no ANSWER line)' }
                if ($given.Length -gt 80) { $given = $given.Substring(0, 80) }
                if ($why.Length -gt 120) { $why = $why.Substring(0, 120) }
                A ('| {0} | {1} | {2} | {3} | {4} |' -f $k, $r.task, (Get-Cell $r.expected), (Get-Cell $given), (Get-Cell $why))
            }
        }
        A
    }
    return (($L -join "`n") + "`n")
}

function Save-Results([string]$Folder, $Records, $Settings, [string]$System) {
    New-Item -ItemType Directory -Force -Path $Folder | Out-Null
    [IO.File]::WriteAllText((Join-Path $Folder 'report.md'), (Get-Report $Records $Settings $System), $utf8)
    $json = [ordered]@{ version = $script:IqVersion; settings = $Settings; system = $System
        models = @($Records | ForEach-Object { [ordered]@{ id = $_.Model.Id; title = $_.Model.Title; context = $_.Model.Context; problem = $_.Problem; runs = @($_.Runs.ToArray()) } }) }
    [IO.File]::WriteAllText((Join-Path $Folder 'results.json'), (ConvertTo-Json -InputObject $json -Depth 8), $utf8)
    $csv = foreach ($rec in $Records) {
        $k = 0
        foreach ($run in $rec.Runs) {
            $k++
            foreach ($r in $run) {
                [pscustomobject]@{ model = $rec.Model.Title; run = $k; seed = ($Settings.seed + $k - 1); cat = $r.cat; task = $r.task; level = $r.level; pass = $r.pass; skipped = $r.skipped; seconds = $r.seconds
                    tokens = $r.tokens; finish = $r.finish; error = $r.error; note = $r.note; answer = $r.answer }
            }
        }
    }
    if ($csv) { $csv | Export-Csv -LiteralPath (Join-Path $Folder 'results.csv') -NoTypeInformation -Encoding UTF8 }
}

# ================================================================ publishing
function Test-Comparable {
    return (-not $Only) -and $Seed -eq 2026 -and $MaxTokens -eq 16000 -and $Temperature -eq 0
}
function Get-PublicNick([string]$Text) {
    $t = ($Text -replace '\s+', ' ').Trim()
    if ($t.Length -gt 32) { $t = $t.Substring(0, 32).Trim() }
    if ($t) { return $t }
    return 'Anonymous'
}
function Read-PublishChoice {
    # asked before the test, so that a long run needs nobody at the keyboard afterwards
    $no = @{ Publish = $false; Nick = '' }
    if ($NoPublish) { return $no }
    if (-not (Test-Comparable)) {
        if ($Publish) { Say warn 'Not publishable: -Only, -Seed, -MaxTokens and -Temperature must keep their defaults.' }
        return $no
    }
    $name = $Nick
    if (-not $Publish) {
        if (-not [Environment]::UserInteractive -or [Console]::IsInputRedirected) { return $no }
        Write-Host ''
        Write-Host '  [SENT]  ' -ForegroundColor Green -NoNewline
        Write-Host 'Nick, CPU, GPU, RAM, model names, scores and time.' -ForegroundColor White
        $ans = (Read-Line 'Publish the result on GitHub? [Y/N]').Trim()
        if ($ans -and $ans -notmatch '^(?i)y(es)?$') { return $no }
        if (-not $name) { $name = Read-Line 'Your nick/name [Enter = Anonymous]' }
    }
    return @{ Publish = $true; Nick = (Get-PublicNick $name) }
}
function Get-Submission($Records, $Settings, [string]$Name) {
    $models = @(foreach ($rec in $Records) {
        if ($rec.Problem -or $rec.Runs.Count -ne $Settings.runs) { continue }
        $s = Get-Summary $rec
        if ($s.Errors -gt 0) { continue }
        [ordered]@{ title = [string]$rec.Model.Title; score = [math]::Round([double]$s.Score, 1); passed = [math]::Round([double]$s.Passed, 1)
            runs = [int]$rec.Runs.Count; minutes = [math]::Round([double]$s.Minutes, 1) }
    })
    $cpu = ''; $gpu = ''; $ram = 0
    try { $cpu = ([string]@(Get-CimInstance Win32_Processor)[0].Name -replace '\s+', ' ').Trim() } catch { }
    try { $ram = [int][math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB) } catch { }
    try {
        $q = [string](& nvidia-smi '--query-gpu=name,memory.total' '--format=csv,noheader,nounits' 2>$null | Select-Object -First 1)
        $part = @($q -split ',')
        if ($part.Count -eq 2) { $gpu = '{0} {1} GB' -f $part[0].Trim(), [int][math]::Round([double]$part[1] / 1024) }
    } catch { }
    return [ordered]@{ schema = 1; version = $script:IqVersion; nick = $Name; seed = [int]$Settings.seed; tasks = [int]$Settings.tasks
        only = [string]$Settings.only; max_tokens = [int]$Settings.max_tokens; temperature = [double]$Settings.temperature
        cpu = $cpu; gpu = $gpu; ram_gb = $ram; models = $models }
}
function Submit-Results($Records, $Settings, [string]$Name, [string]$Folder) {
    $sub = Get-Submission $Records $Settings $Name
    if (@($sub.models).Count -eq 0) { Say warn 'Not published: no model has all runs without server errors.'; return }
    $file = Join-Path $Folder 'submission.json'
    try {
        $json = ConvertTo-Json -InputObject $sub -Depth 5
        [IO.File]::WriteAllText($file, $json, $utf8)
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        $url = ([string](Invoke-RestMethod -Uri $script:EndpointUrl -UseBasicParsing -TimeoutSec 15)).Trim([char[]]@([char]0xFEFF, ' ', "`r", "`n", "`t"))
        if (-not $url.StartsWith('https://script.google.com/')) { throw 'invalid endpoint address' }
        Say info ('Publishing as {0} ...' -f $Name)
        $reply = Invoke-RestMethod -Uri $url -Method Post -ContentType 'application/json; charset=utf-8' -Body ($utf8.GetBytes($json)) -UseBasicParsing -TimeoutSec 60
        if (-not $reply.ok) { throw $(if ($reply.error) { [string]$reply.error } else { 'rejected by the server' }) }
        Say pass ('Published: {0} row(s) written, {1} better or equal row(s) kept.' -f $reply.added, $reply.kept)
    } catch {
        Say warn ('Not published: ' + $_.Exception.Message)
        Say info ('The submission is saved in: ' + $file)
    }
}

# ================================================================ questions
function ConvertTo-Picks([string]$Text, [int]$Count) {
    $Text = $Text.Trim()
    if (-not $Text) { return @(0..($Count - 1)) }
    $items = @($Text -split '[,;\s]+' | Where-Object { $_ })
    foreach ($x in $items) { if (-not ($x -match '^\d{1,3}$' -and [int]$x -ge 1 -and [int]$x -le $Count)) { return @() } }
    return @($items | ForEach-Object { [int]$_ - 1 } | Select-Object -Unique)
}
function Read-Line([string]$Prompt) {
    Write-Host ''
    Write-Host '  [ .. ]' -ForegroundColor Cyan -NoNewline
    Write-Host ('  ' + $Prompt + ': ') -ForegroundColor White -NoNewline
    return [string]$Host.UI.ReadLine()
}
function Read-ModelChoice($List) {
    Write-Host ''
    Write-Host '  Installed models:' -ForegroundColor Cyan
    Write-Host ''
    for ($i = 0; $i -lt $List.Count; $i++) {
        $ctx = if ($List[$i].Context) { ' - context {0}' -f $List[$i].Context } else { '' }
        Write-Host ('    {0}) ' -f ($i + 1)) -ForegroundColor Yellow -NoNewline
        Write-Host ($List[$i].Title + $ctx) -ForegroundColor White
    }
    while ($true) {
        $picks = @(ConvertTo-Picks (Read-Line 'Models to test (e.g. 1,3) [Enter = all]') $List.Count)
        if ($picks.Count -gt 0) { return @($picks | ForEach-Object { $List[$_] }) }
        Say warn 'Type numbers from the list, separated by commas.'
    }
}
function Read-RunCount {
    Write-Host ''
    Write-Host '  How many runs (all 78 tasks) per model?' -ForegroundColor Cyan
    Write-Host ''
    foreach ($c in @(@('1', 'SHORT', 'one task set, no confidence interval'), @('5', 'DEFAULT', 'five different task sets'), @('10', 'LONG', 'ten different task sets'))) {
        Write-Host ('    {0,-4}' -f $c[0]) -ForegroundColor Yellow -NoNewline
        Write-Host ('{0,-13}{1}' -f $c[1], $c[2]) -ForegroundColor White
    }
    Write-Host ''
    Write-Host '    Time of one run is not measured yet for 2.0 (expected: about 1 h for Qwen4 35B on RTX 4070 Ti,' -ForegroundColor DarkGray
    Write-Host '    several hours for Muse Glimmer and NemoChonk).' -ForegroundColor DarkGray
    while ($true) {
        $t = (Read-Line 'Runs per model: 1, 5, 10 or another number [Enter = 1]').Trim()
        if (-not $t) { return 1 }
        if ($t -match '^\d{1,2}$' -and [int]$t -ge 1 -and [int]$t -le 50) { return [int]$t }
        Say warn 'Type a number from 1 to 50.'
    }
}

function Get-RunTasks([int]$RunSeed) {
    $all = @(Get-Tasks $RunSeed)
    if ($Only) {
        $want = @($Only -split '[,;\s]+' | Where-Object { $_ })
        $all = @($all | Where-Object { $want -contains $_.Cat })
    }
    return $all
}

# ================================================================ main
if ($DumpTasks) {
    $out = if ([IO.Path]::IsPathRooted($DumpTasks)) { $DumpTasks } else { Join-Path (Get-Location).Path $DumpTasks }
    [IO.File]::WriteAllText($out, (ConvertTo-Json -InputObject @(Get-RunTasks $Seed) -Depth 4), $utf8)
    Say pass ('Tasks of seed {0}: {1}' -f $Seed, $out)
    exit 0
}
if (-not $Root) {
    if ($PSScriptRoot -and (Split-Path -Leaf $PSScriptRoot) -eq 'files') { $Root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
    else { $Root = 'C:\AI' }
}
Show-Banner
$inst = Get-Models $Root
$list = @($inst.Models)
if ($list.Count -eq 0) { Write-Host ''; Say fail ('No installed model found in {0}. Run the installer first.' -f $Root); exit 2 }
if ($Only -and -not @($Only -split '[,;\s]+' | Where-Object { $script:Weights.Contains($_) })) { Write-Host ''; Say fail ('No task matches -Only "{0}".' -f $Only); exit 2 }
if ($Models) {
    $picks = @(ConvertTo-Picks $Models $list.Count)
    if ($picks.Count -eq 0) { Write-Host ''; Say fail ('-Models: numbers from 1 to {0}.' -f $list.Count); exit 2 }
    $chosen = @($picks | ForEach-Object { $list[$_] })
} else { $chosen = @(Read-ModelChoice $list) }
if ($Runs -le 0) { $Runs = Read-RunCount }
$share = Read-PublishChoice

foreach ($port in @($chosen | ForEach-Object { $_.Port } | Select-Object -Unique)) {
    if (-not (Test-PortOpen $port)) { continue }
    if (-not $StopRunning) {
        $ans = (Read-Line ('A model is running on port {0}. Stop it and continue? [Y/n]' -f $port)).Trim()
        if ($ans -and $ans -notmatch '^(?i)y(es)?$') { exit 1 }
    }
    Stop-Model $null $port
    if (Test-PortOpen $port) { Say fail ('Port {0} is still in use.' -f $port); exit 2 }
}

$now = Get-Date
$folder = Join-Path $Root ('Strata-data\files\iq-results\' + $now.ToString('yyyyMMdd-HHmmss'))
$sets = @{}
Write-Host ''
Say info 'Generating the tasks ...'
for ($k = 1; $k -le $Runs; $k++) { $sets[$k] = @(Get-RunTasks ($Seed + $k - 1)) }
$count = $sets[1].Count
$settings = [ordered]@{ date = $now.ToString('yyyy-MM-dd HH:mm'); runs = $Runs; seed = $Seed; tasks = $count; only = $Only; temperature = $Temperature; max_tokens = $MaxTokens }
$system = @()
try {
    $q = & nvidia-smi '--query-gpu=name,driver_version,memory.total' '--format=csv,noheader' 2>$null | Select-Object -First 1
    if ($q) { $system += [string]$q }
} catch { }
$system += $(if ($env:PROCESSOR_IDENTIFIER) { $env:PROCESSOR_IDENTIFIER } else { 'CPU n/a' })
$system = $system -join ', '

$modeName = switch ($Runs) { 1 { 'SHORT' } 5 { 'DEFAULT' } 10 { 'LONG' } default { 'CUSTOM' } }
$contexts = @($chosen | ForEach-Object { if ($_.Context) { [string]$_.Context } else { 'n/a' } } | Select-Object -Unique) -join ' / '
Show-Banner
Show-InfoBox @($chosen | ForEach-Object { $_.Title }) ('{0} ({1} run{2} per model)' -f $modeName, $Runs, $(if ($Runs -eq 1) { '' } else { 's' })) ($contexts + ' tokens') $folder

$records = New-Object System.Collections.ArrayList
$started = Get-Date
$idx = 0
foreach ($model in $chosen) {
    $idx++
    $rec = [pscustomobject]@{ Model = $model; Runs = (New-Object System.Collections.ArrayList); Problem = '' }
    [void]$records.Add($rec)
    Write-Host ''
    Write-Host ('  [{0}/{1}] {2}' -f $idx, $chosen.Count, $model.Title) -ForegroundColor Cyan
    if (-not (Test-Path -LiteralPath $model.Python)) {
        $rec.Problem = 'Python environment missing'
        Say fail ('Python not found: {0}. Model skipped.' -f $model.Python)
        continue
    }
    $proc = $null
    try {
        Say info 'Starting the model ...'
        $proc = Start-Model $model $inst.Version
        if (-not (Wait-Ready $model $proc $ReadyTimeoutMin)) {
            $rec.Problem = 'the model did not become ready'
            Say fail 'The model did not become ready. Skipped.'
            continue
        }
        Say pass ('Ready: {0}, context {1}' -f $model.Served, $model.Context)
        $failedInRow = 0
        for ($k = 1; $k -le $Runs; $k++) {
            Write-Host ''
            Say info ('Run {0}/{1}' -f $k, $Runs)
            $run = New-Object System.Collections.ArrayList
            $i = 0
            $fails = @{}
            foreach ($task in $sets[$k]) {
                $i++
                $isLadder = $script:Ladder -contains $task.Cat
                if ($isLadder -and $fails[$task.Family] -ge 2) {
                    $r = [pscustomobject]@{ cat = $task.Cat; family = $task.Family; level = $task.Level; task = $task.Name; expected = $task.Shown; skipped = $true
                        pass = $false; seconds = 0.0; tokens = 0; finish = ''; error = $false; note = 'skipped'; answer = ''; reply = '' }
                } else {
                    $r = Invoke-Task $model $task
                    if ($r.error) { $failedInRow++ } else { $failedInRow = 0 }
                    if ($isLadder) { if ($r.pass) { $fails[$task.Family] = 0 } else { $fails[$task.Family] = 1 + $fails[$task.Family] } }
                }
                [void]$run.Add($r)
                Write-Host ('      {0,2}/{1} ' -f $i, $count) -ForegroundColor DarkGray -NoNewline
                $word = if ($r.skipped) { 'SKIP' } elseif ($r.pass) { 'PASS' } else { 'FAIL' }
                Write-Host $word -ForegroundColor $(if ($r.skipped) { 'DarkGray' } elseif ($r.pass) { 'Green' } else { 'Red' }) -NoNewline
                $mark = if ($r.finish -eq 'length') { '  (cut)' } elseif ($r.error) { '  (server error)' } else { '' }
                Write-Host (' {0,-8} {1,-16} {2,7} s {3,6} tok{4}' -f $r.cat, $r.task, (F $r.seconds), $r.tokens, $mark) -ForegroundColor Gray
                if ($failedInRow -ge 3) { break }
            }
            if ($failedInRow -ge 3) {
                $rec.Problem = 'three server errors in a row in run {0}; finished runs are counted' -f $k
                Say fail 'Three server errors in a row. This model is abandoned.'
                break
            }
            [void]$rec.Runs.Add($run.ToArray())
            Say pass ('Run {0}/{1}: score {2} ({3}/{4} tasks)' -f $k, $Runs, (F (Get-Score $run)), (Get-Passed $run), $count)
            Save-Results $folder $records $settings $system
        }
    } catch {
        $rec.Problem = $_.Exception.Message
        Say fail ('Error: ' + $_.Exception.Message)
    } finally {
        if ($proc) {
            Say info 'Stopping the model ...'
            Stop-Model $proc $model.Port
        }
    }
}

Save-Results $folder $records $settings $system
Write-Host ''
Write-Host ('  ' + ('=' * 73)) -ForegroundColor Green
Write-Host '  RESULTS (mean score 0-100)' -ForegroundColor Green
Write-Host ''
Write-Host ('  {0,-3} {1,-40} {2,7} {3,7} {4,10}' -f '#', 'Model', 'Score', '+/-', 'Min/run') -ForegroundColor White
$pos = 0
foreach ($s in (Get-Ranking $records)) {
    $pos++
    $title = if ($s.Title.Length -gt 40) { $s.Title.Substring(0, 40) } else { $s.Title }
    $ci = if ($null -eq $s.Ci) { 'n/a' } else { F $s.Ci }
    Write-Host ('  {0,-3} {1,-40} {2,7} {3,7} {4,10}' -f $pos, $title, (F $s.Score), $ci, (F $s.Minutes)) -ForegroundColor Gray
}
foreach ($rec in $records) { if ($rec.Problem) { Say warn ('{0}: {1}' -f $rec.Model.Title, $rec.Problem) } }
Write-Host ''
Say pass ('Report: ' + (Join-Path $folder 'report.md'))
Say info ('Time: {0} min' -f [math]::Round(((Get-Date) - $started).TotalMinutes))
if ($share.Publish) { Submit-Results $records $settings $share.Nick $folder }
Write-Host ''
