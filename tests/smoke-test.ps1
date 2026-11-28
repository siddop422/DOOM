$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$StageRoot = Join-Path $RepoRoot "build\stage"
$Exe = Join-Path $StageRoot "DOOM.exe"
foreach ($name in @("DOOM.exe", "freedoom1.wad", "freedoom2.wad", "README.txt")) {
    if (!(Test-Path (Join-Path $StageRoot $name))) { throw "Missing game file: $name" }
}

# Process-start smoke check only; it does not replace interactive GUI playtesting.
$output = & $Exe -help 2>&1
$exitCode = $LASTEXITCODE
if ($exitCode -ne 0) { throw "DOOM.exe -help failed with exit code $exitCode. $($output -join [Environment]::NewLine)" }
Write-Host "Engine process launch/help smoke test passed. Interactive gameplay remains to be verified on a desktop."
