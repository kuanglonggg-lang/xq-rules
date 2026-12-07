$p = Join-Path $env:LOCALAPPDATA 'XiaoQiu\配置.ini'
$c = Get-Content $p -Encoding Default
$c = $c -replace '^盘口筛选值=.*$', '盘口筛选值=2,1.5,1.5/2,4.5,4.5/5'
$c | Set-Content $p -Encoding Default
Get-Content $p -Encoding Default | Select-String '盘口'
