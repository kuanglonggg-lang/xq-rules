# 修复盘口筛选值
# 用 Unicode 转义避免编码问题

$p = Join-Path $env:LOCALAPPDATA 'XiaoQiu\配置.ini'

if (-not (Test-Path $p)) {
    Write-Host "NOT FOUND: $p"
    exit 1
}

# 读取（GBK）
$bytes = [System.IO.File]::ReadAllBytes($p)
$enc = [System.Text.Encoding]::GetEncoding(936)
$text = $enc.GetString($bytes)

# 目标值：用 char 拼接避免任何编码转换
$comma = [char]0x2C          # ,
$value = "2${comma}1.5${comma}1.5/2${comma}4.5${comma}4.5/5"

# 关键字用 char 拼接：盘口筛选值
$key = [char]0x76D8 + [char]0x53E3 + [char]0x7B5B + [char]0x9009 + [char]0x503C
# 实际是「盘口筛选值」= 盘口(76D8 53E3) 筛选(7B5B 9009) 值(503C)

$lines = $text -split "`r`n"
$found = $false
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -like "$key=*") {
        $lines[$i] = "$key=$value"
        $found = $true
        Write-Host "LINE $($i+1) -> $($lines[$i])"
    }
}

if (-not $found) {
    Write-Host "KEY NOT FOUND, appending"
    $lines += "$key=$value"
}

$newText = $lines -join "`r`n"
$newBytes = $enc.GetBytes($newText)
[System.IO.File]::WriteAllBytes($p, $newBytes)

Write-Host "WRITTEN"
Write-Host ("VERIFY: " + $value)
