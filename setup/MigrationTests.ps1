$ErrorActionPreference = 'Stop'
# Run after Package.ps1. Exercise migration without changing the user's layout list.
$source = Get-Content "$PSScriptRoot/Setup.ps1" -Raw
$start = $source.IndexOf('$profile = ')
$end = $source.IndexOf('function Install-Keyboard')
. ([scriptblock]::Create($source.Substring($start,$end-$start)))
function Get-WinUserLanguageList { [pscustomobject]@{InputMethodTips=$entries} }
function Set-Profile($tip,$flags) {
    if ($flags -eq 0) { [void]$entries.Add($tip) }
    else { [void]$entries.Remove($tip) }
}
function Select-Keyboard { if($fail){ throw 'activation failed' } }
$entries=[Collections.Generic.HashSet[string]]::new()
[void]$entries.Add('0409:00000409')
[void]$entries.Add('040C:0000040C')
foreach($tip in $prior){[void]$entries.Add($tip)}
$fail=$true
try { Activate-Keyboard; throw 'expected failure' } catch { if($_.Exception.Message -ne 'activation failed'){throw} }
foreach($tip in $prior){if(!$entries.Contains($tip)){throw 'lost old profile on failure'}}
$fail=$false
Activate-Keyboard
Activate-Keyboard
if(!$entries.SetEquals([string[]]@('0409:00000409','040C:0000040C',$profile))){throw 'incorrect migration'}
Write-Host 'OK: activation failure, migration, repeat installation, other layouts preserved'
