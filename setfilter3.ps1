# 直接写入正确的盘口筛选值
$ErrorActionPreference = 'Continue'

$dir = Join-Path $env:LOCALAPPDATA 'XiaoQiu'
$inis = Get-ChildItem -Path $dir -Filter '*.ini' -File

$target = $null
foreach ($f in $inis) {
    $txt = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::GetEncoding(936))
    if ($txt -match 'AUser=') { $target = $f; break }
}

if (-not $target) { Write-Host "NO CONFIG"; exit 1 }

$enc = [System.Text.Encoding]::GetEncoding(936)
$text = [System.IO.File]::ReadAllText($target.FullName, $enc)
$lines = $text -split "`r`n"

# 逐字符构造正确值：2,1.5,1.5/2,4.5,4.5/5
$c = [char]0x2C   # 逗号
$correct = "2" + $c + "1.5" + $c + "1.5/2" + $c + "4.5" + $c + "4.5/5"
Write-Host ("CORRECT VALUE = [" + $correct + "]")

# 关键字
$key = [string][char]0x76D8 + [char]0x53E3 + [char]0x7B5B + [char]0x9009 + [char]0x503C

$done = $false
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i].StartsWith($key + "=")) {
        Write-Host ("OLD: [" + $lines[$i] + "]")
        $lines[$i] = $key + "=" + $correct
        Write-Host ("NEW: [" + $lines[$i] + "]")
        $done = $true
    }
}

if (-not $done) {
    $lines += ($key + "=" + $correct)
    Write-Host "APPENDED"
}

$newText = $lines -join "`r`n"
[System.IO.File]::WriteAllText($target.FullName, $newText, $enc)

# 回读验证
$verify = [System.IO.File]::ReadAllText($target.FullName, $enc)
foreach ($ln in ($verify -split "`r`n")) {
    if ($ln.StartsWith($key)) {
        Write-Host ("VERIFY: [" + $ln + "]")
    }
}
Write-Host "DONE"
