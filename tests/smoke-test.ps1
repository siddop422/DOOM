$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$RepoRoot = Split-Path -Parent $PSScriptRoot
$StageRoot = Join-Path $RepoRoot "build\stage"
$Exe = Join-Path $StageRoot "DOOM.exe"

foreach ($name in @("DOOM.exe", "freedoom1.wad", "freedoom2.wad", "README.txt", "libfluidsynth-3.dll")) {
    if (!(Test-Path (Join-Path $StageRoot $name))) { throw "Missing game/runtime file: $name" }
}

# Launch a real campaign in windowed, silent mode. The hosted runner is non-interactive;
# startup confirms Windows can resolve the engine's runtime DLL imports, then the process
# is always stopped. A separate manual desktop test is still required for visual QA.
$process = Start-Process -FilePath $Exe -WorkingDirectory $StageRoot -ArgumentList @("-iwad", "freedoom1.wad", "-window", "-nosound", "-nomusic") -PassThru
try {
    Start-Sleep -Seconds 4
    $process.Refresh()
    if ($process.HasExited -and $process.ExitCode -ne 0) {
        throw "DOOM.exe exited during startup with code $($process.ExitCode)."
    }
    if ($process.HasExited) {
        Write-Host "DOOM.exe started and exited cleanly."
    }
    else {
        Write-Host "DOOM.exe and its imported runtime DLLs loaded successfully."
    }
}
finally {
    $process.Refresh()
    if (!$process.HasExited) {
        Stop-Process -Id $process.Id -Force
        Write-Host "Stopped smoke-test game process."
    }
}
Write-Host "Engine/runtime startup smoke test passed. This does not replace interactive visual/gameplay QA."
