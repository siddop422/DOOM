$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$RepoRoot = Split-Path -Parent $PSScriptRoot
$StageRoot = Join-Path $RepoRoot "build\stage"
$ReleaseRoot = Join-Path $RepoRoot "release"
$MaxBytes = 100000000

foreach ($name in @("DOOM.exe", "freedoom1.wad", "freedoom2.wad", "README.txt", "THIRD_PARTY_NOTICES.md", "libfluidsynth-3.dll")) {
    if (!(Test-Path (Join-Path $StageRoot $name))) { throw "Missing staged file: $name" }
}
if (!(Get-ChildItem $StageRoot -Filter "*.dll" -File)) { throw "Runtime DLLs are missing." }

foreach ($name in @("freedoom1.wad", "freedoom2.wad")) {
    $bytes = [System.IO.File]::ReadAllBytes((Join-Path $StageRoot $name))
    if ($bytes.Length -lt 12 -or [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4) -ne "IWAD") { throw "Invalid IWAD: $name" }
}

# Verify x64 PE machine type for the engine and the required FluidSynth runtime.
foreach ($name in @("DOOM.exe", "libfluidsynth-3.dll")) {
    $path = Join-Path $StageRoot $name
    $stream = [System.IO.File]::OpenRead($path)
    try {
        $reader = New-Object System.IO.BinaryReader($stream)
        $stream.Position = 0x3c
        $peOffset = $reader.ReadInt32()
        if ($peOffset -lt 0 -or $peOffset -gt ($stream.Length - 6)) { throw "Invalid PE header in $name." }
        $stream.Position = $peOffset
        if ($reader.ReadUInt32() -ne 0x00004550) { throw "$name is not a PE image." }
        if ($reader.ReadUInt16() -ne 0x8664) { throw "$name is not an x64 executable/DLL." }
    }
    finally { $stream.Dispose() }
}

foreach ($name in @("DOOM.exe", "DOOM-Windows-x64.zip", "DOOM-Setup.exe", "DOOM-engine-source.zip", "FluidSynth-source.zip")) {
    if (!(Test-Path (Join-Path $ReleaseRoot $name))) { throw "Missing release asset: $name" }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead((Join-Path $ReleaseRoot "DOOM-Windows-x64.zip"))
try {
    $entries = @($zip.Entries | ForEach-Object { $_.FullName.ToLowerInvariant() })
    foreach ($required in @("doom.exe", "freedoom1.wad", "freedoom2.wad", "readme.txt", "libfluidsynth-3.dll")) {
        if ($entries -notcontains $required) { throw "Portable ZIP is missing $required" }
    }
}
finally { $zip.Dispose() }

$assets = Get-ChildItem $ReleaseRoot -File | Where-Object { $_.Name -notin @("SHA256SUMS.txt", "RELEASE_NOTES.md") }
$hashLines = foreach ($file in ($assets | Sort-Object Name)) {
    if ($file.Length -ge $MaxBytes) { throw "$($file.Name) is $($file.Length) bytes; limit is strictly below $MaxBytes." }
    $hash = (Get-FileHash $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    "$hash  $($file.Name)"
}
Set-Content (Join-Path $ReleaseRoot "SHA256SUMS.txt") $hashLines -Encoding ASCII
if ((Get-Item (Join-Path $ReleaseRoot "SHA256SUMS.txt")).Length -ge $MaxBytes) { throw "Checksum file exceeds size limit." }

Write-Host "Verified release assets:"
Get-ChildItem $ReleaseRoot -File | ForEach-Object { Write-Host ("{0}  {1:N0} bytes" -f $_.Name, $_.Length) }
Write-Host "All release assets are below 100,000,000 bytes."
