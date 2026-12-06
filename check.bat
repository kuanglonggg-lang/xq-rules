@echo off
if not "%~1"=="quiet" (
  "%~f0" quiet > "%~dp0check.txt" 2>&1
  type "%~dp0check.txt"
  pause
  exit /b
)
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ============================================
echo  小球修复 - 环境自检
echo ============================================
echo.

echo [1] 系统信息
ver
echo.

echo [2] 代理进程
tasklist /fi "imagename eq fix.exe" 2>nul | findstr /i "fix.exe"
if errorlevel 1 echo   未运行
echo.

echo [3] 端口监听
netstat -ano | findstr ":18888"
echo.

echo [4] CA 证书（当前用户受信任根）
powershell -NoP -Command "$c=Get-ChildItem Cert:\CurrentUser\Root | Where-Object {$_.Subject -match 'QT MITM|XQ Fix'}; if($c){$c | ForEach-Object {'  已装: '+$_.Subject}}else{'  未装'}"
echo.

echo [5] 小球配置文件
for %%f in ("%LOCALAPPDATA%\XiaoQiu\*.exe.config") do (
    echo   文件: %%~nxf
    findstr /i "18888" "%%f" 2>nul
)
echo.

echo [6] 代理日志（最后 25 行）
if exist "%USERPROFILE%\Desktop\proxy.log" (
    type "%USERPROFILE%\Desktop\proxy.log"
) else (
    echo   日志不存在
)
echo.

echo [7] 规则文件
if exist "%USERPROFILE%\Desktop\rules.json" (
    echo   存在
    findstr /i "_version" "%USERPROFILE%\Desktop\rules.json"
) else (
    echo   不存在
)
echo.

echo ============================================
echo  自检结束
echo ============================================
