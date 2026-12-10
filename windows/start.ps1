<#
.SYNOPSIS
  Starts HX Edit Unbound for the real Floor/Helix hardware (run .\setup.ps1 once before).

.PARAMETER Demo
  Open the separate offline Workbench demo instead of HX Edit and the hardware.

.PARAMETER DryRun
  Only show the command that would start it; nothing is started.

.PARAMETER Safe
  Start the conservative Floor profile without experimental navigation hooks.

.PARAMETER FullUnbound
  Alias for the full Unbound profile (already the default).

.EXAMPLE
  .\start.ps1
.EXAMPLE
  .\start.ps1 -Demo
.EXAMPLE
  .\start.ps1 -FullUnbound
.EXAMPLE
  .\start.ps1 -Safe
.EXAMPLE
  .\start.ps1 -DryRun
#>
[CmdletBinding()]
param([switch]$Demo, [switch]$DryRun, [switch]$Safe, [switch]$FullUnbound, [switch]$Unbound)

$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
if ($Demo) {
  $DemoLauncher = Join-Path $Here 'demo-workbench.ps1'
  if ($DryRun) {
    Write-Host "Would start demo: `"$DemoLauncher`""
    exit 0
  }
  & $DemoLauncher
  exit $LASTEXITCODE
}

$Pythonw = Join-Path $Here 'runtime\pythonw.exe'
if (-not (Test-Path -LiteralPath $Pythonw)) { $Pythonw = Join-Path $Here '.venv\Scripts\pythonw.exe' }
$Launcher = Join-Path $Here 'src\start-hx-edit-nam.pyw'
if ($Safe -and ($FullUnbound -or $Unbound)) { throw 'Choose one launch profile.' }
$HardwareArguments = if ($Safe) { @('--floor-reference') } else { @('--unbound') }
$Arguments = @("`"$Launcher`"") + $HardwareArguments

if (-not (Test-Path -LiteralPath $Pythonw)) {
  Write-Host 'HX Edit Unbound is not set up yet. Run .\setup.ps1 first.' -ForegroundColor Yellow
  exit 1
}
if ($DryRun) {
  Write-Host "Would start: `"$Pythonw`" $($Arguments -join ' ')"
  exit 0
}
$open = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -in @('HX Edit', 'HX Edit NAM') }
if ($open) {
  Write-Host 'HX Edit is open. Close it, then run .\start.ps1 again.' -ForegroundColor Yellow
  exit 1
}

# Started without a console window; what it writes to its error output is kept, to show it if it stops at once.
$errors = Join-Path $env:TEMP 'hx-edit-unbound-start.txt'
$process = Start-Process -FilePath $Pythonw -ArgumentList $Arguments -WorkingDirectory $Here -PassThru `
  -RedirectStandardError $errors
Write-Host 'Starting HX Edit Unbound...'
if (-not $process.WaitForExit(8000)) {
  Write-Host 'HX Edit Unbound is starting (HX Edit opens in a moment).'
  exit 0
}
if ($process.ExitCode -eq 0) { exit 0 }
Write-Host "HX Edit Unbound stopped at once (exit code $($process.ExitCode))." -ForegroundColor Yellow
if ((Test-Path -LiteralPath $errors) -and (Get-Item -LiteralPath $errors).Length -gt 0) {
  Get-Content -LiteralPath $errors -Tail 20 | ForEach-Object { Write-Host "  $_" }
}
exit 1
