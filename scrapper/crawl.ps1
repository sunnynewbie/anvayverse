param (
    [Parameter(Mandatory=$true, Position=0)]
    [string]$Url,

    [Parameter(Mandatory=$false, Position=1)]
    [string]$Selector
)

$PythonCandidates = @(
    "C:\Users\sunny\crawl4ai-local\.venv\Scripts\python.exe",
    "C:\Users\sunny\.venv\Scripts\python.exe",
    "C:\Users\sunny\bhajan_scapper\scrapper\venv\Scripts\python.exe"
)

$PythonExe = $null
foreach ($cand in $PythonCandidates) {
    if (Test-Path $cand) {
        $PythonExe = $cand
        break
    }
}
$ScriptPath = Join-Path $PSScriptRoot "scripts\crawl_url.py"

if (-not $PythonExe) {
    Write-Error "Crawl4AI Python interpreter not found in any candidate venv paths."
    exit 1
}

if ($Selector) {
    & $PythonExe $ScriptPath $Url $Selector
} else {
    & $PythonExe $ScriptPath $Url
}
