# DarijaKeys setup. Run it through Install.cmd / Remove.cmd, which start two parts:
#   Setup.ps1 Install|Remove        as administrator: program files and Windows registration
#   Setup.ps1 EnableFocus|DisableFocus   as the signed-in user: the focus helper at sign-in
param([ValidateSet('Install','Remove','EnableFocus','DisableFocus')][string]$Action = 'Install')
$ErrorActionPreference = 'Stop'

$dest = Join-Path $env:ProgramFiles 'KanmliKeyboard'
$dll = Join-Path $dest 'Kanmli.dll'
$helper = Join-Path $dest 'DarijaKeysFocus.exe'
$userDir = Join-Path $env:LOCALAPPDATA 'KanmliKeyboard'
$uninstallKey = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\DarijaKeys'
$files = 'Kanmli.dll','type3arabi.dat','DarijaKeysFocus.exe','Setup.ps1','Remove.cmd',
         'LICENSE','NOTICE','NOTICE.md','DATASETS.md','COPYRIGHT.md'

function Register-Keyboard([switch]$Remove) {
    $list = '/s "' + $dll + '"'
    if ($Remove) { $list = '/u ' + $list }
    $p = Start-Process "$env:SystemRoot\System32\regsvr32.exe" -ArgumentList $list -Wait -PassThru -WindowStyle Hidden
    if ($p.ExitCode) { throw "Windows keyboard registration failed (regsvr32 code $($p.ExitCode))." }
}

# Ask the helper to close (0.2.0 and later), then end it if it is an older one.
function Stop-Helper {
    $running = @(Get-Process DarijaKeysFocus -ErrorAction SilentlyContinue)
    if (!$running) { return }
    foreach ($exe in $helper, (Join-Path $PSScriptRoot 'DarijaKeysFocus.exe')) {
        if (Test-Path -LiteralPath $exe) { Start-Process $exe -ArgumentList '--exit'; break }
    }
    foreach ($p in $running) { if (!$p.WaitForExit(2000)) { Stop-Process -Id $p.Id -Force } }
}

# Windows deletes the file at the next restart: apps that use it now keep it until then.
function Remove-AtRestart([string]$path) {
    if (!('DarijaKeys.Native' -as [type])) {
        Add-Type -Namespace DarijaKeys -Name Native -MemberDefinition '[DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern bool MoveFileEx(string from, IntPtr to, int flags);'
    }
    [void][DarijaKeys.Native]::MoveFileEx($path, [IntPtr]::Zero, 4)
}

# A loaded DLL cannot be overwritten or deleted, but it can be renamed.
function Move-Aside([string]$path) {
    $old = '{0}.{1}.old' -f $path, [guid]::NewGuid().ToString('N').Substring(0, 8)
    Move-Item -LiteralPath $path -Destination $old
    return $old
}

function Clear-Old {
    $left = 0
    foreach ($f in @(Get-ChildItem -LiteralPath $dest -Filter '*.old' -File -ErrorAction SilentlyContinue)) {
        try { Remove-Item -LiteralPath $f.FullName -Force } catch { Remove-AtRestart $f.FullName; $left++ }
    }
    return $left
}

function Install-Keyboard {
    if (![Environment]::Is64BitOperatingSystem) { throw 'DarijaKeys needs 64-bit Windows.' }
    # Check everything before touching the installed version.
    foreach ($line in Get-Content -LiteralPath (Join-Path $PSScriptRoot 'SHA256SUMS')) {
        $hash, $name = $line -split '\s+', 2
        $path = Join-Path $PSScriptRoot $name
        if (!(Test-Path -LiteralPath $path)) { throw "$name is missing. Extract the whole ZIP first, then run Install.cmd." }
        if ((Get-FileHash -LiteralPath $path).Hash -ne $hash) { throw "$name is damaged. Download the ZIP again." }
    }
    $version = (Get-Item -LiteralPath (Join-Path $PSScriptRoot 'Kanmli.dll')).VersionInfo.ProductVersion
    Write-Host "Installing DarijaKeys $version ..."
    Stop-Helper
    New-Item -ItemType Directory -Force $dest | Out-Null
    $undo = @()
    try {
        foreach ($name in $files) {
            $from = Join-Path $PSScriptRoot $name
            $to = Join-Path $dest $name
            $exists = Test-Path -LiteralPath $to
            if ($exists -and (Get-FileHash -LiteralPath $to).Hash -eq (Get-FileHash -LiteralPath $from).Hash) { continue }
            # Copied next to its final place first, so a full disk cannot leave half a file there.
            Copy-Item -LiteralPath $from -Destination "$to.new" -Force
            $old = $null
            if ($exists) { $old = Move-Aside $to }
            $undo += ,@($to, $old)
            Move-Item -LiteralPath "$to.new" -Destination $to
        }
        Register-Keyboard
    } catch {
        $why = $_
        [array]::Reverse($undo)
        foreach ($u in $undo) {
            if (Test-Path -LiteralPath $u[0]) { [void](Move-Aside $u[0]) }
            if ($u[1]) { Move-Item -LiteralPath $u[1] -Destination $u[0] }
        }
        Get-ChildItem -LiteralPath $dest -Filter '*.new' -File | Remove-Item -Force
        if ($undo.Count -and (Test-Path -LiteralPath $dll)) { try { Register-Keyboard } catch {} }
        throw "Nothing was changed: $why"
    }
    $size = [int]((Get-ChildItem -LiteralPath $dest -File | Measure-Object Length -Sum).Sum / 1KB)
    New-Item -Path $uninstallKey -Force | Out-Null
    $remove = '"' + (Join-Path $dest 'Remove.cmd') + '"'
    $values = @{ DisplayName = 'DarijaKeys'; DisplayVersion = $version; Publisher = 'Abdelouahedb'; DisplayIcon = $helper
                 InstallLocation = $dest; UninstallString = $remove; URLInfoAbout = 'https://github.com/Abdelouahedb/DarijaKeys' }
    foreach ($k in $values.Keys) { New-ItemProperty -Path $uninstallKey -Name $k -Value $values[$k] -Force | Out-Null }
    foreach ($k in 'NoModify','NoRepair') { New-ItemProperty -Path $uninstallKey -Name $k -Value 1 -PropertyType DWord -Force | Out-Null }
    New-ItemProperty -Path $uninstallKey -Name EstimatedSize -Value $size -PropertyType DWord -Force | Out-Null
    $busy = Clear-Old
    Write-Host "DarijaKeys $version is installed. Press Win + Space and choose DarijaKeys."
    if ($busy) { Write-Host 'Apps that are open now keep the previous version until you reopen them (or restart Windows).' }
}

function Remove-Keyboard {
    Stop-Helper
    if (Test-Path -LiteralPath $dll) { Register-Keyboard -Remove }
    foreach ($name in $files + 'DarijaKeysIcons.dll') {
        $path = Join-Path $dest $name
        if (Test-Path -LiteralPath $path) {
            try { Remove-Item -LiteralPath $path -Force } catch { [void](Move-Aside $path) }
        }
    }
    $busy = Clear-Old
    if (Test-Path -LiteralPath $uninstallKey) { Remove-Item -LiteralPath $uninstallKey }
    if ((Test-Path -LiteralPath $dest) -and !(Get-ChildItem -LiteralPath $dest -Force)) { Remove-Item -LiteralPath $dest }
    elseif ($busy) { Remove-AtRestart $dest }
    Write-Host 'DarijaKeys is removed. Your settings and learned words stay in %LOCALAPPDATA%\KanmliKeyboard.'
    if ($busy) { Write-Host 'Files still used by open apps go away at the next restart.' }
}

function Get-Link { Join-Path ([Environment]::GetFolderPath('Startup')) 'DarijaKeys Focus.lnk' }

function Enable-Focus {
    if (!(Test-Path -LiteralPath $helper)) { throw 'Install DarijaKeys first.' }
    Stop-Helper
    $config = Join-Path $userDir 'config.toml'
    if (!(Test-Path -LiteralPath $config)) {
        New-Item -ItemType Directory -Force $userDir | Out-Null
        '[general]','mode_scope = "global"','[typing]','latin_in_url_email = false' | Set-Content -LiteralPath $config -Encoding ascii
    }
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut((Get-Link))
    $link.TargetPath = $helper
    $link.WorkingDirectory = $dest
    $link.Description = 'Keeps DarijaKeys selected across apps'
    $link.Save()
    # Up to 0.1.1 the helper was copied to the user's folder.
    $previous = Join-Path $userDir 'DarijaKeysFocus.exe'
    if (Test-Path -LiteralPath $previous) { try { Remove-Item -LiteralPath $previous } catch {} }
    Start-Process $helper
    Write-Host 'The focus helper is on and starts at sign-in (DK icon near the clock; right-click to pause or exit).'
}

function Disable-Focus {
    Stop-Helper
    $link = Get-Link
    if (Test-Path -LiteralPath $link) { Remove-Item -LiteralPath $link }
    Write-Host 'The focus helper is off.'
}

try {
    switch ($Action) {
        'Install' { Install-Keyboard }
        'Remove' { Remove-Keyboard }
        'EnableFocus' { Enable-Focus }
        'DisableFocus' { Disable-Focus }
    }
} catch {
    Write-Host ''
    Write-Host "DarijaKeys setup: $($_.Exception.Message)" -ForegroundColor Red
    if ($Action -in 'Install','Remove') { [void](Read-Host 'Press Enter to close') }
    exit 1
}
if ($Action -in 'Install','Remove') { Start-Sleep -Seconds 3 }
