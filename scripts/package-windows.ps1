$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$RepoRoot = Split-Path -Parent $PSScriptRoot
$StageRoot = Join-Path $RepoRoot "build\stage"
$BuildRoot = Join-Path $RepoRoot "build"
$ReleaseRoot = Join-Path $RepoRoot "release"
$InstallerScript = Join-Path $RepoRoot "packaging\windows\installer.iss"
if (!(Test-Path (Join-Path $StageRoot "DOOM.exe"))) { throw "Run build-windows.ps1 first." }
if (!(Test-Path (Join-Path $StageRoot "libfluidsynth-3.dll"))) { throw "Required FluidSynth runtime is missing; rebuild with scripts/build-windows.ps1." }
if (Test-Path $ReleaseRoot) { Remove-Item $ReleaseRoot -Recurse -Force }
New-Item -ItemType Directory -Force -Path $ReleaseRoot | Out-Null

Compress-Archive -Path (Join-Path $StageRoot "*") -DestinationPath (Join-Path $ReleaseRoot "DOOM-Windows-x64.zip") -CompressionLevel Optimal

$pf86 = [Environment]::GetFolderPath("ProgramFilesX86")
$candidates = @(
    (Get-Command "ISCC.exe" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue),
    (Join-Path $pf86 "Inno Setup 6\ISCC.exe"),
    (Join-Path $env:ProgramFiles "Inno Setup 6\ISCC.exe")
) | Where-Object { $_ -and (Test-Path $_) }
if (!$candidates) { throw "Inno Setup 6 not found. Install with: choco install innosetup -y" }
& ($candidates | Select-Object -First 1) "/DSourceDir=$StageRoot" "/O$ReleaseRoot" $InstallerScript
if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed: $LASTEXITCODE" }
if (!(Test-Path (Join-Path $ReleaseRoot "DOOM-Setup.exe"))) { throw "Installer output was not created." }

Copy-Item (Join-Path $StageRoot "DOOM.exe") (Join-Path $ReleaseRoot "DOOM.exe") -Force
Copy-Item (Join-Path $BuildRoot "DOOM-engine-source.zip") (Join-Path $ReleaseRoot "DOOM-engine-source.zip") -Force
Copy-Item (Join-Path $BuildRoot "FluidSynth-source.zip") (Join-Path $ReleaseRoot "FluidSynth-source.zip") -Force
$notes = @'
# DOOM for Windows — v1.0.1

Fix release for the missing FluidSynth runtime DLL on Windows.

## Downloads
- DOOM-Windows-x64.zip: extract and run DOOM.exe.
- DOOM-Setup.exe: install and launch using the Start Menu shortcut.
- DOOM.exe: engine alone; download the portable ZIP for game data and runtime DLLs.
- DOOM-engine-source.zip: corresponding Chocolate Doom source.
- FluidSynth-source.zip: corresponding FluidSynth source for the bundled LGPL runtime.
- SHA256SUMS.txt: hashes for the downloadable files.

## Included
Chocolate Doom 3.1.1 (Windows x64), Freedoom 0.13.0 Phase 1 + Phase 2, and the official
FluidSynth 2.6.3 x64 runtime with its DLL dependencies. The package includes the
libfluidsynth-3.dll compatibility filename required by the SDL_mixer build.

No proprietary commercial Doom IWAD files are included.

## Controls
Arrow keys move/turn; Alt+Left/Right strafes; Ctrl fires; Space uses doors/switches;
Shift runs; Tab opens the automap; Esc opens the menu. Use DOOM-Configuration.exe to remap keys.

See README.md in the repository for third-party license notices.
'@
Set-Content (Join-Path $ReleaseRoot "RELEASE_NOTES.md") $notes -Encoding UTF8
Write-Host "Portable ZIP, installer and both matching source archives created in $ReleaseRoot"
