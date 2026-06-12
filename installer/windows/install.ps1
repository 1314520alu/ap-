param(
    [string]$InstallDir = "$env:LOCALAPPDATA\APCopterAnalyzer",
    [switch]$SkipDependencyInstall
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$rootDir = Split-Path -Parent (Split-Path -Parent $scriptDir)
$backendSource = Join-Path $rootDir "backend"
$runtimeDir = Join-Path $InstallDir "runtime"
$appDir = Join-Path $InstallDir "app"
$scriptsDir = Join-Path $InstallDir "scripts"
$logsDir = Join-Path $InstallDir "logs"
$dataDir = Join-Path $InstallDir "data"
$desktopShortcut = Join-Path ([Environment]::GetFolderPath("Desktop")) "AP Copter Analyzer.lnk"
$startMenuDir = Join-Path ([Environment]::GetFolderPath("Programs")) "AP Copter Analyzer"
$startMenuShortcut = Join-Path $startMenuDir "AP Copter Analyzer.lnk"
$pythonExe = Join-Path $env:LOCALAPPDATA "Programs\Python\Python311\python.exe"

function Ensure-Python {
    if (Test-Path $pythonExe) {
        return
    }

    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        throw "Python runtime not found and winget is unavailable."
    }

    winget install --id Python.Python.3.11 -e --accept-package-agreements --accept-source-agreements
    if (-not (Test-Path $pythonExe)) {
        throw "Python installation did not produce the expected runtime at $pythonExe"
    }
}

New-Item -ItemType Directory -Force -Path $InstallDir, $runtimeDir, $appDir, $scriptsDir, $logsDir, $dataDir | Out-Null
Copy-Item -Recurse -Force $backendSource (Join-Path $appDir "backend")
Copy-Item -Force (Join-Path $scriptDir "launch.bat") (Join-Path $scriptsDir "launch.bat")
Copy-Item -Force (Join-Path $scriptDir "launch.ps1") (Join-Path $scriptsDir "launch.ps1")

Ensure-Python

if (-not $SkipDependencyInstall) {
    Push-Location (Join-Path $appDir "backend")
    & $pythonExe -m pip install -e ".[dev]"
    Pop-Location
}

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($desktopShortcut)
$shortcut.TargetPath = (Join-Path $scriptsDir "launch.bat")
$shortcut.WorkingDirectory = $scriptsDir
$shortcut.IconLocation = $pythonExe
$shortcut.Save()

New-Item -ItemType Directory -Force -Path $startMenuDir | Out-Null
$startShortcut = $shell.CreateShortcut($startMenuShortcut)
$startShortcut.TargetPath = (Join-Path $scriptsDir "launch.bat")
$startShortcut.WorkingDirectory = $scriptsDir
$startShortcut.IconLocation = $pythonExe
$startShortcut.Save()

Write-Host "Installed to $InstallDir"
