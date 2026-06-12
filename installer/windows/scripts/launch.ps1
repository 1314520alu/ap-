param(
    [string]$InstallRoot = (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
)

$ErrorActionPreference = "Stop"

$backendDir = Join-Path $InstallRoot "app\backend"
$pythonExe = Join-Path $env:LOCALAPPDATA "Programs\Python\Python311\python.exe"
if (-not (Test-Path $pythonExe)) {
    $pythonExe = "python"
}
$uvicornCmd = @(
    $pythonExe,
    "-m",
    "uvicorn",
    "app.main:app",
    "--app-dir",
    $backendDir,
    "--host",
    "127.0.0.1",
    "--port",
    "8000"
)

Start-Process -FilePath $uvicornCmd[0] -ArgumentList $uvicornCmd[1..($uvicornCmd.Length - 1)] -WindowStyle Hidden
Start-Sleep -Seconds 2
Start-Process "http://127.0.0.1:8000/api/health"
