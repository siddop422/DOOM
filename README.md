# DOOM — Classic Doom for Windows

A portable, offline classic Doom package for Windows 10/11 x64, built from the official **Chocolate Doom 3.1.1** Windows binaries, **Freedoom 0.13.0** game data and the **FluidSynth 2.6.3** MIDI runtime.

> This repository packages a real Doom-compatible engine and free game data. It does not redistribute proprietary original DOOM.WAD or DOOM2.WAD files.

## Downloads

See [GitHub Releases](https://github.com/siddop422/DOOM/releases):

- **DOOM-Windows-x64.zip** — portable offline game. Extract and double-click `DOOM.exe`.
- **DOOM-Setup.exe** — Windows installer with Start Menu shortcuts.
- **DOOM.exe** — engine executable only; use the portable ZIP/installer for WAD data and DLLs.
- **DOOM-engine-source.zip** — matching Chocolate Doom source.
- **FluidSynth-source.zip** — matching source for the bundled LGPL MIDI runtime.
- **SHA256SUMS.txt** — SHA-256 hashes for the release files.

## Included

- Chocolate Doom 3.1.1, 64-bit Windows build.
- Freedoom 0.13.0 Phase 1 (`freedoom1.wad`) and Phase 2 (`freedoom2.wad`).
- FluidSynth 2.6.3 official Windows x64 runtime, including its dependent DLLs.
- The required `libfluidsynth-3.dll` runtime filename, so the game does not require users to install FluidSynth separately.
- Classic 2.5D Doom rendering and gameplay, with maps, weapons, monsters, sprites, textures, HUD, music and sound supplied by the IWADs.
- Offline play after download and keyboard controls.

Freedoom is an independent free replacement game-data project, not the original commercial Doom artwork.

## Quick start

1. Download `DOOM-Windows-x64.zip` from [GitHub Releases](https://github.com/siddop422/DOOM/releases).
2. Extract the complete ZIP to a folder such as `C:\Games\DOOM`.
3. Double-click `DOOM.exe`. Keep the WAD files and all DLLs beside the executable.
4. If prompted, choose `freedoom1.wad` for Phase 1 or `freedoom2.wad` for Phase 2.
5. Start a new game and select a difficulty.

The installer is an alternative to the portable ZIP. It installs the same complete game and creates shortcuts.

## Controls

Chocolate Doom uses classic keyboard controls by default:

| Key | Action |
|---|---|
| Arrow keys | Move forward/back and turn |
| Alt + Left/Right | Strafe |
| Ctrl | Fire |
| Space | Use doors and switches |
| Shift | Run |
| Tab | Automap |
| Esc | Menu |
| 1–7 | Select available weapons |

Run **DOOM-Configuration.exe** to rebind keys and change display/audio options. WASD can be configured; mouse input is optional.

## Original Doom IWADs

If you own a compatible original Doom game, place its legally obtained IWAD in the game folder or select it with the engine's IWAD discovery/setup. Common filenames include `DOOM.WAD` and `DOOM2.WAD`. Do not download commercial WAD files from unofficial mirrors.

## Save files and configuration

Chocolate Doom stores settings and savegames in the per-user configuration/save directory chosen by the engine on Windows. Use the in-game save/load menu.

## Build and release

The reproducible packaging scripts are in `scripts/`:

- `build-windows.ps1` downloads and verifies pinned Chocolate Doom, Freedoom and FluidSynth packages; stages the game, all runtime DLLs, required licenses and corresponding source archives.
- `package-windows.ps1` creates the portable ZIP and Inno Setup installer.
- `verify-release.ps1` checks the PE architecture, IWAD headers, FluidSynth DLL, ZIP contents, checksums and strict per-asset size ceiling.
- `tests/smoke-test.ps1` starts a real Freedoom campaign briefly to test runtime DLL loading on the Windows runner.

The GitHub Actions workflow is `.github/workflows/windows-release.yml`. It runs on pushes to `main`, version tags and manual dispatch. Each release asset must be smaller than 100,000,000 bytes.

To build locally on Windows x64:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\build-windows.ps1
choco install innosetup -y
.\scripts\package-windows.ps1
.\scripts\verify-release.ps1
```

The resulting game is fully offline after download.

## Licenses and attribution

- Chocolate Doom: GNU GPL v2.
- Freedoom: modified BSD 3-clause.
- FluidSynth: GNU LGPL v2.1 or later.
- See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the packaged `LICENSES/` directory. Matching Chocolate Doom and FluidSynth source archives are attached to the release.

This is an unofficial packaging project and is not affiliated with or endorsed by id Software, Bethesda, Chocolate Doom or the Freedoom project.
