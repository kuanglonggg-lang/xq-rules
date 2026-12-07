# 修复 vconfig.ini 的 Regcode
$ErrorActionPreference = 'Continue'

$dir = Join-Path $env:LOCALAPPDATA 'XiaoQiu'
$vf = Join-Path $dir 'vconfig.ini'

$content = "[config]`r`nRegcode=8888-8888-8888-8888"
[System.IO.File]::WriteAllText($vf, $content, [System.Text.Encoding]::GetEncoding(936))

Write-Host "=== vconfig.ini written ==="
$verify = [System.IO.File]::ReadAllText($vf, [System.Text.Encoding]::GetEncoding(936))
Write-Host $verify
Write-Host "=== DONE ==="
