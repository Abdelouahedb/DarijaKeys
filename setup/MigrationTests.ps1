# Test migration against in-memory language lists without applying any settings.
$source = Get-Content "$PSScriptRoot/Setup.ps1" -Raw
[void][scriptblock]::Create($source)
$start = $source.IndexOf('$profile = ')
$end = $source.IndexOf('function Remove-OldStartup')
. ([scriptblock]::Create($source.Substring($start,$end-$start)))
foreach ($upgrade in $true,$false) {
    $languages = New-WinUserLanguageList 'en-US'
    $languages.Add('fr-FR')
    if ($upgrade) {
        $languages.Add('ar-MA')
        $languages[2].InputMethodTips.Clear()
        foreach ($id in $prior) { $languages[2].InputMethodTips.Add($id) }
    }
    $original = $languages[0,1].InputMethodTips -join ','
    if (!(Update-Layouts $languages)) { throw 'Profile not added' }
    if (Update-Layouts $languages) { throw 'Redundant language update' }
    if (($languages[0,1].InputMethodTips -join ',') -ne $original) { throw 'Changed unrelated keyboard' }
    if ($languages[2].InputMethodTips -notcontains $profile) { throw 'Missing profile' }
    foreach ($id in $prior) { if ($languages[2].InputMethodTips -contains $id) { throw 'Duplicate' } }
}
if ($source -match 'ActivateProfile|Set-WinDefaultInputMethodOverride|SetWinEventHook|\.CreateShortcut\(') {throw 'Unexpected switching or startup code'}
Write-Host 'Manual installation, migration and repeat setup passed.'
