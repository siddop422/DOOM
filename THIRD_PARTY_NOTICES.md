# Third-party notices

This repository distributes an unofficial Windows package assembled from the following pinned upstream projects.

## Chocolate Doom 3.1.1

- Project: https://github.com/chocolate-doom/chocolate-doom
- Release: https://github.com/chocolate-doom/chocolate-doom/releases/tag/chocolate-doom-3.1.1
- Windows x64 binary: `chocolate-doom-3.1.1-win64.zip`
- SHA-256 of upstream Windows ZIP: `58c34c61ae954493fce5ff01fd553898240a0de25658aa97b43ac9510c49581f`
- Source tag commit: `410d96855b5df5410ff591a90efeafa889119224`
- License: GNU GPL version 2. The full license is included in `LICENSES/GPL-2.0.txt`; the corresponding source archive is attached to Releases.

The upstream executable is renamed to `DOOM.exe` for the packaged game. No engine source modifications are made by this packaging step.

## Freedoom 0.13.0

- Project: https://github.com/freedoom/freedoom
- Release: https://github.com/freedoom/freedoom/releases/tag/v0.13.0
- Asset archive: `freedoom-0.13.0.zip` (official release asset, 24,143,781 bytes)
- Source tag commit: `8cecc3642861dfb71839984c886d5576fa120d49`
- License: modified BSD 3-clause license. The full license and credits are included in `LICENSES/Freedoom-BSD-3-Clause.txt`.

The package includes the official Phase 1 and Phase 2 IWAD files from this release.

## FluidSynth 2.6.3 Windows x64 runtime

- Project: https://github.com/FluidSynth/fluidsynth
- Release: https://github.com/FluidSynth/fluidsynth/releases/tag/v2.6.3
- Runtime archive: `fluidsynth-v2.6.3-win10-x64-cpp11.zip` (2,732,393 bytes)
- SHA-256: `5522023a247de0e7d27c7678733d5abe7a591ef3b5fa400a520b8b50e0ae3791`
- Pinned source commit: `cd8b576ae6d33b805378356e5b33ec9f9c5b2e1b`
- License: GNU LGPL version 2.1 or later. The full license is included as `LICENSES/FluidSynth-LGPL-2.1.txt`; the matching upstream source archive is attached to Releases.

The portable package includes the unmodified official x64 FluidSynth runtime DLLs and dependent runtime DLLs. Where the upstream runtime binary uses the newer `fluidsynth-3.dll` basename, the same DLL is additionally copied as `libfluidsynth-3.dll` for compatibility with the SDL_mixer binary's imported name. This is a filename compatibility copy, not a modified library.

## Other runtime libraries

The official Chocolate Doom and FluidSynth Windows binary archives may contain additional runtime DLLs. These are redistributed unmodified from their respective official binary releases. Source archives and license notices for Chocolate Doom and FluidSynth are attached/included; other dependency license notices are retained in upstream distributions where supplied.

## Trademarks and relationship

DOOM is a trademark of its respective owner. This is an unofficial community packaging project. It is not affiliated with, endorsed by, or sponsored by id Software or Bethesda Softworks.
