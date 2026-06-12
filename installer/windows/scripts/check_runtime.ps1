param(
    [string]$PythonExe = "$env:LOCALAPPDATA\Programs\Python\Python311\python.exe"
)

if (-not (Test-Path $PythonExe)) {
    throw "Python runtime not found: $PythonExe"
}

& $PythonExe --version
