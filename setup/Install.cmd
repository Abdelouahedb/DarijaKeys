@echo off
rem Installs or upgrades DarijaKeys. Windows asks for administrator approval once.
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Setup.ps1 Cleanup
if errorlevel 1 (echo Previous version cleanup failed. & pause & exit /b 1)
if not exist Setup.ps1 (echo Extract the whole ZIP first, then run Install.cmd. & pause & exit /b 1)
powershell.exe -NoProfile -Command "try{$p=Start-Process powershell.exe -Verb RunAs -Wait -PassThru -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File \"'+(Resolve-Path .\Setup.ps1).ProviderPath+'\" Install');exit $p.ExitCode}catch{Write-Host $_.Exception.Message;exit 1}"
if errorlevel 1 (echo DarijaKeys was not installed. & pause & exit /b 1)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Setup.ps1 Configure
if errorlevel 1 (echo Keyboard configuration failed. & pause & exit /b 1)
echo.
echo Press Win + Space and choose DarijaKeys.
pause
