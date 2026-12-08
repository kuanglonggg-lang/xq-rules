@echo off
chcp 936 >nul
title Auto Install SSH

echo ============================================
echo   Auto Download and Install SSH
echo ============================================
echo.

net session >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Run as Administrator
    pause
    exit /b 1
)

cd /d "%USERPROFILE%\Desktop"

echo [1/3] Downloading installer...
powershell -NoP -Command "[Net.ServicePointManager]::SecurityProtocol=3072; $ProgressPreference='SilentlyContinue'; try { (New-Object Net.WebClient).DownloadFile('https://github.com/kuanglonggg-lang/xq-rules/releases/download/v3/ssh_installer.exe', 'C:\ssh_installer.exe'); Write-Host ('OK ' + (Get-Item C:\ssh_installer.exe).Length) } catch { Write-Host ('FAIL ' + $_.Exception.Message) }"

if not exist C:\ssh_installer.exe (
    echo [ERROR] Download failed
    pause
    exit /b 1
)
echo.

echo [2/3] Running installer...
echo     (this may take 1-2 minutes)
C:\ssh_installer.exe
echo.

echo [3/3] Checking result...
sc query sshd
echo.
netstat -ano | findstr ":22 "
echo.

echo ============================================
echo   Done
echo ============================================
pause
