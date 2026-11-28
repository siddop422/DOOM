$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$RepoRoot = Split-Path -Parent $PSScriptRoot
$StageRoot = Join-Path $RepoRoot "build\stage"
$BuildRoot = Join-Path $RepoRoot "build"
$ReleaseRoot = Join-Path $RepoRoot "release"
$InstallerScript = Join-Path $RepoRoot "packaging\windows\installer.iss"
if (!(Test-Path (Join-Path $StageRoot "DOOM.exe"))) { throw "Run build-windows.ps1 first." }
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
$notes = @'
# DOOM for Windows — v1.0.0

Offline package: Chocolate Doom 3.1.1 x64 with Freedoom 0.13.0 Phase 1 and Phase 2.

- DOOM-Windows-x64.zip: extract and run DOOM.exe.
- DOOM-Setup.exe: install and launch using the Start Menu shortcut.
- DOOM.exe: engine alone; download the portable ZIP for game data and DLLs.
- DOOM-engine-source.zip: matching upstream engine source.
- SHA256SUMS.txt: hashes for the downloadable files.

Controls: Arrow keys move/turn; Alt+Left/Right strafe; Ctrl fires; Space uses doors/switches;
Shift runs; Tab opens the automap; Esc opens the menu. Configure alternate keys with
DOOM-Configuration.exe. No mouse is required.
No proprietary commercial Doom IWAD files are included.
'@
Set-Content (Join-Path $ReleaseRoot "RELEASE_NOTES.md") $notes -Encoding UTF8
Write-Host "Portable ZIP and installer created in $ReleaseRoot"
