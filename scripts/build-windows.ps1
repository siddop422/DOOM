[CmdletBinding()]
param(
    [string]$ChocolateDoomVersion = "3.1.1",
    [string]$FreedoomVersion = "0.13.0",
    [string]$FluidSynthVersion = "2.6.3"
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$RepoRoot = Split-Path -Parent $PSScriptRoot
$BuildRoot = Join-Path $RepoRoot "build"
$DownloadRoot = Join-Path $BuildRoot "downloads"
$StageRoot = Join-Path $BuildRoot "stage"
$LicenseRoot = Join-Path $StageRoot "LICENSES"
New-Item -ItemType Directory -Force -Path $DownloadRoot, $StageRoot, $LicenseRoot | Out-Null

function Download-Checked {
    param(
        [Parameter(Mandatory)][string]$Uri,
        [Parameter(Mandatory)][string]$Destination,
        [string]$Sha256 = "",
        [long]$ExpectedLength = 0
    )
    if (Test-Path $Destination) { Remove-Item $Destination -Force }
    Write-Host "Downloading $Uri"
    Invoke-WebRequest -Uri $Uri -OutFile $Destination -UseBasicParsing
    if (!(Test-Path $Destination)) { throw "Download failed: $Uri" }
    $item = Get-Item $Destination
    if ($ExpectedLength -gt 0 -and $item.Length -ne $ExpectedLength) {
        throw "Unexpected file length for $($item.Name): $($item.Length); expected $ExpectedLength."
    }
    if ($Sha256) {
        $actual = (Get-FileHash $Destination -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $Sha256.ToLowerInvariant()) {
            throw "SHA-256 mismatch for $($item.Name): expected $Sha256; got $actual."
        }
    }
}

# Chocolate Doom 3.1.1 official Windows x64 binary package.
$chocolateZip = Join-Path $DownloadRoot "chocolate-doom-3.1.1-win64.zip"
$chocolateUrl = "https://github.com/chocolate-doom/chocolate-doom/releases/download/chocolate-doom-$ChocolateDoomVersion/chocolate-doom-$ChocolateDoomVersion-win64.zip"
$chocolateHash = "58c34c61ae954493fce5ff01fd553898240a0de25658aa97b43ac9510c49581f"
Download-Checked $chocolateUrl $chocolateZip $chocolateHash

# Freedoom 0.13.0 official redistributable game data.
$freedoomZip = Join-Path $DownloadRoot "freedoom-0.13.0.zip"
$freedoomUrl = "https://github.com/freedoom/freedoom/releases/download/v$FreedoomVersion/freedoom-$FreedoomVersion.zip"
Download-Checked $freedoomUrl $freedoomZip "" 24143781

# FluidSynth is required by the Windows SDL_mixer MIDI backend. Pin the official
# x64 C++11 runtime, including the DLLs it depends on, and verify its published hash.
$fluidZip = Join-Path $DownloadRoot "fluidsynth-v2.6.3-win10-x64-cpp11.zip"
$fluidUrl = "https://github.com/FluidSynth/fluidsynth/releases/download/v$FluidSynthVersion/fluidsynth-v$FluidSynthVersion-win10-x64-cpp11.zip"
$fluidHash = "5522023a247de0e7d27c7678733d5abe7a591ef3b5fa400a520b8b50e0ae3791"
Download-Checked $fluidUrl $fluidZip $fluidHash 2732393

$engineExtract = Join-Path $BuildRoot "chocolate-doom"
$freedoomExtract = Join-Path $BuildRoot "freedoom"
$fluidExtract = Join-Path $BuildRoot "fluidsynth"
foreach ($dir in @($engineExtract, $freedoomExtract, $fluidExtract)) {
    if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}
Expand-Archive -LiteralPath $chocolateZip -DestinationPath $engineExtract -Force
Expand-Archive -LiteralPath $freedoomZip -DestinationPath $freedoomExtract -Force
Expand-Archive -LiteralPath $fluidZip -DestinationPath $fluidExtract -Force

$engine = Get-ChildItem $engineExtract -Filter "chocolate-doom.exe" -Recurse -File | Select-Object -First 1
if (!$engine) { throw "No chocolate-doom.exe found in the pinned official Windows archive." }
Copy-Item $engine.FullName (Join-Path $StageRoot "DOOM.exe") -Force

$setupExe = Get-ChildItem $engineExtract -Filter "chocolate-doom-setup.exe" -Recurse -File | Select-Object -First 1
if (!$setupExe) { throw "No chocolate-doom-setup.exe found in the official archive." }
Copy-Item $setupExe.FullName (Join-Path $StageRoot "DOOM-Configuration.exe") -Force

# Copy all DLLs from the full upstream engine package, not only the executable's
# immediate folder. Some upstream runtime dependencies are stored in nested paths.
$engineDlls = Get-ChildItem $engineExtract -Filter "*.dll" -Recurse -File
foreach ($dll in $engineDlls) {
    Copy-Item -LiteralPath $dll.FullName -Destination (Join-Path $StageRoot $dll.Name) -Force
}

# Flatten the official FluidSynth runtime DLL set beside DOOM.exe so the Windows
# loader can resolve both FluidSynth and its dependent DLLs without PATH changes.
$fluidDlls = Get-ChildItem $fluidExtract -Filter "*.dll" -Recurse -File
if (!$fluidDlls) { throw "FluidSynth archive contains no runtime DLLs." }
foreach ($dll in $fluidDlls) {
    Copy-Item -LiteralPath $dll.FullName -Destination (Join-Path $StageRoot $dll.Name) -Force
}

# The Chocolate Doom/SDL_mixer build imports this exact legacy MinGW basename.
# Some newer official FluidSynth Windows packages use fluidsynth-3.dll instead;
# expose the same signed upstream binary under the compatibility filename too.
$fluidLibrary = Get-ChildItem $StageRoot -File |
    Where-Object { $_.Name -in @("libfluidsynth-3.dll", "fluidsynth-3.dll") } |
    Select-Object -First 1
if (!$fluidLibrary) {
    throw "FluidSynth runtime is incomplete: neither libfluidsynth-3.dll nor fluidsynth-3.dll was found in the official x64 archive."
}
$requiredFluidDll = Join-Path $StageRoot "libfluidsynth-3.dll"
if (!(Test-Path $requiredFluidDll)) {
    Copy-Item -LiteralPath $fluidLibrary.FullName -Destination $requiredFluidDll -Force
}
if (!(Test-Path $requiredFluidDll)) { throw "Failed to stage required libfluidsynth-3.dll." }

# Check that every staged DLL, including FluidSynth, is a Windows x64 PE image.
foreach ($dll in (Get-ChildItem $StageRoot -Filter "*.dll" -File)) {
    $stream = [System.IO.File]::OpenRead($dll.FullName)
    try {
        $reader = New-Object System.IO.BinaryReader($stream)
        $stream.Position = 0x3c
        $peOffset = $reader.ReadInt32()
        if ($peOffset -lt 0 -or $peOffset -gt ($stream.Length - 6)) { throw "Invalid PE header in $($dll.Name)." }
        $stream.Position = $peOffset
        if ($reader.ReadUInt32() -ne 0x00004550) { throw "$($dll.Name) is not a PE image." }
        $machine = $reader.ReadUInt16()
        if ($machine -ne 0x8664) { throw "$($dll.Name) is not x64 (machine 0x$('{0:X4}' -f $machine))." }
    }
    finally { $stream.Dispose() }
}

foreach ($name in @("freedoom1.wad", "freedoom2.wad")) {
    $wad = Get-ChildItem $freedoomExtract -Filter $name -Recurse -File | Select-Object -First 1
    if (!$wad) { throw "Freedoom archive is missing $name" }
    $target = Join-Path $StageRoot $name
    Copy-Item $wad.FullName $target -Force
    $bytes = [System.IO.File]::ReadAllBytes($target)
    if ([System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -ne "IWAD") { throw "$name has an invalid IWAD header." }
}

# Include complete upstream license notices.
$gplUrl = "https://raw.githubusercontent.com/chocolate-doom/chocolate-doom/chocolate-doom-$ChocolateDoomVersion/COPYING.md"
$freedoomLicenseUrl = "https://raw.githubusercontent.com/freedoom/freedoom/v$FreedoomVersion/COPYING.adoc"
$fluidLicenseUrl = "https://raw.githubusercontent.com/FluidSynth/fluidsynth/v$FluidSynthVersion/LICENSE"
Invoke-WebRequest $gplUrl -OutFile (Join-Path $LicenseRoot "GPL-2.0.txt") -UseBasicParsing
Invoke-WebRequest $freedoomLicenseUrl -OutFile (Join-Path $LicenseRoot "Freedoom-BSD-3-Clause.txt") -UseBasicParsing
Invoke-WebRequest $fluidLicenseUrl -OutFile (Join-Path $LicenseRoot "FluidSynth-LGPL-2.1.txt") -UseBasicParsing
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
The portable package includes the required FluidSynth runtime and its DLL dependencies.

Original commercial Doom IWADs are not included. Use only a copy you legally own.
See THIRD_PARTY_NOTICES.md and LICENSES for third-party license terms.
'@
Set-Content (Join-Path $StageRoot "README.txt") $readme -Encoding UTF8

# Ship matching source archives for GPL/LGPL runtime components.
$chocolateSourceZip = Join-Path $BuildRoot "DOOM-engine-source.zip"
$chocolateSourceUrl = "https://github.com/chocolate-doom/chocolate-doom/archive/refs/tags/chocolate-doom-$ChocolateDoomVersion.zip"
Download-Checked $chocolateSourceUrl $chocolateSourceZip

$fluidSourceZip = Join-Path $BuildRoot "FluidSynth-source.zip"
$fluidSourceUrl = "https://github.com/FluidSynth/fluidsynth/archive/cd8b576ae6d33b805378356e5b33ec9f9c5b2e1b.zip"
Download-Checked $fluidSourceUrl $fluidSourceZip

$sourceHash = (Get-FileHash $chocolateSourceZip -Algorithm SHA256).Hash.ToLowerInvariant()
$fluidSourceHash = (Get-FileHash $fluidSourceZip -Algorithm SHA256).Hash.ToLowerInvariant()
$freedoomHash = (Get-FileHash $freedoomZip -Algorithm SHA256).Hash.ToLowerInvariant()
$metadata = @"
{
  "chocolate_doom_version": "$ChocolateDoomVersion",
  "chocolate_doom_commit": "410d96855b5df5410ff591a90efeafa889119224",
  "chocolate_doom_win64_sha256": "$chocolateHash",
  "freedoom_version": "$FreedoomVersion",
  "freedoom_commit": "8cecc3642861dfb71839984c886d5576fa120d49",
  "freedoom_release_zip_sha256": "$freedoomHash",
  "fluidsynth_version": "$FluidSynthVersion",
  "fluidsynth_commit": "cd8b576ae6d33b805378356e5b33ec9f9c5b2e1b",
  "fluidsynth_win64_sha256": "$fluidHash",
  "fluidsynth_source_zip_sha256": "$fluidSourceHash",
  "chocolate_doom_source_zip_sha256": "$sourceHash"
}
"@
Set-Content (Join-Path $StageRoot "UPSTREAM_VERSIONS.json") $metadata -Encoding UTF8

Write-Host "Staged DOOM, Freedoom campaigns and complete FluidSynth runtime at $StageRoot"
Write-Host "Required runtime present: $(Join-Path $StageRoot 'libfluidsynth-3.dll')"
