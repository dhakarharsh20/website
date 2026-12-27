# Builds the public website and opens it on this PC only: http://127.0.0.1:8080
# -Preview also includes products that no one has approved yet. Never publish the preview.
param([int]$Port = 8080, [switch]$Preview)
$ErrorActionPreference = 'Stop'
$python = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
if (-not (Test-Path $python)) { throw 'Run start.ps1 once first.' }
$env:PYTHONUTF8 = '1'
Push-Location (Join-Path $PSScriptRoot 'backend')
try {
    $options = @('-m', 'app.cli', 'finder'); if ($Preview) { $options += '--preview' }
    $result = & $python @options
    if ($LASTEXITCODE) { throw 'The finder was not built. See the message above.' }
} finally { Pop-Location }
$folder = ($result | Out-String | ConvertFrom-Json).folder
Write-Host "Open http://127.0.0.1:$Port  (Ctrl+C stops it)"
& $python -m http.server $Port --bind 127.0.0.1 --directory $folder
