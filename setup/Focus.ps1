$ErrorActionPreference='Stop'
$folder=Join-Path $env:LOCALAPPDATA 'KanmliKeyboard'
$exe=Join-Path $folder 'DarijaKeysFocus.exe'
$link=Join-Path ([Environment]::GetFolderPath('Startup')) 'DarijaKeys Focus.lnk'
if($args[0] -eq 'Disable'){
    if(Test-Path -LiteralPath $link){Remove-Item -LiteralPath $link}
    if(Get-Process DarijaKeysFocus -ErrorAction SilentlyContinue){
        Write-Host 'Startup disabled. Exit the helper from its tray menu and run DisableFocus again to remove the executable.'
        return
    }
    if(Test-Path -LiteralPath $exe){Remove-Item -LiteralPath $exe}
    Write-Host 'Focus helper disabled.'
    return
}
if(Get-Process DarijaKeysFocus -ErrorAction SilentlyContinue){throw 'Exit the existing focus helper via its tray menu first.'}
New-Item -ItemType Directory -Force $folder | Out-Null
Copy-Item "$PSScriptRoot\DarijaKeysFocus.exe" $exe -Force
$config=Join-Path $folder 'config.toml'
if(!(Test-Path -LiteralPath $config)){
    '[general]','mode_scope = "global"','[typing]','latin_in_url_email = false' | Set-Content $config -Encoding ascii
}
$shortcut=(New-Object -ComObject WScript.Shell).CreateShortcut($link)
$shortcut.TargetPath=$exe
$shortcut.Save()
Start-Process $exe -WindowStyle Hidden
Write-Host 'Focus helper enabled for this account and at sign-in.'
