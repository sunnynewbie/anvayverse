param (
    [Parameter(Mandatory=$true, Position=0)]
    [string]$Url,

    [Parameter(Mandatory=$false, Position=1)]
    [string]$Selector
)

$PythonExe = "C:\Users\sunny\crawl4ai-local\.venv\Scripts\python.exe"
$ScriptPath = Join-Path $PSScriptRoot "scripts\crawl_url.py"

if (-not (Test-Path $PythonExe)) {
    Write-Error "Crawl4AI Python interpreter not found at $PythonExe"
    exit 1
}

if ($Selector) {
    & $PythonExe $ScriptPath $Url $Selector
} else {
    & $PythonExe $ScriptPath $Url
}
