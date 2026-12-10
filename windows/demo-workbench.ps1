[CmdletBinding()]
param(
  [string]$Resources,
  [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Python = Join-Path $Here 'runtime\python.exe'
if (-not (Test-Path -LiteralPath $Python)) { $Python = Join-Path $Here '.venv\Scripts\python.exe' }
$Launcher = Join-Path $Here 'src\workbench_demo.py'

if (-not (Test-Path -LiteralPath $Python)) {
  Write-Host 'HX Edit Unbound is not set up yet. Run .\setup.ps1 first.' -ForegroundColor Yellow
  exit 1
}

$Arguments = @($Launcher)
if ($Resources) { $Arguments += @('--resources', $Resources) }
if ($NoBrowser) { $Arguments += '--no-browser' }
& $Python @Arguments
exit $LASTEXITCODE