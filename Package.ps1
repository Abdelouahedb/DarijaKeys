# Builds dist\DarijaKeys-Windows-x64.zip. Windows PowerShell 5.1 or PowerShell 7, x64.
# GNU Rust toolchains need mingw-w64's windres on PATH; MSVC ones need the Windows SDK.
param([string]$Model)   # a local type3arabi.dat; downloaded when absent
$ErrorActionPreference = 'Stop'
if (![Environment]::Is64BitProcess) { throw 'Use 64-bit PowerShell.' }
Set-Location $PSScriptRoot
& "$PSScriptRoot\setup\MigrationTests.ps1"

# The DLL is loaded into every app: no debug info, and no paths of this PC in it.
$env:CARGO_PROFILE_RELEASE_STRIP = 'symbols'
$env:CARGO_PROFILE_RELEASE_DEBUG = '0'
$cargoHome = $env:CARGO_HOME
if (!$cargoHome) { $cargoHome = Join-Path $env:USERPROFILE '.cargo' }
$env:CARGO_ENCODED_RUSTFLAGS = "--remap-path-prefix=$PSScriptRoot=darijakeys", "--remap-path-prefix=$cargoHome=cargo" -join [char]0x1f
cargo build --locked --release -p t3a-tip --lib
if ($LASTEXITCODE) { throw 'Build failed' }
$target = 'target'
if ($env:CARGO_TARGET_DIR) { $target = $env:CARGO_TARGET_DIR }

$modelHash = 'EE62D19ABA4C64818FF0BBABCC7D2DB9A3ABCD8BB629DA4FBA5982DE8A47A9BB'
$cached = 'dist\type3arabi.dat'
$d = 'dist\DarijaKeys'
New-Item -ItemType Directory -Force dist | Out-Null
if ($Model) { Copy-Item -LiteralPath $Model $cached -Force }
elseif (!(Test-Path $cached)) {
    Invoke-WebRequest https://github.com/marouane53/Kanmli/releases/download/model-2026120301/type3arabi.dat -OutFile $cached -UseBasicParsing
}
if ((Get-FileHash $cached).Hash -ne $modelHash) { throw 'Model checksum failed' }

# Always a fresh folder: nothing from an earlier package can slip in.
if (Test-Path $d) { Remove-Item -Recurse -Force $d }
New-Item -ItemType Directory $d | Out-Null
$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /out:dist\FocusTests.exe setup\Keeper.cs setup\FocusTests.cs
if ($LASTEXITCODE) { throw 'Focus helper tests did not compile' }
& .\dist\FocusTests.exe
if ($LASTEXITCODE) { throw 'Focus helper tests failed' }
& $csc /nologo /optimize /target:winexe /platform:x64 /win32icon:crates\t3a-tip\res\brand.ico "/out:$d\DarijaKeysFocus.exe" setup\Keeper.cs setup\Focus.cs
if ($LASTEXITCODE) { throw 'Focus helper compilation failed' }

Copy-Item "$target\release\t3a_tip.dll" "$d\DarijaKeys022.dll"
Copy-Item $cached $d
Copy-Item setup\*.cmd, setup\Setup.ps1, README.md, NOTICE, NOTICE.md, LICENSE, DATASETS.md, COPYRIGHT.md $d
Get-ChildItem $d -File | Sort-Object Name | ForEach-Object { '{0}  {1}' -f (Get-FileHash $_.FullName).Hash, $_.Name } |
    Set-Content "$d\SHA256SUMS" -Encoding ascii
Compress-Archive $d dist\DarijaKeys-Windows-x64.zip -Force
Get-FileHash dist\DarijaKeys-Windows-x64.zip
