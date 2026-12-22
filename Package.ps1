$ErrorActionPreference='Stop'
if(!$IsWindows -or ![Environment]::Is64BitProcess){throw 'Use Windows x64 PowerShell 7'}
cargo build --locked --release -p t3a-tip
if($LASTEXITCODE){throw 'Build failed'}
$d='dist/DarijaKeys'
New-Item -ItemType Directory -Force $d | Out-Null
$fx="$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319"
& "$fx\csc.exe" /nologo /target:winexe /platform:x64 /win32icon:crates\t3a-tip\res\brand.ico /out:dist\DarijaKeys\DarijaKeysFocus.exe /r:$fx\WPF\UIAutomationClient.dll /r:$fx\WPF\UIAutomationTypes.dll /r:$fx\WPF\WindowsBase.dll setup\Focus.cs
if($LASTEXITCODE){throw 'Focus helper compilation failed'}
Copy-Item setup/Focus.ps1 $d
Copy-Item target/release/t3a_tip.dll "$d/Kanmli.dll"
if(!(Test-Path "$d/type3arabi.dat")){Invoke-WebRequest https://github.com/marouane53/Kanmli/releases/download/model-2026120301/type3arabi.dat -OutFile "$d/type3arabi.dat"}
if((Get-FileHash "$d/type3arabi.dat").Hash -ne 'EE62D19ABA4C64818FF0BBABCC7D2DB9A3ABCD8BB629DA4FBA5982DE8A47A9BB'){throw 'Model checksum failed'}
Copy-Item setup/*.cmd,README.md,NOTICE,NOTICE.md,LICENSE,DATASETS.md,COPYRIGHT.md $d
(Get-Content setup/Setup.ps1.in -Raw).Replace('DLLHASH',(Get-FileHash "$d/Kanmli.dll").Hash) | Set-Content "$d/Setup.ps1"
Compress-Archive $d dist/DarijaKeys-Windows-x64.zip -Force
