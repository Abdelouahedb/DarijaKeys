# Test the installer with simulated Windows profiles. No system settings change.
$ErrorActionPreference = 'Stop'
$source = Get-Content "$PSScriptRoot/Setup.ps1" -Raw
[void][scriptblock]::Create($source)
$start = $source.IndexOf('$profile = ')
$end = $source.IndexOf('function Remove-OldStartup')
. ([scriptblock]::Create($source.Substring($start,$end-$start)))
function Set-DarijaProfile($tip, $flags) {
    if ($flags -eq 0 -and $tip -eq $profile) { $tips.Add($tip) }
    elseif ($flags -eq 1 -and $prior -contains $tip) { [void]$tips.Remove($tip) }
    else { throw "Unexpected layout change $tip" }
    $calls.Add($tip)
}
$us = '0409:00000409'
$fr = '040C:0000040C'
$intl = '0409:00020409'
foreach ($upgrade in $true,$false) {
    foreach ($keepInternational in $true,$false) {
        $tips = [Collections.Generic.List[string]]::new()
        $calls = [Collections.Generic.List[string]]::new()
        $tips.Add($us)
        $tips.Add($fr)
        if ($keepInternational) { $tips.Add($intl) }
        $expected = @($tips.ToArray()) + $profile
        if ($upgrade) { foreach ($old in $prior) { $tips.Add($old) } }
        Update-Layouts $tips.ToArray()
        if (($tips -join ',') -ne ($expected -join ',')) { throw 'Wrong keyboards' }
        $calls.Clear()
        Update-Layouts $tips.ToArray()
        if ($calls.Count) { throw 'Repeat setup changed layouts' }
    }
}
$both = @(0x04090409,0x040C040C,0x04091801,0xF0010409L)
if (!(Test-TransientInternational @($us,$fr) $both '0001')) { throw 'Missed duplicate' }
if (Test-TransientInternational @($us,$intl) $both '0001') { throw 'Removed saved layout' }
if (Test-TransientInternational @($us,'0809:00020409') $both '0001') { throw 'Missed alternate locale' }
if (Test-TransientInternational @($fr) $both '0001') { throw 'No saved US' }
if (Test-TransientInternational @($us) @(0xF0010409L) '0001') { throw 'No loaded US' }
if (Test-TransientInternational @($us) $both '0002') { throw 'Unexpected layout ID' }
if (Test-TransientInternational @($us) @(0x04090409) '0001') { throw 'No duplicate' }
if ($source -match 'Set-WinUserLanguageList|ActivateProfile|Set-WinDefaultInputMethodOverride|SetWinEventHook|\.CreateShortcut\(') { throw 'Unexpected keyboard or startup changes' }
Write-Host 'Manual setup, migration, repeat setup and US-International safeguards passed.'
