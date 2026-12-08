@echo off
chcp 936 >nul
title Install SSH Server (Server 2012 R2)

echo ============================================
echo   Install OpenSSH Server
echo   For Windows Server 2012 R2
echo ============================================
echo.

net session >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Run as Administrator
    pause
    exit /b 1
)

echo [1/5] Checking OS version...
ver
powershell -NoP -Command "(Get-WmiObject Win32_OperatingSystem).Caption" 2>&1
echo.

echo [2/5] Downloading OpenSSH (Win32-OpenSSH)...
powershell -NoP -Command "[Net.ServicePointManager]::SecurityProtocol=3072; $u='https://github.com/PowerShell/Win32-OpenSSH/releases/download/v8.9.1.0p1B/OpenSSH-Win64.zip'; $o='C:\OpenSSH-Win64.zip'; (New-Object Net.WebClient).DownloadFile($u,$o); (Get-Item $o).Length" 2>&1
echo.

echo [3/5] Extracting...
powershell -NoP -Command "if (Test-Path C:\OpenSSH-Win64) { Remove-Item C:\OpenSSH-Win64 -Recurse -Force }; Expand-Archive -Path C:\OpenSSH-Win64.zip -DestinationPath C:\ -Force; Get-ChildItem C:\OpenSSH-Win64 | Select-Object -First 5 Name" 2>&1
echo.

echo [4/5] Installing sshd...
powershell -NoP -Command "cd C:\OpenSSH-Win64; powershell -ExecutionPolicy Bypass -File install-sshd.ps1" 2>&1
echo.

echo [5/5] Starting and configuring...
powershell -NoP -Command "Set-Service sshd -StartupType Automatic; Start-Service sshd; New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH SSH Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 -ErrorAction SilentlyContinue" 2>&1
echo.

echo ============================================
echo   Status:
echo ============================================
powershell -NoP -Command "Get-Service sshd,ssh-agent -ErrorAction SilentlyContinue | Format-List Name,Status,StartType" 2>&1
echo.

echo ============================================
echo   Port 22:
echo ============================================
netstat -ano | findstr ":22 "
echo.

powershell -NoP -Command "Get-Service sshd -ErrorAction SilentlyContinue | Out-File C:\ssh_setup.txt; netstat -ano | findstr ':22 ' | Out-File C:\ssh_setup.txt -Append; 'DONE' | Out-File C:\ssh_setup.txt -Append" 2>&1

echo ============================================
echo   Done. Check C:\ssh_setup.txt
echo ============================================
pause
