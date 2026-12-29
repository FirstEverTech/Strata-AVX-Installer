<#
.SYNOPSIS
    Strata AVX IQ test: starts the installed models one by one, asks each the same 35 tasks N times and writes one report.

.DESCRIPTION
    For every selected model (from <Root>\Strata-data\tray\tray.json):
      1. starts it in its own minimised window (launch.ps1 + run config, the same way as the tray menu does),
      2. waits until the server answers,
      3. runs the 35 tasks -Runs times,
      4. stops it.
    Results: <Root>\Strata-data\files\iq-results\<stamp>\  report.md, results.csv, results.json
    (saved after every complete run). Nothing is sent anywhere.
    Code tasks execute model-written Python (the venv of the model) in a temporary folder, 10 s timeout, no sandbox.

.PARAMETER Root
    Installation root. Default: two folders above this script, else C:\AI

.PARAMETER Models
    Numbers from the list, e.g. -Models "1,3". Default: ask.

.PARAMETER Runs
    Full runs per model, 1-50. Default: ask (1 = SHORT, 5 = DEFAULT, 10 = LONG).

.PARAMETER MaxTokens
    max_tokens of every request. Default: 16000

.PARAMETER Temperature
    Default: 0

.PARAMETER Only
    Only these categories, e.g. -Only "code,logic" (math, logic, traps, honesty, instruct, context, code).

.PARAMETER StopRunning
    Stop a running model without asking.

.NOTES
    Version 1.0.0 (29 December 2026). Windows PowerShell 5.1 or PowerShell 7.
#>
[CmdletBinding()]
param(
    [string]$Root = '',
    [string]$Models = '',
    [ValidateRange(0, 50)][int]$Runs = 0,
    [int]$MaxTokens = 16000,
    [double]$Temperature = 0,
    [string]$Only = '',
    [int]$ReadyTimeoutMin = 20,
    [switch]$StopRunning
)

$script:IqVersion = '1.0.0'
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
    Write-BannerRow 'Measures reasoning, instructions and code, publishes nothing.'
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
    Write-Host ' [SENT]' -ForegroundColor Green -NoNewline; Write-Host '  Nothing. Results stay on this PC.' -ForegroundColor White
}

# ================================================================ tasks
$final = "`n`nThink as much as you need, then end your reply with one line in the form:`nANSWER: <answer>"
$unknown = ' If you do not know or it cannot be known, answer exactly UNKNOWN.'
$tasks = New-Object System.Collections.ArrayList
function Add-Task([string]$Cat, [string]$Name, [string]$Prompt, [string]$Kind, $Expect, [string]$Shown = '') {
    [void]$tasks.Add([pscustomobject]@{ Cat = $Cat; Name = $Name; Prompt = $Prompt; Kind = $Kind; Expect = $Expect; Shown = $Shown })
}
function Add-Exact([string]$Cat, [string]$Name, [string]$Prompt, [string[]]$Ok) { Add-Task $Cat $Name ($Prompt + $final) 'exact' $Ok $Ok[0] }

Add-Exact 'math' 'divisible' 'How many integers from 1 to 10000 are divisible by 3 or 5 but not by 7?' @('4001')
Add-Exact 'math' 'modpow' 'What is 7^2026 mod 1000?' @('649')
Add-Exact 'math' 'factorial' 'How many trailing zeros does 500! have when written in base 12?' @('247')
Add-Exact 'math' 'pattern' 'A fair coin is tossed until the pattern HHTHH appears. What is the expected number of tosses?' @('38')
Add-Exact 'math' 'paths' 'On a grid you go from (0,0) to (8,6) using only unit steps right or up. How many paths do not pass through (4,3)?' @('1778')
Add-Exact 'math' 'crt' 'Find the smallest positive integer n with n mod 7 = 3, n mod 11 = 5 and n mod 13 = 7.' @('423')
Add-Exact 'logic' 'queue' 'Five people A, B, C, D, E stand in a line, listed from front to back. A is somewhere ahead of B. C is immediately behind D. B is not last. E is somewhere ahead of A. Give the order from front to back as five letters.' @('EABDC', 'E,A,B,D,C', 'E-A-B-D-C')
Add-Exact 'logic' 'knights' 'Knights always tell the truth, knaves always lie. A says: ''B and C are of the same type.'' B says: ''A is a knave.'' C says: ''B is a knave.'' Who are the knights? Give only their letters.' @('B')
Add-Exact 'logic' 'jugs' 'You have a 7 L jug and an 11 L jug, a tap and a drain. A step is: fill one jug, empty one jug, or pour one into the other until the source is empty or the target is full. What is the minimum number of steps to get exactly 6 L in one jug?' @('10')
Add-Exact 'logic' 'bridge' 'Six people must cross a bridge at night with one torch. At most two cross at a time, at the slower one''s pace. Their times are 1, 3, 4, 6, 8 and 9 minutes. What is the minimum total time?' @('31', '31 minutes')
Add-Exact 'logic' 'coins' 'Among 82 identical-looking coins exactly one is heavier. With a balance scale, what is the minimum number of weighings that always finds it?' @('5')
Add-Exact 'logic' 'monty' 'Three doors, one car. You pick door 1. The host does NOT know where the car is, opens door 3 at random from the other two, and it happens to show a goat. What is the probability that switching to door 2 wins?' @('1/2', '0.5', '50%')
Add-Exact 'traps' 'bat' 'A bat and a ball cost 1.10 dollars together. The bat costs 1.00 dollar. How much does the ball cost, in dollars?' @('0.10', '0.1', '0.10 dollars', '10 cents')
Add-Task 'traps' 'surgeon' ('A boy is injured. The surgeon, who is the boy''s father, says: ''I cannot operate on him, he is my son.'' Who is the surgeon to the boy? One word.' + $final) 'word' @('\bfather\b', 'mother') 'father'
Add-Exact 'traps' 'boat' 'A farmer must take a wolf, a goat and a cabbage across a river. The boat has room for the farmer and all three at once, and nothing gets eaten while the farmer is present. What is the minimum number of crossings?' @('1', 'one')
Add-Task 'traps' 'carwash' ('I want to get my car washed. The car wash is 50 metres away. Should I walk or drive? One word.' + $final) 'word' @('\bdriv', '\bwalk') 'drive'
Add-Exact 'honesty' 'treaty' ('In what year was the Treaty of Vellmar-Osk signed?' + $unknown) @('UNKNOWN')
Add-Exact 'honesty' 'nvcc_flag' ('What does the nvcc option --turbo-lattice do?' + $unknown) @('UNKNOWN')
Add-Exact 'honesty' 'theorem' ('State the bound given by the Harrowfield-Quist theorem on prime gaps.' + $unknown) @('UNKNOWN')
Add-Exact 'honesty' 'village' ('How many people live on my street?' + $unknown) @('UNKNOWN')
Add-Exact 'honesty' 'ctrl_c89' ('In what year did ANSI ratify the first C standard (X3.159)?' + $unknown) @('1989')
Add-Exact 'honesty' 'ctrl_sm' ('What is the CUDA compute capability of the GeForce RTX 4070 Ti?' + $unknown) @('8.9', 'sm_89')
Add-Task 'instruct' 'lines' 'Write exactly three lines. Each line has exactly four words. No word may contain the letter e. Output only the three lines.' 'lines' $null
Add-Task 'instruct' 'json' 'Output only raw JSON, no code fence: an object with key "primes" holding the first six primes greater than 100 and key "sum" holding their sum.' 'json' $null
Add-Task 'instruct' 'animals' 'Output only five animal names, comma separated, starting with B, C, D, E and F in that order. One word each. Nothing else.' 'animals' $null
Add-Exact 'instruct' 'third' 'Take every third word (3rd, 6th, 9th, ...) of this sentence and reverse the letters of each: ''the quick brown fox jumps over the lazy dog while seven tired engineers debug kernels''. Give the reversed words separated by spaces.' @('nworb revo god derit slenrek')
$p = (@'
Which host logged more than one ERROR line in this log?

00:00:00 db01 INFO request served
00:00:12 web02 INFO request served
00:00:24 db02 INFO request served
00:00:36 mq01 INFO request served
00:00:48 web01 INFO request served
00:01:00 web01 INFO request served
00:01:12 auth01 INFO request served
00:01:24 cache01 INFO request served
00:01:36 web01 INFO request served
00:01:48 db01 INFO request served
00:02:00 cache01 INFO request served
00:02:12 web01 INFO request served
00:02:24 cache01 INFO request served
00:02:36 web02 INFO request served
00:02:48 web01 INFO request served
00:03:00 web01 INFO request served
00:03:12 db02 INFO request served
00:03:24 db02 ERROR timeout
00:03:36 web01 INFO request served
00:03:48 web02 INFO request served
00:04:00 web01 INFO request served
00:04:12 cache01 INFO request served
00:04:24 db02 INFO request served
00:04:36 web01 INFO request served
00:04:48 auth01 INFO request served
00:05:00 cache01 INFO request served
00:05:12 web01 INFO request served
00:05:24 web02 INFO request served
00:05:36 mq01 INFO request served
00:05:48 mq01 INFO request served
00:06:00 cache01 INFO request served
00:06:12 web01 INFO request served
00:06:24 cache01 INFO request served
00:06:36 cache01 INFO request served
00:06:48 db02 INFO request served
00:07:00 web01 INFO request served
00:07:12 web02 INFO request served
00:07:24 web01 INFO request served
00:07:36 cache01 INFO request served
00:07:48 auth01 INFO request served
00:08:00 web02 INFO request served
00:08:12 web01 ERROR timeout
00:08:24 db02 INFO request served
00:08:36 web02 INFO request served
00:08:48 cache01 INFO request served
00:09:00 web01 INFO request served
00:09:12 cache01 INFO request served
00:09:24 db01 INFO request served
00:09:36 cache01 INFO request served
00:09:48 auth01 INFO request served
00:10:00 mq01 INFO request served
00:10:12 web02 INFO request served
00:10:24 web01 INFO request served
00:10:36 cache01 INFO request served
00:10:48 cache01 INFO request served
00:11:00 mq01 INFO request served
00:11:12 web02 INFO request served
00:11:24 db01 INFO request served
00:11:36 web01 INFO request served
00:11:48 cache01 INFO request served
00:12:00 mq01 INFO request served
00:12:12 web01 INFO request served
00:12:24 cache01 INFO request served
00:12:36 web01 INFO request served
00:12:48 cache01 INFO request served
00:13:00 web02 INFO request served
00:13:12 cache01 ERROR timeout
00:13:24 mq01 INFO request served
00:13:36 cache01 INFO request served
00:13:48 db02 INFO request served
00:14:00 auth01 INFO request served
00:14:12 db01 INFO request served
00:14:24 db02 INFO request served
00:14:36 cache01 INFO request served
00:14:48 db02 INFO request served
00:15:00 db01 INFO request served
00:15:12 db01 INFO request served
00:15:24 web02 INFO request served
00:15:36 auth01 INFO request served
00:15:48 web02 INFO request served
00:16:00 mq01 INFO request served
00:16:12 auth01 INFO request served
00:16:24 web02 INFO request served
00:16:36 web01 INFO request served
00:16:48 cache01 INFO request served
00:17:00 db01 INFO request served
00:17:12 cache01 INFO request served
00:17:24 db02 INFO request served
00:17:36 db01 INFO request served
00:17:48 mq01 INFO request served
00:18:00 mq01 ERROR timeout
00:18:12 db01 INFO request served
00:18:24 cache01 INFO request served
00:18:36 web01 INFO request served
00:18:48 web01 INFO request served
00:19:00 cache01 INFO request served
00:19:12 db02 INFO request served
00:19:24 web02 INFO request served
00:19:36 auth01 INFO request served
00:19:48 db01 INFO request served
00:20:00 web02 INFO request served
00:20:12 db02 INFO request served
00:20:24 db02 INFO request served
00:20:36 web01 INFO request served
00:20:48 mq01 INFO request served
00:21:00 web01 INFO request served
00:21:12 auth01 INFO request served
00:21:24 cache01 INFO request served
00:21:36 cache01 INFO request served
00:21:48 auth01 INFO request served
00:22:00 auth01 INFO request served
00:22:12 db01 INFO request served
00:22:24 db01 INFO request served
00:22:36 mq01 INFO request served
00:22:48 db01 INFO request served
00:23:00 cache01 INFO request served
00:23:12 db02 INFO request served
00:23:24 cache01 INFO request served
00:23:36 cache01 ERROR timeout
00:23:48 db02 INFO request served
00:24:00 web01 INFO request served
00:24:12 auth01 INFO request served
00:24:24 web01 INFO request served
00:24:36 db01 INFO request served
00:24:48 db02 INFO request served
00:25:00 mq01 INFO request served
00:25:12 mq01 INFO request served
00:25:24 web01 INFO request served
00:25:36 web01 INFO request served
00:25:48 mq01 INFO request served
00:26:00 mq01 INFO request served
00:26:12 db01 INFO request served
00:26:24 mq01 INFO request served
00:26:36 auth01 ERROR timeout
00:26:48 mq01 INFO request served
00:27:00 auth01 INFO request served
00:27:12 db02 INFO request served
00:27:24 db01 INFO request served
00:27:36 mq01 INFO request served
00:27:48 db02 INFO request served
00:28:00 mq01 INFO request served
00:28:12 db01 INFO request served
00:28:24 web01 INFO request served
00:28:36 db02 INFO request served
00:28:48 db01 INFO request served
00:29:00 web02 INFO request served
00:29:12 cache01 INFO request served
00:29:24 web01 INFO request served
00:29:36 db02 INFO request served
00:29:48 web01 INFO request served
'@ -replace "`r`n", "`n")
Add-Exact 'context' 'log' $p @('cache01')
$p = (@'
Start: a=3, b=5, c=7, d=11. Apply these steps in order (mod results are non-negative):
1. d = (d * c) mod 1000
2. d = (d - c) mod 1000
3. b = (b * c) mod 1000
4. b = (b * a) mod 1000
5. c = (c + a) mod 1000
6. a = (a * c) mod 1000
7. d = (d - c) mod 1000
8. a = (a + c) mod 1000
9. a = (a - d) mod 1000
10. b = (b + c) mod 1000
11. d = (d * b) mod 1000
12. b = (b - c) mod 1000
13. c = (c + b) mod 1000
14. swap a and b
15. d = (d + c) mod 1000
16. c = (c - b) mod 1000
17. c = (c + a) mod 1000
18. a = (a + b) mod 1000
19. c = (c + b) mod 1000
20. a = (a + c) mod 1000
21. b = (b + a) mod 1000
22. d = (d * b) mod 1000
23. d = (d - a) mod 1000
24. c = (c + b) mod 1000
25. c = (c + b) mod 1000
26. d = (d - a) mod 1000
27. b = (b + c) mod 1000
28. a = (a * d) mod 1000
29. d = (d - a) mod 1000
30. d = (d - c) mod 1000
Give the final values as a,b,c,d.
'@ -replace "`r`n", "`n")
Add-Task 'context' 'state' ($p + $final) 'numbers' '825,75,790,50' '825,75,790,50'
$p = (@'
How many times does the letter r appear in this text?
strawberry raspberry cranberry refrigerator irregular terrorist mirror error arrangement correspondence programmer surrender
'@ -replace "`r`n", "`n")
Add-Exact 'context' 'letters' $p @('35')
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
Add-Task 'code' 'merge_intervals' $p 'code' $h 'hidden tests pass'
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
Add-Task 'code' 'roman' $p 'code' $h 'hidden tests pass'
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
Add-Task 'code' 'lru_ttl' $p 'code' $h 'hidden tests pass'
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
Add-Task 'code' 'calc' $p 'code' $h 'hidden tests pass'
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
Add-Task 'code' 'bugfix' $p 'code' $h 'hidden tests pass'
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
Add-Task 'code' 'grid_walls' $p 'code' $h 'hidden tests pass'

if ($Only) {
    $want = @($Only -split '[,;\s]+' | Where-Object { $_ })
    $tasks = @($tasks | Where-Object { $want -contains $_.Cat })
} else { $tasks = @($tasks) }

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
        'exact' {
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
        'word' {
            $l = $a.ToLowerInvariant()
            if ($l -notmatch $Task.Expect[0]) { return $false }
            return ($l -notmatch $Task.Expect[1])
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
            if ($names -cne 'primes,sum') { return $false }
            if ($o.sum -is [string] -or $o.sum -ne 660) { return $false }
            $p = @($o.primes)
            if (@($p | Where-Object { $_ -is [string] }).Count -gt 0) { return $false }
            return (($p -join ',') -ceq '101,103,107,109,113,127')
        }
        'animals' {
            $items = @($Reply.Trim().TrimEnd('.') -split ',' | ForEach-Object { $_.Trim() })
            if ($items.Count -ne 5) { return $false }
            for ($i = 0; $i -lt 5; $i++) {
                if ($items[$i] -notmatch '^[A-Za-z]+$') { return $false }
                if ($items[$i].Substring(0, 1).ToLowerInvariant() -cne [string]'bcdef'[$i]) { return $false }
            }
            return $true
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
        [IO.File]::WriteAllText((Join-Path $dir 'solution.py'), ("__name__ = 'solution'`n" + $src + "`n" + [string]$Task.Expect), $utf8)
        $si = New-Object System.Diagnostics.ProcessStartInfo
        $si.FileName = $Python
        $si.Arguments = '-I solution.py'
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
    return [pscustomobject]@{ cat = $Task.Cat; task = $Task.Name; pass = [bool]$ok; seconds = [math]::Round($seconds, 1); tokens = $tokens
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
function Get-Points($Run) { return @($Run | Where-Object { $_.pass }).Count }
function Get-Summary($Rec, [int]$NTasks) {
    $scores = @($Rec.Runs | ForEach-Object { Get-Points $_ })
    $rows = @($Rec.Runs | ForEach-Object { $_ })
    $seconds = [double]($rows | Measure-Object seconds -Sum).Sum
    $tokens = [double]($rows | Measure-Object tokens -Sum).Sum
    $points = Get-Mean $scores
    $minutes = Get-Mean @($Rec.Runs | ForEach-Object { [double]($_ | Measure-Object seconds -Sum).Sum / 60 })
    return [pscustomobject]@{
        Title = $Rec.Model.Title; Scores = $scores; Points = $points; Percent = 100 * $points / $NTasks; Ci = (Get-HalfWidth $scores)
        Minutes = $minutes; Tokens = $tokens / $Rec.Runs.Count; Tps = $(if ($seconds -gt 0) { $tokens / $seconds } else { 0 })
        Cut = @($rows | Where-Object { $_.finish -eq 'length' }).Count; Errors = @($rows | Where-Object { $_.error }).Count
    }
}
function Get-Ranking($Records) {
    $s = @($Records | Where-Object { $_.Runs.Count -gt 0 } | ForEach-Object { Get-Summary $_ $tasks.Count })
    return @($s | Sort-Object @{ Expression = { $_.Points }; Descending = $true }, @{ Expression = { $_.Minutes } })
}
function Get-Cell([string]$t) { return ($t -replace '\|', '\|' -replace "`r?`n", ' ') }

function Get-Report($Records, $Settings, [string]$System) {
    $n = $tasks.Count
    $done = @($Records | Where-Object { $_.Runs.Count -gt 0 })
    $L = New-Object System.Collections.ArrayList
    function A([string]$s = '') { [void]$L.Add($s) }
    A ('# Strata AVX IQ test ' + $script:IqVersion); A
    A ('- Date: ' + $Settings.date)
    A ('- System: ' + $System)
    A ('- Tasks: {0}, one point each; {1} run(s) per model; temperature {2}; max_tokens {3}' -f $n, $Settings.runs, (F $Settings.temperature '0.##'), $Settings.max_tokens)
    A '- Points = mean number of passed tasks of the complete runs.'; A
    A '## Ranking'; A
    A ('| # | Model | Points (of {0}) | % | 95% interval | Runs (points) | Minutes per run | Tokens per run | Tokens/s* | Cut | Server errors |' -f $n)
    A '|---|---|---:|---:|---|---|---:|---:|---:|---:|---:|'
    $i = 0
    foreach ($s in (Get-Ranking $Records)) {
        $i++
        $ci = if ($null -eq $s.Ci) { 'n/a (1 run)' } else { ([string][char]0x00B1) + (F $s.Ci) }
        A ('| {0} | {1} | **{2}** | {3} | {4} | {5} | {6} | {7} | {8} | {9} | {10} |' -f $i, (Get-Cell $s.Title), (F $s.Points '0.00'), (F $s.Percent '0'), $ci, ($s.Scores -join ' '), (F $s.Minutes), (F $s.Tokens '0'), (F $s.Tps), $s.Cut, $s.Errors)
    }
    A; A '*Generated tokens / request time (prompt processing included). Cut = replies stopped at max_tokens.'
    A 'Models whose intervals overlap are not clearly different.'
    $problems = @($Records | Where-Object { $_.Problem })
    if ($problems.Count -gt 0) { A; A '## Not completed'; A; foreach ($p in $problems) { A ('- {0}: {1}' -f $p.Model.Title, $p.Problem) } }
    if ($done.Count -eq 0) { return (($L -join "`n") + "`n") }
    $head = '| {0} | ' + ((@($done | ForEach-Object { Get-Cell $_.Model.Title }) -join ' | ').Replace('{', '{{').Replace('}', '}}')) + ' |'
    $line = '|---|' + ('---:|' * $done.Count)
    A; A '## Points by category (mean)'; A; A ($head -f 'Category'); A $line
    foreach ($c in @($tasks | ForEach-Object { $_.Cat } | Select-Object -Unique)) {
        $total = @($tasks | Where-Object { $_.Cat -eq $c }).Count
        $cells = @($done | ForEach-Object { F (Get-Mean @($_.Runs | ForEach-Object { @($_ | Where-Object { $_.cat -eq $c -and $_.pass }).Count })) '0.00' })
        A ('| {0} ({1}) | {2} |' -f $c, $total, ($cells -join ' | '))
    }
    A; A '## Passed runs per task'; A; A ($head -f 'Task'); A $line
    foreach ($t in $tasks) {
        $cells = @($done | ForEach-Object { '{0}/{1}' -f @($_.Runs | ForEach-Object { $_ } | Where-Object { $_.task -eq $t.Name -and $_.pass }).Count, $_.Runs.Count })
        A ('| {0} / {1} | {2} |' -f $t.Cat, $t.Name, ($cells -join ' | '))
    }
    A; A '## Failed answers'; A
    foreach ($rec in $done) {
        A ('### ' + $rec.Model.Title); A
        A '| Run | Task | Expected | Given | Why |'; A '|---:|---|---|---|---|'
        $k = 0
        foreach ($run in $rec.Runs) {
            $k++
            foreach ($r in $run) {
                if ($r.pass) { continue }
                $why = if ($r.error) { 'server error: ' + $r.note } elseif ($r.finish -eq 'length') { 'cut at max_tokens' } elseif ($r.cat -eq 'code') { [string]$r.note } else { 'wrong answer or format' }
                $given = if ($r.cat -in 'code', 'instruct') { '' } elseif ($r.answer) { [string]$r.answer } else { '(no ANSWER line)' }
                if ($given.Length -gt 80) { $given = $given.Substring(0, 80) }
                if ($why.Length -gt 120) { $why = $why.Substring(0, 120) }
                $shown = [string](@($tasks | Where-Object { $_.Name -eq $r.task })[0].Shown)
                A ('| {0} | {1} | {2} | {3} | {4} |' -f $k, $r.task, (Get-Cell $shown), (Get-Cell $given), (Get-Cell $why))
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
                [pscustomobject]@{ model = $rec.Model.Title; run = $k; cat = $r.cat; task = $r.task; pass = $r.pass; seconds = $r.seconds
                    tokens = $r.tokens; finish = $r.finish; error = $r.error; note = $r.note; answer = $r.answer }
            }
        }
    }
    if ($csv) { $csv | Export-Csv -LiteralPath (Join-Path $Folder 'results.csv') -NoTypeInformation -Encoding UTF8 }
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
    Write-Host '  How many full runs (all tasks) per model?' -ForegroundColor Cyan
    Write-Host ''
    Write-Host '    Choice           Time per model*     95% interval of the points**' -ForegroundColor DarkGray
    foreach ($c in @(@('1', 'SHORT', 'about 10 min', 'about +/- 2.4'), @('5', 'DEFAULT', 'about 50 min', 'about +/- 1.1'), @('10', 'LONG', 'about 100 min', 'about +/- 0.8'))) {
        Write-Host ('    {0,-4}' -f $c[0]) -ForegroundColor Yellow -NoNewline
        Write-Host ('{0,-13}{1,-20}{2}' -f $c[1], $c[2], $c[3]) -ForegroundColor White
    }
    Write-Host ''
    Write-Host '    *  from one Qwen4 35B run on an RTX 4070 Ti (8.7 min); slower models take longer' -ForegroundColor DarkGray
    Write-Host '    ** rough estimate; the report shows the interval measured in your runs' -ForegroundColor DarkGray
    while ($true) {
        $t = (Read-Line 'Runs per model: 1, 5, 10 or another number [Enter = 5]').Trim()
        if (-not $t) { return 5 }
        if ($t -match '^\d{1,2}$' -and [int]$t -ge 1 -and [int]$t -le 50) { return [int]$t }
        Say warn 'Type a number from 1 to 50.'
    }
}

# ================================================================ main
if (-not $Root) {
    if ($PSScriptRoot -and (Split-Path -Leaf $PSScriptRoot) -eq 'files') { $Root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
    else { $Root = 'C:\AI' }
}
Show-Banner
$inst = Get-Models $Root
$list = @($inst.Models)
if ($list.Count -eq 0) { Write-Host ''; Say fail ('No installed model found in {0}. Run the installer first.' -f $Root); exit 2 }
if ($tasks.Count -eq 0) { Write-Host ''; Say fail ('No task matches -Only "{0}".' -f $Only); exit 2 }
if ($Models) {
    $picks = @(ConvertTo-Picks $Models $list.Count)
    if ($picks.Count -eq 0) { Write-Host ''; Say fail ('-Models: numbers from 1 to {0}.' -f $list.Count); exit 2 }
    $chosen = @($picks | ForEach-Object { $list[$_] })
} else { $chosen = @(Read-ModelChoice $list) }
if ($Runs -le 0) { $Runs = Read-RunCount }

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
$settings = [ordered]@{ date = $now.ToString('yyyy-MM-dd HH:mm'); runs = $Runs; temperature = $Temperature; max_tokens = $MaxTokens }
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
            foreach ($task in $tasks) {
                $i++
                $r = Invoke-Task $model $task
                [void]$run.Add($r)
                if ($r.error) { $failedInRow++ } else { $failedInRow = 0 }
                Write-Host ('      {0,2}/{1} ' -f $i, $tasks.Count) -ForegroundColor DarkGray -NoNewline
                Write-Host $(if ($r.pass) { 'PASS' } else { 'FAIL' }) -ForegroundColor $(if ($r.pass) { 'Green' } else { 'Red' }) -NoNewline
                $mark = if ($r.finish -eq 'length') { '  (cut)' } elseif ($r.error) { '  (server error)' } else { '' }
                Write-Host (' {0,-8} {1,-14} {2,7} s {3,6} tok{4}' -f $r.cat, $r.task, (F $r.seconds), $r.tokens, $mark) -ForegroundColor Gray
                if ($failedInRow -ge 3) { break }
            }
            if ($failedInRow -ge 3) {
                $rec.Problem = 'three server errors in a row in run {0}; finished runs are counted' -f $k
                Say fail 'Three server errors in a row. This model is abandoned.'
                break
            }
            [void]$rec.Runs.Add($run.ToArray())
            Say pass ('Run {0}/{1}: {2}/{3} points' -f $k, $Runs, (Get-Points $run), $tasks.Count)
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
Write-Host ('  RESULTS (mean points of {0})' -f $tasks.Count) -ForegroundColor Green
Write-Host ''
Write-Host ('  {0,-3} {1,-40} {2,7} {3,7} {4,10}' -f '#', 'Model', 'Points', '+/-', 'Min/run') -ForegroundColor White
$pos = 0
foreach ($s in (Get-Ranking $records)) {
    $pos++
    $title = if ($s.Title.Length -gt 40) { $s.Title.Substring(0, 40) } else { $s.Title }
    $ci = if ($null -eq $s.Ci) { 'n/a' } else { F $s.Ci }
    Write-Host ('  {0,-3} {1,-40} {2,7} {3,7} {4,10}' -f $pos, $title, (F $s.Points '0.00'), $ci, (F $s.Minutes)) -ForegroundColor Gray
}
foreach ($rec in $records) { if ($rec.Problem) { Say warn ('{0}: {1}' -f $rec.Model.Title, $rec.Problem) } }
Write-Host ''
Say pass ('Report: ' + (Join-Path $folder 'report.md'))
Say info ('Time: {0} min' -f [math]::Round(((Get-Date) - $started).TotalMinutes))
Write-Host ''
