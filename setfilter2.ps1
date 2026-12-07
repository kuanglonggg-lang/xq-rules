# 修复盘口筛选值 —— 不硬编码中文文件名
$ErrorActionPreference = 'Continue'

$dir = Join-Path $env:LOCALAPPDATA 'XiaoQiu'
if (-not (Test-Path $dir)) {
    Write-Host "DIR NOT FOUND: $dir"
    exit 1
}

# 找所有 .ini 文件
$inis = Get-ChildItem -Path $dir -Filter '*.ini' -File
Write-Host ("FOUND " + $inis.Count + " ini files")
foreach ($f in $inis) {
    Write-Host ("  " + $f.Name + "  " + $f.Length + "B")
}

# 找含 AUser 的那个（就是配置.ini）
$target = $null
foreach ($f in $inis) {
    $txt = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::GetEncoding(936))
    if ($txt -match 'AUser=') {
        $target = $f
        break
    }
}

if (-not $target) {
    Write-Host "NO CONFIG FILE FOUND"
    exit 1
}

Write-Host ("TARGET: " + $target.FullName)

$enc = [System.Text.Encoding]::GetEncoding(936)
$text = [System.IO.File]::ReadAllText($target.FullName, $enc)

# 按行处理
$lines = $text -split "`r`n"
$comma = [char]0x2C
$value = "2${comma}1.5${comma}1.5/2${comma}4.5${comma}4.5/5"

# 关键字用字符码拼：盘口筛选值
$key = [string][char]0x76D8 + [char]0x53E3 + [char]0x7B5B + [char]0x9009 + [char]0x503C

$found = $false
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i].StartsWith($key)) {
        Write-Host ("OLD: " + $lines[$i])
        $lines[$i] = "$key=$value"
        Write-Host ("NEW: " + $lines[$i])
        $found = $true
    }
}

if (-not $found) {
    Write-Host "KEY NOT FOUND - appending"
    $lines += "$key=$value"
}

$newText = $lines -join "`r`n"
[System.IO.File]::WriteAllText($target.FullName, $newText, $enc)

Write-Host "DONE"
