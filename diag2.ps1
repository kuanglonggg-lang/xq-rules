$ErrorActionPreference = 'Continue'
$out = @()

$out += "=== 1. TIME ==="
$out += (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
$out += ""

$out += "=== 2. PROXY PORT 18888/28888 ==="
$net = netstat -ano | Select-String ':18888|:28888'
if ($net) { $out += ($net | ForEach-Object { $_.ToString().Trim() }) } else { $out += "NO LISTENING" }
$out += ""

$out += "=== 3. PROXY PROCESSES ==="
$procs = Get-Process f4,fix,fix2 -ErrorAction SilentlyContinue
if ($procs) {
    foreach ($p in $procs) {
        $out += ("  {0} PID={1} MEM={2}K" -f $p.Name, $p.Id, [int]($p.WorkingSet64/1KB))
    }
} else { $out += "  NONE" }
$out += ""

$out += "=== 4. APP PROCESS ==="
$app = Get-Process -Name '小球核心' -ErrorAction SilentlyContinue
if ($app) {
    foreach ($p in $app) { $out += ("  PID={0} MEM={1}K TITLE={2}" -f $p.Id, [int]($p.WorkingSet64/1KB), $p.MainWindowTitle) }
} else { $out += "  NOT RUNNING" }
$out += ""

$out += "=== 5. APP CONFIG PROXY ==="
$cfg = Join-Path $env:LOCALAPPDATA 'XiaoQiu\小球核心.exe.config'
if (Test-Path $cfg) {
    $m = Select-String -Path $cfg -Pattern 'proxyaddress' -ErrorAction SilentlyContinue
    if ($m) { $out += ("  " + $m.Line.Trim()) } else { $out += "  NO PROXY SETTING" }
} else { $out += "  CONFIG NOT FOUND" }
$out += ""

$out += "=== 6. PROXY LOG (last 40) ==="
$logPaths = @(
    'C:\Users\Administrator\Desktop\proxy.log',
    'C:\rdpwork\proxy.log'
)
$found = $false
foreach ($lp in $logPaths) {
    if (Test-Path $lp) {
        $out += ("  FILE: " + $lp)
        $lines = Get-Content $lp -Tail 40 -Encoding UTF8 -ErrorAction SilentlyContinue
        if ($lines) { $out += $lines } else { $out += "  (empty)" }
        $found = $true
        break
    }
}
if (-not $found) { $out += "  proxy.log NOT FOUND" }
$out += ""

$out += "=== 7. RULES ==="
$rp = 'C:\Users\Administrator\Desktop\rules.json'
if (Test-Path $rp) {
    $rj = Get-Content $rp -Raw -Encoding UTF8 | ConvertFrom-Json
    $out += ("  version=" + $rj._version + " promote=" + $rj.promote.Count)
} else { $out += "  rules.json NOT FOUND" }
$out += ""

$out += "=== 8. APP CONFIG INI KEY ==="
$ini = Join-Path $env:LOCALAPPDATA 'XiaoQiu\配置.ini'
if (Test-Path $ini) {
    $enc = [System.Text.Encoding]::GetEncoding(936)
    $txt = [System.IO.File]::ReadAllText($ini, $enc)
    foreach ($ln in ($txt -split "`r`n")) {
        if ($ln -match '^(AUser|APass|Host|qcMin|qcMax|qcBegin|qcEnd|xq|投注金额)' -or $ln -match '盘口|比分总和') {
            $out += ("  " + $ln)
        }
    }
} else { $out += "  配置.ini NOT FOUND" }
$out += ""

$out += "=== END ==="

$text = $out -join "`r`n"
$dest = 'C:\diag_result.txt'
[System.IO.File]::WriteAllText($dest, $text, [System.Text.Encoding]::UTF8)
Write-Host "WROTE $dest ($($text.Length) chars)"
Write-Host ""
Write-Host $text
