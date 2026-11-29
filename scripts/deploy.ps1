param (
    [string]$TargetVersion = "",
    [string]$Notes = "",
    [switch]$VercelOnly,
    [switch]$ForceApp,
    [switch]$History,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

# Determine root directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = Resolve-Path (Join-Path $ScriptDir "..")
if (-not (Test-Path (Join-Path $RootDir "vercel.json"))) {
    $RootDir = Resolve-Path (Join-Path $ScriptDir ".")
}

$NodeScript = Join-Path $RootDir "scripts\deploy.js"

$cmdArgs = @()

if ($History) {
    $cmdArgs += "--history"
} else {
    if ($VercelOnly) { $cmdArgs += "--vercel-only" }
    if ($ForceApp) { $cmdArgs += "--app" }
    if ($DryRun) { $cmdArgs += "--dry-run" }
    if ($TargetVersion -ne "") { $cmdArgs += @("--version", $TargetVersion) }
    if ($Notes -ne "") { $cmdArgs += @("--notes", $Notes) }
}

node $NodeScript @cmdArgs
