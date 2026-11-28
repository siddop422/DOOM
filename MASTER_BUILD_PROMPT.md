# MASTER BUILD PROMPT — DOOM (Windows x64) — Complete Offline Game + GitHub Release

> **Target repository:** https://github.com/siddop422/DOOM  
> **Default branch:** `main`  
> **Primary deliverables:** a complete playable classic-Doom-style game, a Windows x64 `DOOM.exe`, an installer/portable package, and a tested GitHub Release.  
> **Hard size ceiling:** every uploaded release file must be **strictly smaller than 100,000,000 bytes**. Aim for a complete portable package below 90 MB so there is headroom.

---

## 0. Your role and execution rules

Act as a senior game-engine developer, Windows build engineer, game QA engineer, asset/licensing reviewer, and release engineer. You are responsible for actually implementing, compiling, testing, packaging, and publishing the game in this repository.

This is an execution task, not a brainstorming task. Do not stop after writing a plan, a mock-up, a launcher, a README, or a proof-of-concept. Do not merely tell me how to build it. Make the files, build the real game, run the tests, repair failures, create the release, and verify the release assets are downloadable.

The repository is currently empty. Initialize it cleanly on `main`. Do not assume there is an existing game, engine, asset folder, or build system to preserve. Do not ask me to choose an engine or provide assets: choose the technically sound approach and proceed.

Use tools available in your environment to inspect the repository, download permitted upstream source/assets, edit files, compile on Windows, run tests, push commits, trigger Actions, and inspect the resulting release. If an operation is unavailable, complete every other part possible and clearly report the exact blocker. Never pretend a build, test, upload, or release succeeded unless you verified it.

**Do not create a fake Doom-themed menu over an unrelated game.** The actual game must be playable and use a real Doom-compatible engine, real maps, real weapon/enemy sprites and animations, real sound/music, and real gameplay logic.

## 1. What we are building

Create a Windows game called **DOOM** that recreates the classic 1993-era Doom experience as faithfully as legally possible:

- The unmistakable fast first-person combat, maze-like levels, doors, switches, keys, secrets, lifts, elevators, hazards, pickups, weapons, monsters, projectiles, hitscan attacks, gore effects where provided by the licensed content, and level progression.
- Classic low-resolution, high-contrast, dark science-fiction/horror presentation; textured walls, floors and ceilings; sprite-based enemies and weapons; animated textures; animated monsters; muzzle flashes; weapon bob/recoil; damage feedback; pickups; explosions; projectile animation; and retro lighting.
- Classic title screen, menu, episode/skill selection, status bar, HUD, automap, intermission screen, cast/credits where present, save/load menus, options, sound controls, and keyboard bindings.
- Authentic Doom-style sound effects and music from the legally redistributable game data.
- A complete single-player campaign available immediately after extraction/installation, with no internet connection, account, API key, external launcher, or manual asset hunt required.
- Support for a player's own original Doom IWAD as an optional choice, while shipping a complete playable free-data option by default.

**Important design decision:** classic Doom is a 2.5D sector-based game, not a modern polygonal 3D shooter. Preserve that original visual style and gameplay. Do not replace it with a generic 3D arena, raycasting demo, browser game, or a fake 3D scene. Faithful Doom rendering and mechanics are the target.

## 2. Engine and asset strategy — use the real thing

Use the mature, historically accurate **Chocolate Doom** engine as the primary game engine (or a demonstrably equivalent, actively maintained, open-source vanilla-compatible Doom engine if Chocolate Doom cannot be built reliably). Chocolate Doom's purpose is to reproduce the original DOS Doom behaviour and presentation on modern systems.

Upstream references:
- Engine: https://github.com/chocolate-doom/chocolate-doom
- Engine downloads/build information: https://www.chocolate-doom.org/
- Free game data: https://github.com/freedoom/freedoom
- Freedoom manual and compatibility information: https://freedoom.github.io/

Use the latest stable, compatible versions available at implementation time, but **pin exact tags/commits and record them**. Do not build from an unpinned moving branch in CI.

### Required default game content

Use the official **Freedoom** IWAD files as the bundled, redistributable default game data:

- `freedoom1.wad` for the Doom-I-style campaign.
- `freedoom2.wad` for the Doom-II-style campaign, if the combined release still fits the size ceiling.

Use the latest stable Freedoom distribution or build the WADs from the official source repository. Verify the downloaded artifacts and their integrity. Include the correct Freedoom copyright, credits, and BSD-style license notice in the game package and repository. Do not remove or rewrite upstream notices.

Freedoom is designed as a free replacement game-data project compatible with Doom engines. Its art and level data are replacement assets, not a claim that the original proprietary Doom artwork is included.

### Original Doom data support

The game should also let a player select an original `DOOM.WAD`, `DOOM2.WAD`, or other compatible IWAD from a copy they legally own. Detect common installation locations where reasonable, and provide a clear browse-for-IWAD option.

**Never download, commit, package, or redistribute proprietary original Doom IWADs, ripped commercial textures, original copyrighted music, or extracted assets from unofficial mirrors.** If the player supplies their own original IWAD, use it. Otherwise, start with the bundled Freedoom data. Do not make the player supply any IWAD for the default free game to work.

### Engine source and license compliance

- Keep the full corresponding source for the engine version being distributed, either vendored in the repository or included as a pinned, reproducible source archive/submodule that users can actually retrieve.
- Include Chocolate Doom's GPL-2.0 license and required notices.
- Include Freedoom's license and credits alongside the redistributable WAD files.
- Include a `THIRD_PARTY_NOTICES.md` documenting every engine, library, asset/data pack, tool, and license used.
- Preserve all license files and attribution.
- Make the repository's source/build arrangement comply with the licenses of the components actually distributed. Do not assume that a binary-only redistribution is permitted.
- Do not include assets whose redistribution terms are unclear. Prefer Freedoom and clearly licensed community-created assets.

## 3. Game experience and feature checklist

Do not invent placeholder content when the engine and IWAD already provide authentic functionality. Configure and package the real engine/data correctly.

### 3.1 Startup and menus

On first launch, the player must see the classic Doom experience and reach the game without confusion:

- Start directly into the classic game title/menu screen, not a command prompt, terminal, blank window, browser page, or developer console.
- The menu must be responsive to keyboard input.
- New Game must allow campaign/episode selection where supported, difficulty/skill selection, and then load an actual playable map.
- Continue/load, save, options, sound, controls, and quit must work.
- Menus must not freeze, hang, disappear behind another window, or become impossible to navigate.
- Provide a sensible first-run configuration. Save files and settings must persist in a writable per-user folder, not a protected Program Files directory.
- Handle missing/corrupt WAD files with a useful error and an option to browse for an IWAD; do not silently close.

### 3.2 Gameplay

Verify real gameplay for every bundled campaign selected for release:

- Move through real maps with textured geometry, doors, lifts, stairs, switches, keys, secrets, hazards, and level exits.
- Enemies must use the engine's actual AI, sight checks, attack behaviours, reactions, pain/death states, and animation frames.
- Weapons must have authentic weapon sprites and firing/reload/cooldown/flash animations and correct ammo usage.
- Hitscan weapons and projectiles must register hits correctly.
- Enemy and player damage, death, armor, health, pickups, keys, ammunition, power-ups, and weapon switching must work.
- Level progression, intermission, save/load, and campaign completion must work.
- The player must not spawn inside walls, get stuck due to bad input, or be unable to open a required door.
- Maintain classic Doom speed and responsiveness. Do not add arbitrary slow movement, excessive camera inertia, modern ability systems, or unnecessary mechanics that change the original feel.

### 3.3 Visuals and animation

The result must look like a real classic Doom game, not a flat-color prototype:

- Use the WAD's authentic textures, flats, sprites, palettes, animated textures, status bar graphics, weapon sprites, enemy sprites, menu graphics, and map geometry.
- Preserve original sprite-based character/enemy rendering and frame animation.
- Preserve the retro resolution, aspect ratio, palette, texture filtering, and visual presentation as appropriate to the selected engine.
- Provide fullscreen/windowed mode and sensible integer/scaled display options. Do not stretch the 4:3 image incorrectly.
- Default to a crisp classic look. Any filtering/scaling option must be optional.
- Keep the game visually readable at 720p and on a small screen. Do not add heavy modern post-processing, ray tracing, blur, or effects that obscure the retro art.

Do not create replacement textures just to say that textures were added. Use the real licensed WAD assets first. Only create extra art if there is an actual missing asset and its license is clear.

### 3.4 Audio

- Ship the licensed music and sound effects included in the default Freedoom WAD(s).
- Make sound effects, music, volume, and mute settings work.
- Ensure audio initializes correctly on Windows and does not crash when no output device is present.
- Avoid downloading music or sound at runtime.
- Include all external runtime libraries required by the selected audio backend.

### 3.5 Controls

The game must be playable with a keyboard alone. Mouse input may be supported, but it must never be mandatory.

Provide and test at least these controls:
- `W` / `S`: move forward / backward.
- `A` / `D`: strafe left / right.
- Arrow keys: provide a usable classic alternative for movement/turning (configure the engine so arrow-key users are not locked out).
- `Ctrl`: fire.
- `Space`: use / open doors and activate switches.
- `Shift`: run.
- `Tab`: automap.
- `Esc`: menu.
- Number keys: weapon selection where available.
- `,` and `.` or another clearly documented binding: strafe if the chosen default layout requires it.

Keep the controls remappable through the game's settings. Make sure focus is handled correctly, keys do not remain stuck after Alt+Tab, and menu input works without a mouse.

### 3.6 Optional enhancements

Only add optional improvements that do not damage classic compatibility or the original gameplay:

- A small first-run configuration screen to choose keyboard layout, display mode, and bundled IWAD.
- A clean Windows icon and executable product metadata.
- A safe launcher that opens the actual game and reports missing files clearly.
- Optional modern resolution/fullscreen scaling while retaining the classic render style.
- Optional support for loading user-selected compatible PWAD mods, with clear warnings and no bundled unlicensed content.

Do not add online multiplayer, accounts, telemetry, ads, DRM, cloud saves, AI services, or network calls. The release must be fully offline after download.

## 4. Target hardware and performance

Target ordinary Windows 10/11 x64 PCs, including low-end laptops. The primary performance target is a dual-core Intel Celeron N4020, 4 GB RAM, Intel UHD 600-class integrated graphics, and an SSD.

- Prefer the classic software renderer and low resource usage.
- Keep idle CPU and RAM usage low.
- The default game must run smoothly at 720p display output on the target-class hardware.
- Avoid heavyweight engines such as Unreal Engine or Unity for this project.
- Do not add large runtimes, browser frameworks, Electron, or unnecessary redistributables.
- Do not require a GPU feature newer than the target hardware supports.
- Keep loading fast. Do not add a long fake loading screen.
- No network access is required after installation.
- Store configuration, saves, logs, and screenshots in a predictable user-writable folder.

## 5. Windows application and packaging requirements

The final user must receive a ready-to-run Windows x64 game, not just source code.

### Required deliverables

Build and attach all of the following when size allows:

1. **`DOOM.exe`** — the playable Windows x64 game executable. It must launch the actual Doom engine/game, not a placeholder window. If the engine requires side-by-side game data, the packaged folder/installer must place that data correctly and the README must explain the relationship.
2. **`DOOM-Windows-x64.zip`** — a portable, offline package containing `DOOM.exe`, the bundled Freedoom IWAD file(s), all required DLLs/runtime libraries, license/credits files, and a short `README.txt`. Extract and run; no installer or internet is required.
3. **`DOOM-Setup.exe`** — a normal Windows installer that installs the complete game, creates a Start Menu shortcut and optional desktop shortcut, and uninstalls cleanly. It must install all required data and runtime DLLs. The installer must not require administrator privileges unless genuinely necessary.
4. **`SHA256SUMS.txt`** — SHA-256 hashes for every release asset.

The game executable inside the portable package must be named `DOOM.exe`. Keep a clearly named upstream engine binary in the package only if needed for debugging or license compliance; normal users should launch `DOOM.exe`.

The standalone `DOOM.exe` release asset may be attached for convenience, but state clearly that the complete game data is supplied in the portable ZIP/installer and that the executable alone is not the complete game when an external WAD is required.

### Hard size limit

This is a strict project requirement:

- No single release asset may be 100,000,000 bytes or larger.
- Prefer the complete portable ZIP and installer to be below 90,000,000 bytes each.
- Check the actual byte size of every artifact after packaging, not an estimate.
- Do not upload a file that exceeds the limit.
- Do not split a required game into confusing multi-part archives unless absolutely unavoidable. Prefer compression, excluding debug symbols, removing unused assets, and shipping only necessary runtime libraries.
- Do not remove essential textures, maps, music, sounds, or game data just to shrink the build. Optimize packaging first.
- If optional Freedoom Phase 2 content causes the package to exceed the limit, include Phase 1 as the default complete playable game and provide Phase 2 as a separate optional download, with both files independently below the size cap.
- Keep source code in the repository; do not bundle build caches, object files, PDB debug symbols, temporary downloads, or test captures in the release package.

### Offline correctness

After extracting the ZIP or installing the game:
- Disconnect the PC from the internet.
- Launch `DOOM.exe`.
- Start a campaign and play a level.
- Confirm textures, enemy animations, music, sound effects, controls, HUD, and map all work.
- Confirm save/load works.
- Confirm no missing-file or network warning appears.

## 6. Repository structure and maintainability

Create a clean, documented project structure. Adapt it to the chosen source layout, but include equivalents of:

```text
DOOM/
  README.md
  MASTER_BUILD_PROMPT.md
  THIRD_PARTY_NOTICES.md
  LICENSES/
    chocolate-doom-GPL-2.0.txt
    freedoom-BSD-3-Clause.txt
  third_party/
    chocolate-doom/             # pinned source, or a retrievable pinned submodule
  game-data/
    README.md                   # explain the pinned Freedoom data source
  packaging/
    windows/
      installer.iss             # or equivalent reproducible installer config
  scripts/
    build-windows.ps1
    package-windows.ps1
    verify-release.ps1
  tests/
    smoke-test.ps1
  .github/
    workflows/
      windows-release.yml
```

Do not commit compiled build folders, temporary caches, or huge transient files. Keep the WAD distribution strategy reproducible and documented. If WAD files are fetched during CI, pin the exact upstream release/tag and verify checksums before packaging. The workflow must fail when a hash does not match.

The README must include:
- What the game is.
- Screenshots or a short GIF captured from the actual running game (not mock-ups), once available.
- Features and campaign/data included.
- Windows requirements.
- Download/install/run instructions.
- Keyboard controls.
- Save/configuration location.
- How to select a legally owned original IWAD.
- How to load compatible mods, if supported.
- License and asset attribution.
- How developers can reproduce the build.

## 7. Reproducible Windows build and GitHub Actions release

Implement a real Windows x64 build workflow under `.github/workflows/windows-release.yml`.

It must:
- Run on `windows-latest` (or a documented Windows runner that is compatible with the build).
- Support manual `workflow_dispatch`.
- Build on a version tag such as `v1.0.0`.
- Fetch the pinned engine source and pinned Freedoom data (or build them from pinned source).
- Install/build only necessary dependencies.
- Compile the Release x64 executable.
- Bundle every required runtime DLL.
- Build the portable ZIP and installer.
- Run automated tests and size checks before publishing.
- Generate SHA-256 checksums.
- Upload artifacts for inspection on every successful workflow run.
- On a version tag, create/update a GitHub Release and attach `DOOM.exe`, `DOOM-Windows-x64.zip`, `DOOM-Setup.exe`, and `SHA256SUMS.txt` as applicable.
- Give the release notes clear install/run instructions and list the bundled game-data source and licenses.
- Set the minimum required `contents: write` permissions for release publishing; do not ask for personal access tokens or hard-code secrets.
- Use maintained, pinned GitHub Actions versions where practical.
- Avoid a release workflow that silently succeeds while skipping the build or publishing empty artifacts.

Do not invent a release URL or claim that an asset was uploaded just because the workflow file exists. Inspect the actual Actions run, confirm all build/package/test steps passed, inspect the published Release page, and confirm every attached asset exists and is below the byte limit.

Create a real first release (for example `v1.0.0`) after the build is ready and tests pass. If Actions cannot publish due to repository permissions or unavailable tooling, leave the workflow ready, provide the exact manual steps, and report that publishing is blocked rather than pretending it happened.

## 8. Testing and QA — mandatory before release

A successful compile is not enough. Validate the game as a game.

### Build tests
- Clean x64 Release build from a fresh checkout.
- Confirm `DOOM.exe` exists and is a valid Windows x64 PE executable.
- Confirm all required DLLs and game-data files are packaged.
- Confirm the package contains no developer machine absolute paths.
- Confirm the installer builds and installs/uninstalls.
- Confirm all release assets are strictly below 100,000,000 bytes.
- Generate and verify SHA-256 hashes.

### Game smoke tests
- Launch the game from the portable ZIP in a clean folder.
- Launch from the installed Start Menu shortcut.
- Verify title/menu appears and keyboard input works.
- Start the first campaign and load a real first map.
- Verify the player can move, turn, strafe, fire, open a door, pick up an item, damage/kill an enemy, and reach a level exit.
- Verify enemy sprites animate and attack; weapon sprites animate and fire.
- Verify HUD values update when health/ammo/armor change.
- Verify music and sound effects play.
- Verify automap, pause/menu, save/load, and quit.
- Verify the game can run without internet.
- Verify paths work when the installation folder contains spaces and when installed under a non-admin user account.
- Verify no missing DLL/WAD error on a clean Windows environment.

Use real automated checks wherever practical. For parts that cannot be automated because they require visual interaction, run the game on a Windows GUI runner or use a reliable manual QA checklist and record what was actually tested. Do not report a manual test as passed unless it was performed.

### Bug-fixing rule

If anything fails:
1. Read the full error/log.
2. Identify the root cause.
3. Fix the actual source/config/package problem.
4. Rebuild.
5. Rerun the failed test plus relevant regression tests.
6. Only then proceed to release.

Do not hide errors by disabling tests, swallowing exceptions, or marking failing steps as successful. Do not replace a failing game with a screenshot or demo.

## 9. Release and handoff requirements

Before finishing:
- Push all source, build scripts, workflows, license notices, and documentation to `siddop422/DOOM`.
- Confirm the default branch contains the finished implementation.
- Confirm the release tag points to the tested commit.
- Confirm the GitHub Release exists and is not a draft.
- Confirm the actual downloadable Windows assets are attached.
- Confirm the complete portable ZIP and installer are below the hard size ceiling.
- Confirm the included game data is discoverable and the game launches offline.
- Provide the exact GitHub Release URL and direct links to the Windows ZIP and installer.
- Tell me which campaign/data pack is included and list the default controls.
- State the actual build/test results and any limitation honestly.

**Definition of done:** I can open the GitHub Release, download the Windows installer or portable ZIP, install/extract it, double-click `DOOM.exe`, reach the classic Doom title screen, start a real campaign, and play it offline with working maps, textures, weapons, animated monsters, music, sound effects, HUD, menus, save/load, and keyboard controls. The release files are below 100 MB each.

Do the implementation now. Do not end with another plan.