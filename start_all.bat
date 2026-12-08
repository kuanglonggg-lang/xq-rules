@echo off
chcp 936 >nul
echo ============================================
echo   Clean and Start
echo ============================================
echo.

echo [1/3] Killing old processes...
taskkill /f /im f4.exe 2>nul
taskkill /f /im Ð¡ÇòºËÐÄ.exe 2>nul
taskkill /f /im AuthOffline.exe 2>nul
timeout /t 3 /nobreak >nul
echo       done

echo [2/3] Starting proxy...
cd /d "%~dp0"
start "XQFix" "f4.exe"
echo       waiting 12s...
timeout /t 12 /nobreak >nul

echo [3/3] Starting app...
start "" "xq.exe"
echo       done

echo.
echo ============================================
echo   Ready. Click HG-Login in the app.
echo ============================================
timeout /t 5 /nobreak >nul
exit /b 0