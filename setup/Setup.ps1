param([ValidateSet('Install','Remove','Configure','Cleanup')][string]$Action = 'Install')
$ErrorActionPreference = 'Stop'

$dest = Join-Path $env:ProgramFiles 'KanmliKeyboard'
$dll = Join-Path $dest 'DarijaKeys024.dll'
$legacyHelper = Join-Path $dest 'DarijaKeysFocus.exe'
$userDir = Join-Path $env:LOCALAPPDATA 'KanmliKeyboard'
$uninstallKey = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\DarijaKeys'
$files = 'DarijaKeys024.dll','type3arabi.dat','Setup.ps1','Remove.cmd',
         'LICENSE','NOTICE','NOTICE.md','DATASETS.md','COPYRIGHT.md'

function Register-Keyboard([switch]$Remove, [string]$Library = $dll) {
    $list = '/s "' + $Library + '"'
    if ($Remove) { $list = '/u ' + $list }
    $p = Start-Process "$env:SystemRoot\System32\regsvr32.exe" -ArgumentList $list -Wait -PassThru -WindowStyle Hidden
    if ($p.ExitCode) { throw "Windows keyboard registration failed (regsvr32 code $($p.ExitCode))." }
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

# Refresh the signed-in user, never the account used only for elevation.
# A different TSF class and file let the new keyboard coexist with cached code.
$profile = '1801:{EA51B124-1E2E-45E0-92A2-83FED833D8BF}{C52B8A24-54D3-4F08-9C15-0B38D0820A87}'
$prior = @(
    '1801:{EA51B122-1E2E-45E0-92A2-83FED833D8BF}{C52B8A22-54D3-4F08-9C15-0B38D0820A87}',
    '1801:{CF269AD1-1E2E-45E0-92A2-83FED833D8BF}{AC78D5E9-54D3-4F08-9C15-0B38D0820A87}',
    '1801:{3B52A71C-1E2E-45E0-92A2-83FED833D8BF}{914E0C82-54D3-4F08-9C15-0B38D0820A87}'
)
function Update-Layouts($list) {
    $ma = $list | Where-Object LanguageTag -eq 'ar-MA'
    if (!$ma) {
        $list.Add('ar-MA')
        $ma = $list | Where-Object LanguageTag -eq 'ar-MA'
    }
    $changed = $false
    if (!$ma.InputMethodTips.Contains($profile)) {
        $ma.InputMethodTips.Add($profile)
        $changed = $true
    }
    foreach ($old in $prior) {
        if ($ma.InputMethodTips.Remove($old)) { $changed = $true }
    }
    return $changed
}

# Upgrade cleanup only. Never launch an old helper or select an input method.
function Remove-OldStartup {
    $link = Join-Path ([Environment]::GetFolderPath('Startup')) 'DarijaKeys Focus.lnk'
    if (Test-Path -LiteralPath $link) { Remove-Item -LiteralPath $link }
    $once = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce'
    Remove-ItemProperty -LiteralPath $once -Name RestoreDarijaKeysProfile -ErrorAction SilentlyContinue
    $session = (Get-Process -Id $PID).SessionId
    Get-Process DarijaKeysFocus -ErrorAction SilentlyContinue |
        Where-Object SessionId -eq $session | Stop-Process -Force
    foreach ($name in 'DarijaKeysFocus.exe','RestoreDarijaKeys.ps1') {
        $path = Join-Path $userDir $name
        if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
    }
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
    $version = (Get-Item -LiteralPath (Join-Path $PSScriptRoot 'DarijaKeys024.dll')).VersionInfo.ProductVersion
    Write-Host "Installing DarijaKeys $version ..."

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
    $values = @{ DisplayName = 'DarijaKeys'; DisplayVersion = $version; Publisher = 'Abdelouahedb'; DisplayIcon = $dll
                 InstallLocation = $dest; UninstallString = $remove; URLInfoAbout = 'https://github.com/Abdelouahedb/DarijaKeys' }
    foreach ($k in $values.Keys) { New-ItemProperty -Path $uninstallKey -Name $k -Value $values[$k] -Force | Out-Null }
    foreach ($k in 'NoModify','NoRepair') { New-ItemProperty -Path $uninstallKey -Name $k -Value 1 -PropertyType DWord -Force | Out-Null }
    New-ItemProperty -Path $uninstallKey -Name EstimatedSize -Value $size -PropertyType DWord -Force | Out-Null
    if(Test-Path -LiteralPath $legacyHelper){
        try {Remove-Item -LiteralPath $legacyHelper -Force} catch {[void](Move-Aside $legacyHelper)}
    }
    $busy = Clear-Old
    Write-Host "DarijaKeys $version is installed. Press Win + Space and choose DarijaKeys."
    if ($busy) { Write-Host 'Windows will clean up cached files at restart.' }
}

function Remove-Keyboard {

    if (Test-Path -LiteralPath $dll) { Register-Keyboard -Remove }
    # Earlier builds can remain registered for other Windows accounts until uninstall.
    foreach ($legacy in 'Kanmli.dll','DarijaKeysAZ.dll','DarijaKeys022.dll') {
        $path = Join-Path $dest $legacy
        if (Test-Path -LiteralPath $path) { Register-Keyboard -Remove -Library $path }
    }
    foreach ($name in $files + @('DarijaKeysIcons.dll','Kanmli.dll','DarijaKeysAZ.dll','DarijaKeys022.dll','DarijaKeys021.dll','Kanmli.dll.pre-azerty')) {
        $path = Join-Path $dest $name
        if (Test-Path -LiteralPath $path) {
            try { Remove-Item -LiteralPath $path -Force } catch { [void](Move-Aside $path) }
        }
    }
    if(Test-Path -LiteralPath $legacyHelper){
        try {Remove-Item -LiteralPath $legacyHelper -Force} catch {[void](Move-Aside $legacyHelper)}
    }
    $busy = Clear-Old
    if (Test-Path -LiteralPath $uninstallKey) { Remove-Item -LiteralPath $uninstallKey }
    if ((Test-Path -LiteralPath $dest) -and !(Get-ChildItem -LiteralPath $dest -Force)) { Remove-Item -LiteralPath $dest }
    elseif ($busy) { Remove-AtRestart $dest }
    Write-Host 'DarijaKeys is removed. Your settings and learned words stay in %LOCALAPPDATA%\KanmliKeyboard.'
    if ($busy) { Write-Host 'Files still used by open apps go away at the next restart.' }
}

try {
    switch ($Action) {
        'Install' { Install-Keyboard }

        'Remove' { Remove-Keyboard }

        'Cleanup' { Remove-OldStartup }
        'Configure' {
            $list = Get-WinUserLanguageList
            if (Update-Layouts $list) { Set-WinUserLanguageList $list -Force }
            $cfg=Join-Path $userDir 'config.toml'
            if(!(Test-Path $cfg)){
                New-Item -ItemType Directory -Force $userDir | Out-Null
                '[typing]','latin_layout = "azerty"','latin_in_url_email = false' | Set-Content $cfg -Encoding ascii
            }
        }
    }
} catch {
    Write-Host ''
    Write-Host "DarijaKeys setup: $($_.Exception.Message)" -ForegroundColor Red
    if ($Action -in 'Install','Remove') { [void](Read-Host 'Press Enter to close') }
    exit 1
}
if ($Action -in 'Install','Remove') { Start-Sleep -Seconds 3 }
