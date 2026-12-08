@echo off
chcp 936 >nul
title Install SSH Server

echo ============================================
echo   Install OpenSSH Server
echo ============================================
echo.

net session >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Please run as Administrator
    echo Right-click this file and choose "Run as administrator"
    pause
    exit /b 1
)

echo [1/4] Installing OpenSSH Server...
powershell -NoP -Command "Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0" 2>&1
echo.

echo [2/4] Starting sshd service...
powershell -NoP -Command "Start-Service sshd -ErrorAction SilentlyContinue; Set-Service -Name sshd -StartupType Automatic" 2>&1
echo.

echo [3/4] Opening firewall port 22...
powershell -NoP -Command "New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 -ErrorAction SilentlyContinue" 2>&1
echo.

echo [4/4] Checking status...
powershell -NoP -Command "Get-Service sshd | Select-Object Name,Status,StartType | Format-List" 2>&1
echo.

echo ============================================
echo   Done. Result saved to C:\ssh_setup.txt
echo ============================================
powershell -NoP -Command "Get-Service sshd | Out-File C:\ssh_setup.txt; netstat -ano | findstr :22 | Out-File C:\ssh_setup.txt -Append" 2>&1

pause
