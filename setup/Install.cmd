@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -Command "Start-Process powershell.exe -Verb RunAs -Wait -ArgumentList ('-NoProfile -NoExit -ExecutionPolicy RemoteSigned -File '+[char]34+(Resolve-Path .\Setup.ps1).Path+[char]34+' Install')"
