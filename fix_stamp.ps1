# 写入正确的 license.stamp 和 .ready
$ErrorActionPreference = 'Continue'

$dir = Join-Path $env:LOCALAPPDATA 'XiaoQiu'

# license.stamp
$stamp = Join-Path $dir 'license.stamp'
[System.IO.File]::WriteAllText($stamp, "2026-12-07", [System.Text.Encoding]::ASCII)
Write-Host ("stamp = " + [System.IO.File]::ReadAllText($stamp))

# .ready (带 BOM)
$ready = Join-Path $dir '.ready'
[System.IO.File]::WriteAllText($ready, "2026-11-13T17:03:00", (New-Object System.Text.UTF8Encoding($true)))
Write-Host ("ready = " + [System.IO.File]::ReadAllText($ready))

Write-Host "DONE"
