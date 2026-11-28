# DOOM — Classic Doom for Windows

A portable, offline classic Doom package for Windows 10/11 x64, built from the official **Chocolate Doom 3.1.1** Windows binaries and the freely redistributable **Freedoom 0.13.0** game data.

> This repository packages a real Doom-compatible engine and complete free game data. It does not redistribute the proprietary original DOOM.WAD or DOOM2.WAD files.

## Downloads

The **Releases** page is the intended place for ready-to-play Windows downloads:

- **DOOM-Windows-x64.zip** — portable offline game. Extract the ZIP and double-click `DOOM.exe`.
- **DOOM-Setup.exe** — Windows installer with Start Menu shortcuts.
- **DOOM.exe** — engine executable only; use the portable ZIP or installer for the required WAD data and DLLs.
- **DOOM-engine-source.zip** — corresponding Chocolate Doom source archive.
- **SHA256SUMS.txt** — SHA-256 hashes for the release files.

The build workflow publishes `v1.0.0` after the first successful build on `main`. Later builds are attached to GitHub Actions as artifacts; a version tag (for example `v1.0.1`) publishes a versioned Release.

## What is included

- Chocolate Doom 3.1.1, 64-bit Windows build.
- Freedoom 0.13.0 Phase 1 (`freedoom1.wad`) and Phase 2 (`freedoom2.wad`).
- Classic 2.5D Doom rendering and gameplay, including maps, weapons, monsters, sprites, textures, HUD, music and sound supplied by the IWADs.
- Offline play after download.
- Keyboard controls and the upstream configuration utility.
- Support for selecting a legally owned compatible original Doom IWAD through Chocolate Doom's normal IWAD discovery/setup options.

Freedoom is an independent free replacement game-data project. Its content is designed for Doom-compatible engines; it is not the original commercial Doom artwork.

## Quick start

1. Download `DOOM-Windows-x64.zip` from [GitHub Releases](https://github.com/siddop422/DOOM/releases).
2. Extract the complete ZIP to a folder such as `C:\Games\DOOM`.
3. Double-click `DOOM.exe`. Keep the WAD files and DLLs beside the executable.
4. If the game asks for an IWAD, choose `freedoom1.wad` for Phase 1 or `freedoom2.wad` for Phase 2.
5. Start a new game and select a difficulty.

The installer is an alternative to the portable ZIP. It installs the same game files and creates shortcuts.

## Controls

Chocolate Doom uses classic keyboard controls by default. Common bindings are:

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

The exact bindings are configurable. Run **DOOM Configuration** from the Start Menu (or `DOOM-Configuration.exe` in the portable package) to rebind keys. You can configure WASD movement there; no mouse is required to play.

## Original Doom IWADs

If you own a compatible original Doom game, place its legally obtained IWAD in the game folder or select it using the engine's setup/IWAD selection. Common names include `DOOM.WAD` and `DOOM2.WAD`.

Do not download original commercial WAD files from unofficial mirrors. This repository only bundles the free Freedoom game data.

## Save files and configuration

Chocolate Doom stores settings and savegames in the per-user configuration/save directory chosen by the engine on Windows. Use the in-game save/load menu. Do not install the game under a protected system folder if you want to edit game files manually.

## Build and release

The reproducible packaging scripts are in `scripts/`:

- `build-windows.ps1` downloads the pinned upstream engine and Freedoom release, checks their pinned identities, stages the executable, runtime DLLs, WADs and licenses.
- `package-windows.ps1` creates the portable ZIP and Inno Setup installer.
- `verify-release.ps1` checks the PE architecture, IWAD headers, package contents, hashes and strict per-asset size ceiling.

The GitHub Actions workflow is `.github/workflows/windows-release.yml`. It runs on pushes to `main`, version tags and manual dispatch. Each release asset must be smaller than 100,000,000 bytes; the workflow targets 90 MB for the main packages.

To build locally on a Windows x64 machine:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\build-windows.ps1
choco install innosetup -y
.\scripts\package-windows.ps1
.\scripts\verify-release.ps1
```

The scripts use PowerShell and Inno Setup. Network access is needed only to fetch the pinned upstream releases during the build. The resulting game package itself is offline.

## Licenses and attribution

- Chocolate Doom: GNU General Public License v2. The corresponding upstream source is included as a separate release asset and linked in this repository.
- Freedoom: modified BSD 3-clause license. Its license and credits are included in the game package.
- See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the `LICENSES/` folder.

Chocolate Doom and Freedoom are separate upstream projects. This repository is an unofficial packaging project and is not affiliated with or endorsed by id Software, Bethesda, Chocolate Doom or the Freedoom project.
