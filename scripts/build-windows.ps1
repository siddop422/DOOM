[CmdletBinding()]
param([string]$ChocolateDoomVersion = "3.1.1", [string]$FreedoomVersion = "0.13.0")
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$RepoRoot = Split-Path -Parent $PSScriptRoot
$BuildRoot = Join-Path $RepoRoot "build"
$DownloadRoot = Join-Path $BuildRoot "downloads"
$StageRoot = Join-Path $BuildRoot "stage"
$LicenseRoot = Join-Path $StageRoot "LICENSES"
New-Item -ItemType Directory -Force -Path $DownloadRoot, $StageRoot, $LicenseRoot | Out-Null

function Download-Checked {
    param([string]$Uri, [string]$Destination, [string]$Sha256 = "", [long]$ExpectedLength = 0)
    if (Test-Path $Destination) { Remove-Item $Destination -Force }
    Invoke-WebRequest -Uri $Uri -OutFile $Destination -UseBasicParsing
    if (!(Test-Path $Destination)) { throw "Download failed: $Uri" }
    $item = Get-Item $Destination
    if ($ExpectedLength -gt 0 -and $item.Length -ne $ExpectedLength) { throw "Unexpected file length for $($item.Name): $($item.Length)" }
    if ($Sha256) {
        $actual = (Get-FileHash $Destination -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $Sha256.ToLowerInvariant()) { throw "SHA-256 mismatch for $($item.Name): $actual" }
    }
}

$chocolateZip = Join-Path $DownloadRoot "chocolate-doom-3.1.1-win64.zip"
$chocolateUrl = "https://github.com/chocolate-doom/chocolate-doom/releases/download/chocolate-doom-$ChocolateDoomVersion/chocolate-doom-$ChocolateDoomVersion-win64.zip"
$chocolateHash = "58c34c61ae954493fce5ff01fd553898240a0de25658aa97b43ac9510c49581f"
Download-Checked $chocolateUrl $chocolateZip $chocolateHash

$freedoomZip = Join-Path $DownloadRoot "freedoom-0.13.0.zip"
$freedoomUrl = "https://github.com/freedoom/freedoom/releases/download/v$FreedoomVersion/freedoom-$FreedoomVersion.zip"
Download-Checked $freedoomUrl $freedoomZip "" 24143781

$engineExtract = Join-Path $BuildRoot "chocolate-doom"
$freedoomExtract = Join-Path $BuildRoot "freedoom"
foreach ($dir in @($engineExtract, $freedoomExtract)) {
    if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}
Expand-Archive -LiteralPath $chocolateZip -DestinationPath $engineExtract -Force
Expand-Archive -LiteralPath $freedoomZip -DestinationPath $freedoomExtract -Force

$engine = Get-ChildItem $engineExtract -Filter "chocolate-doom.exe" -Recurse -File | Select-Object -First 1
if (!$engine) { throw "No chocolate-doom.exe found in the pinned official Windows archive." }
Copy-Item $engine.FullName (Join-Path $StageRoot "DOOM.exe") -Force

$setupExe = Get-ChildItem $engineExtract -Filter "chocolate-doom-setup.exe" -Recurse -File | Select-Object -First 1
if (!$setupExe) { throw "No chocolate-doom-setup.exe found in the official archive." }
Copy-Item $setupExe.FullName (Join-Path $StageRoot "DOOM-Configuration.exe") -Force

$dlls = Get-ChildItem $engine.Directory.FullName -Filter "*.dll" -File
foreach ($dll in $dlls) { Copy-Item $dll.FullName (Join-Path $StageRoot $dll.Name) -Force }
if (!(Get-ChildItem $StageRoot -Filter "*.dll" -File)) { throw "No runtime DLLs found next to the engine." }

foreach ($name in @("freedoom1.wad", "freedoom2.wad")) {
    $wad = Get-ChildItem $freedoomExtract -Filter $name -Recurse -File | Select-Object -First 1
    if (!$wad) { throw "Freedoom archive is missing $name" }
    $target = Join-Path $StageRoot $name
    Copy-Item $wad.FullName $target -Force
    $bytes = [System.IO.File]::ReadAllBytes($target)
    if ([System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -ne "IWAD") { throw "$name has an invalid IWAD header." }
}

$gplUrl = "https://raw.githubusercontent.com/chocolate-doom/chocolate-doom/chocolate-doom-$ChocolateDoomVersion/COPYING.md"
$freedoomLicenseUrl = "https://raw.githubusercontent.com/freedoom/freedoom/v$FreedoomVersion/COPYING.adoc"
Invoke-WebRequest $gplUrl -OutFile (Join-Path $LicenseRoot "GPL-2.0.txt") -UseBasicParsing
Invoke-WebRequest $freedoomLicenseUrl -OutFile (Join-Path $LicenseRoot "Freedoom-BSD-3-Clause.txt") -UseBasicParsing
Copy-Item (Join-Path $RepoRoot "THIRD_PARTY_NOTICES.md") $StageRoot -Force

$readme = @'
DOOM — Windows x64
==================
Offline classic Doom-compatible game package.

START:
  Double-click DOOM.exe. Keep both WAD files and all DLL files beside it.
  If asked to choose an IWAD, select freedoom1.wad or freedoom2.wad.

CAMPAIGNS:
  freedoom1.wad = Freedoom Phase 1
  freedoom2.wad = Freedoom Phase 2

KEYBOARD:
  Arrow keys = move / turn
  Alt + Left/Right = strafe
  Ctrl = fire
  Space = use doors / switches
  Shift = run
  Tab = automap
  Esc = menu
  1–7 = weapon selection where available

Run DOOM-Configuration.exe to customize controls, video and audio. Mouse input is optional.

Original commercial Doom IWADs are not included. Use only a copy you legally own.
See THIRD_PARTY_NOTICES.md and LICENSES for third-party license terms.
'@
Set-Content (Join-Path $StageRoot "README.txt") $readme -Encoding UTF8

$sourceZip = Join-Path $BuildRoot "DOOM-engine-source.zip"
$sourceUrl = "https://github.com/chocolate-doom/chocolate-doom/archive/refs/tags/chocolate-doom-$ChocolateDoomVersion.zip"
Download-Checked $sourceUrl $sourceZip
$sourceHash = (Get-FileHash $sourceZip -Algorithm SHA256).Hash.ToLowerInvariant()
$freedoomHash = (Get-FileHash $freedoomZip -Algorithm SHA256).Hash.ToLowerInvariant()
$metadata = @"
{
  "chocolate_doom_version": "$ChocolateDoomVersion",
  "chocolate_doom_commit": "410d96855b5df5410ff591a90efeafa889119224",
  "chocolate_doom_win64_sha256": "$chocolateHash",
  "freedoom_version": "$FreedoomVersion",
  "freedoom_commit": "8cecc3642861dfb71839984c886d5576fa120d49",
  "freedoom_release_zip_sha256": "$freedoomHash",
  "chocolate_doom_source_zip_sha256": "$sourceHash"
}
"@
Set-Content (Join-Path $StageRoot "UPSTREAM_VERSIONS.json") $metadata -Encoding UTF8
Write-Host "Staged complete DOOM package at $StageRoot"
