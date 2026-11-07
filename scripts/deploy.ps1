param (
    [string]$TargetVersion = "",
    [switch]$History
)

$ErrorActionPreference = "Stop"

# Determine root directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = Resolve-Path (Join-Path $ScriptDir "..")
if (-not (Test-Path (Join-Path $RootDir "vercel.json"))) {
    $RootDir = Resolve-Path (Join-Path $ScriptDir ".")
}

$NodeScript = Join-Path $RootDir "scripts\deploy.js"

if ($History) {
    node $NodeScript --history
} elseif ($TargetVersion -ne "") {
    node $NodeScript --version $TargetVersion
} else {
    node $NodeScript
}
