@echo off
chcp 936 >nul
title Install SSH Server for Server 2012 R2

set LOG=C:\ssh_install_log.txt
if exist %LOG% del %LOG%

echo ============================================>> %LOG%
echo   OpenSSH Install Log>> %LOG%
echo ============================================>> %LOG%
date /t >> %LOG%
time /t >> %LOG%
echo.>> %LOG%

net session >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Please run as Administrator
    pause
    exit /b 1
)

echo ============================================
echo   Install OpenSSH Server
echo ============================================
echo.

echo [1/6] System info
ver
powershell -NoP -Command "(Get-WmiObject Win32_OperatingSystem).Caption" 2>&1
echo.

echo [2/6] Downloading OpenSSH v9.5...
echo [2/6] Downloading...>> %LOG%
powershell -NoP -Command "[Net.ServicePointManager]::SecurityProtocol=3072; $ProgressPreference='SilentlyContinue'; $u='https://github.com/PowerShell/Win32-OpenSSH/releases/download/v9.5.0.0p1-Beta/OpenSSH-Win64.zip'; $o='C:\OpenSSH-Win64.zip'; try { (New-Object Net.WebClient).DownloadFile($u,$o); Write-Host ('OK size=' + (Get-Item $o).Length) } catch { Write-Host ('FAIL: ' + $_.Exception.Message) }" 2>&1
echo.

if not exist C:\OpenSSH-Win64.zip (
    echo [ERROR] Download failed
    echo [ERROR] Download failed>> %LOG%
    pause
    exit /b 1
)

echo [3/6] Extracting...
echo [3/6] Extracting...>> %LOG%
powershell -NoP -Command "$ProgressPreference='SilentlyContinue'; if (Test-Path C:\OpenSSH-Win64) { Remove-Item C:\OpenSSH-Win64 -Recurse -Force }; Add-Type -AssemblyName System.IO.Compression.FileSystem; [System.IO.Compression.ZipFile]::ExtractToDirectory('C:\OpenSSH-Win64.zip','C:\'); if (Test-Path C:\OpenSSH-Win64\sshd.exe) { Write-Host 'OK sshd.exe found' } else { Write-Host 'FAIL no sshd.exe' }" 2>&1
echo.

if not exist C:\OpenSSH-Win64\sshd.exe (
    echo [ERROR] Extract failed
    echo [ERROR] Extract failed>> %LOG%
    pause
    exit /b 1
)

echo [4/6] Installing sshd service...
echo [4/6] Installing...>> %LOG%
cd /d C:\OpenSSH-Win64
powershell -ExecutionPolicy Bypass -File install-sshd.ps1 2>&1
echo.

echo [5/6] Starting service...
echo [5/6] Starting...>> %LOG%
powershell -NoP -Command "Set-Service sshd -StartupType Automatic -ErrorAction SilentlyContinue; Start-Service sshd -ErrorAction SilentlyContinue; Start-Sleep 2; Get-Service sshd | Format-List Name,Status,StartType" 2>&1
echo.

echo [6/6] Firewall rule...
echo [6/6] Firewall...>> %LOG%
powershell -NoP -Command "Remove-NetFirewallRule -Name sshd -ErrorAction SilentlyContinue; New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22 | Out-Null; Write-Host 'OK firewall'" 2>&1
echo.

echo ============================================
echo   Result
echo ============================================
powershell -NoP -Command "Get-Service sshd -ErrorAction SilentlyContinue | Format-List Name,Status,StartType" 2>&1
echo.
echo Port 22:
netstat -ano | findstr ":22 "
echo.

powershell -NoP -Command "Get-Service sshd -ErrorAction SilentlyContinue | Out-File C:\ssh_setup.txt; netstat -ano | findstr ':22 ' | Out-File C:\ssh_setup.txt -Append" 2>&1

echo ============================================
echo   Check C:\ssh_setup.txt
echo   If Status = Running and Port 22 LISTENING, done.
echo ============================================
pause
