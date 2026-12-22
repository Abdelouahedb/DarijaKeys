@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Setup.ps1 DisableFocus
pause
