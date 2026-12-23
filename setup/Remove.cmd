@echo off
rem Removes DarijaKeys. Settings and learned words stay in your profile.
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Setup.ps1 Cleanup
if errorlevel 1 (echo Previous version cleanup failed. & pause & exit /b 1)
rem One line: this file may be deleted while it runs.
cd /d "%SystemRoot%" & powershell.exe -NoProfile -Command "try{$p=Start-Process powershell.exe -Verb RunAs -Wait -PassThru -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File \"%~dp0Setup.ps1\" Remove');if($p.ExitCode){Write-Host 'DarijaKeys was not removed.'}else{Write-Host 'DarijaKeys is removed.'}}catch{Write-Host $_.Exception.Message}" & pause & exit
