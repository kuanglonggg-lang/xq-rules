@echo off
chcp 936 >nul
title XiaoQiu Diagnostic

set OUT=C:\diag.txt
if exist %OUT% del %OUT%

echo ============================================>> %OUT%
echo   XiaoQiu Diagnostic Report>> %OUT%
echo ============================================>> %OUT%
echo.>> %OUT%

echo [TIME]>> %OUT%
echo %date% %time%>> %OUT%
echo.>> %OUT%

echo [1] PROXY PORT>> %OUT%
netstat -ano | findstr ":18888">> %OUT%
netstat -ano | findstr ":28888">> %OUT%
echo --->> %OUT%
echo.>> %OUT%

echo [2] PROXY PROCESS>> %OUT%
tasklist /fi "imagename eq f4.exe" /fo table 2>nul | findstr /i "f4">> %OUT%
tasklist /fi "imagename eq fix.exe" /fo table 2>nul | findstr /i "fix">> %OUT%
tasklist /fi "imagename eq fix2.exe" /fo table 2>nul | findstr /i "fix2">> %OUT%
echo --->> %OUT%
echo.>> %OUT%

echo [3] APP PROCESS>> %OUT%
tasklist /fi "imagename eq 小球核心.exe" /fo table 2>nul | findstr /i "小球">> %OUT%
tasklist /fi "imagename eq AuthOffline.exe" /fo table 2>nul | findstr /i "Auth">> %OUT%
echo --->> %OUT%
echo.>> %OUT%

echo [4] APP CONFIG PROXY>> %OUT%
findstr /i "proxyaddress" "%LOCALAPPDATA%\XiaoQiu\小球核心.exe.config">> %OUT% 2>&1
echo --->> %OUT%
echo.>> %OUT%

echo [5] APP CONFIG INI>> %OUT%
findstr /i "AUser Host qcMin qcMax qcBegin qcEnd xq" "%LOCALAPPDATA%\XiaoQiu\配置.ini">> %OUT% 2>&1
echo --->> %OUT%
echo.>> %OUT%

echo [6] VCONFIG>> %OUT%
type "%LOCALAPPDATA%\XiaoQiu\vconfig.ini">> %OUT% 2>&1
echo --->> %OUT%
echo.>> %OUT%

echo [7] PROXY LOG LAST 30>> %OUT%
if exist "C:\Users\Administrator\Desktop\proxy.log" (
    powershell -NoP -Command "Get-Content 'C:\Users\Administrator\Desktop\proxy.log' -Tail 30 -Encoding UTF8" >> %OUT% 2>&1
) else (
    echo proxy.log NOT FOUND>> %OUT%
)
echo --->> %OUT%
echo.>> %OUT%

echo [8] RULES>> %OUT%
if exist "C:\Users\Administrator\Desktop\rules.json" (
    findstr /i "_version promote" "C:\Users\Administrator\Desktop\rules.json">> %OUT% 2>&1
) else (
    echo rules.json NOT FOUND>> %OUT%
)
echo --->> %OUT%
echo.>> %OUT%

echo [9] CA CERT>> %OUT%
certutil -store -user Root 2>nul | findstr /i "MITM XQ">> %OUT%
echo --->> %OUT%
echo.>> %OUT%

echo ============================================>> %OUT%
echo   END - File: %OUT%>> %OUT%
echo ============================================>> %OUT%

type %OUT%
echo.
echo ============================================
echo   Saved to %OUT%
echo ============================================
echo.
echo Copy the text above and send it back.
echo.
pause
