$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest
$RepoRoot = Split-Path -Parent $PSScriptRoot
$StageRoot = Join-Path $RepoRoot "build\stage"
$Exe = Join-Path $StageRoot "DOOM.exe"
foreach ($name in @("DOOM.exe", "freedoom1.wad", "freedoom2.wad", "README.txt")) {
    if (!(Test-Path (Join-Path $StageRoot $name))) { throw "Missing game file: $name" }
}

# Chocolate Doom is a Windows GUI executable. Start-Process obtains its real process exit
# code; invoking a GUI-subsystem PE directly from PowerShell can leave LASTEXITCODE unset.
$process = Start-Process -FilePath $Exe -ArgumentList @("-help") -PassThru -Wait
if ($process.ExitCode -ne 0) {
    throw "DOOM.exe -help returned exit code $($process.ExitCode)."
}
Write-Host "Chocolate Doom process/help smoke test passed."
Write-Host "Note: full interactive gameplay still needs a manual desktop test."
