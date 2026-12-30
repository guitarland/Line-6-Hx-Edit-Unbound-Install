[CmdletBinding()]
param(
  [string]$Resources,
  [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$RuntimePython = Join-Path $Here 'runtime\python.exe'
$VenvPython = Join-Path $Here '.venv\Scripts\python.exe'
$Python = $null
if (Test-Path -LiteralPath $RuntimePython -PathType Leaf) {
  $Python = $RuntimePython
} elseif (Test-Path -LiteralPath $VenvPython -PathType Leaf) {
  $VenvConfig = Join-Path $Here '.venv\pyvenv.cfg'
  $VenvHome = $null
  if (Test-Path -LiteralPath $VenvConfig -PathType Leaf) {
    $homeLine = Get-Content -LiteralPath $VenvConfig | Where-Object { $_ -match '^\s*home\s*=' } | Select-Object -First 1
    if ($homeLine) { $VenvHome = ($homeLine -replace '^\s*home\s*=\s*', '').Trim() }
  }
  if ($VenvHome -and (Test-Path -LiteralPath (Join-Path $VenvHome 'python.exe') -PathType Leaf)) {
    $Python = $VenvPython
  } else {
    Write-Host 'The installed .venv is tied to a missing Python installation. Run .\setup.ps1 to rebuild it on this computer.' -ForegroundColor Yellow
    exit 1
  }
}
$Launcher = Join-Path $Here 'src\workbench_demo.py'

if ([string]::IsNullOrWhiteSpace($Python) -or -not (Test-Path -LiteralPath $Python)) {
  Write-Host 'HX Edit Unbound is not set up yet. Run .\setup.ps1 first.' -ForegroundColor Yellow
  exit 1
}

$Arguments = @($Launcher)
if ($Resources) { $Arguments += @('--resources', $Resources) }
if ($NoBrowser) { $Arguments += '--no-browser' }
& $Python @Arguments
exit $LASTEXITCODE