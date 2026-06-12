param(
    [string]$IsccPath = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
)

$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$issFile = Join-Path $scriptDir "APCopterAnalyzer.iss"

if (-not (Test-Path $issFile)) {
    throw "Installer script not found: $issFile"
}

if (-not (Test-Path $IsccPath)) {
    throw "Inno Setup compiler not found: $IsccPath"
}

Push-Location $scriptDir
& $IsccPath $issFile
Pop-Location
