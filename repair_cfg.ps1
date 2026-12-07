# 修复被写坏的配置：账号、密码、网址、盘口筛选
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

# 用字符码拼关键字，避免中文编码问题
$kUser = "AUser"
$kPass = "APass"
$kHost = "Host"
$kFilter = [string][char]0x76D8 + [char]0x53E3 + [char]0x7B5B + [char]0x9009 + [char]0x503C
$c = [char]0x2C

Write-Host "=== BEFORE ==="
foreach ($ln in $lines) {
    if ($ln.StartsWith($kUser) -or $ln.StartsWith($kPass) -or $ln.StartsWith($kHost) -or $ln.StartsWith($kFilter)) {
        Write-Host ("  " + $ln)
    }
}

for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i].StartsWith($kUser + "=")) { $lines[$i] = "AUser=xiao9877" }
    elseif ($lines[$i].StartsWith($kPass + "=")) { $lines[$i] = "APass=Qq1122334455@" }
    elseif ($lines[$i].StartsWith($kHost + "=")) { $lines[$i] = "Host=https://hga050.com" }
    elseif ($lines[$i].StartsWith($kFilter + "=")) { $lines[$i] = $kFilter + "=2" + $c + "1.5" + $c + "1.5/2" + $c + "4.5" + $c + "4.5/5" }
}

$newText = $lines -join "`r`n"
[System.IO.File]::WriteAllText($target.FullName, $newText, $enc)

$verify = [System.IO.File]::ReadAllText($target.FullName, $enc)
Write-Host "=== AFTER ==="
foreach ($ln in ($verify -split "`r`n")) {
    if ($ln.StartsWith($kUser) -or $ln.StartsWith($kPass) -or $ln.StartsWith($kHost) -or $ln.StartsWith($kFilter)) {
        Write-Host ("  " + $ln)
    }
}
Write-Host "DONE"
