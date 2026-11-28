$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$RepoRoot = Split-Path -Parent $PSScriptRoot
$StageRoot = Join-Path $RepoRoot "build\stage"
$Exe = Join-Path $StageRoot "DOOM.exe"

foreach ($name in @("DOOM.exe", "freedoom1.wad", "freedoom2.wad", "README.txt")) {
    if (!(Test-Path (Join-Path $StageRoot $name))) { throw "Missing game file: $name" }
}

# Launch a real campaign in windowed, silent mode. The GitHub runner is non-interactive,
# so this validates process startup only and intentionally terminates the window afterward.
$process = Start-Process -FilePath $Exe -WorkingDirectory $StageRoot -ArgumentList @("-iwad", "freedoom1.wad", "-window", "-nosound", "-nomusic") -PassThru
try {
    Start-Sleep -Seconds 4
    $process.Refresh()
    if ($process.HasExited) {
        if ($process.ExitCode -ne 0) { throw "DOOM.exe exited during startup with code $($process.ExitCode)." }
        Write-Host "DOOM.exe started and exited cleanly."
    }
    else {
        Write-Host "DOOM.exe remained running for the startup smoke-test window."
    }
}
finally {
    $process.Refresh()
    if (!$process.HasExited) {
        Stop-Process -Id $process.Id -Force
        Write-Host "Stopped smoke-test game process."
    }
}
Write-Host "Engine startup smoke test passed. This does not replace interactive visual/gameplay QA."
