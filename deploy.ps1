param (
    [string]$TargetVersion = "",
    [switch]$History
)

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$DeployScript = Join-Path $ScriptDir "scripts\deploy.ps1"

if ($History) {
    & $DeployScript -History
} elseif ($TargetVersion -ne "") {
    & $DeployScript -TargetVersion $TargetVersion
} else {
    & $DeployScript
}
