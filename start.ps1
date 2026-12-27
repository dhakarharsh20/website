# Starts the platform on http://127.0.0.1:8000. First run: creates the Python environment and builds the interface.
param([int]$Port = 8000, [switch]$Rebuild)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$scripts = Join-Path $root '.venv\Scripts'
$python = Join-Path $scripts 'python.exe'

if (-not (Test-Path $python)) {
    Write-Host 'Creating the Python environment...'
    python -m venv (Join-Path $root '.venv')
    if ($LASTEXITCODE) { throw 'Python 3.12 or later is required: https://www.python.org/downloads/' }
    & $python -m pip install --disable-pip-version-check -q -r (Join-Path $root 'backend\requirements-dev.txt')
    if ($LASTEXITCODE) { throw 'Installing the Python packages failed' }
}
if ($Rebuild -or -not (Test-Path (Join-Path $root 'frontend\out\index.html'))) {
    Write-Host 'Building the interface...'
    $env:PATH = "$scripts;$env:PATH"
    $env:NEXT_TELEMETRY_DISABLED = '1'
    Push-Location (Join-Path $root 'frontend')
    try {
        if (-not (Test-Path 'node_modules')) { npm ci; if ($LASTEXITCODE) { throw 'Installing the interface packages failed' } }
        npm run build
        if ($LASTEXITCODE) { throw 'Building the interface failed' }
    } finally { Pop-Location }
}
$env:PYTHONUTF8 = '1'
Write-Host "Open http://127.0.0.1:$Port  (Ctrl+C stops the platform)"
& $python -m uvicorn app.main:app --app-dir (Join-Path $root 'backend') --host 127.0.0.1 --port $Port
