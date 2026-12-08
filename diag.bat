@echo off
cd /d "%~dp0"
echo ============================================
echo   Diagnostic
echo ============================================
echo.

echo [1] Proxy port
netstat -ano | findstr ":18888"
echo.

echo [2] Proxy processes
tasklist /fi "imagename eq f4.exe" 2>nul | findstr /i "f4"
echo.

echo [3] App config proxy
findstr /i "proxyaddress" "%LOCALAPPDATA%\XiaoQiu\Ð¡ÇòºËÐÄ.exe.config"
echo.

echo [4] Proxy log (last 30 lines)
if exist proxy.log (
    powershell -NoP -Command "Get-Content proxy.log -Tail 30 -Encoding UTF8"
) else (
    echo   proxy.log NOT FOUND
)
echo.

echo [5] Rules file
if exist rules.json (
    echo   exists
    findstr /i "_version" rules.json
) else (
    echo   rules.json NOT FOUND
)
echo.

echo ============================================
echo   Done - press any key
echo ============================================
pause >nul
