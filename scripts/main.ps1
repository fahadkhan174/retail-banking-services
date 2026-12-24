param(
    [Parameter(Position = 0)][string]$Task = 'help',
    [string]$Module, [string]$Service, [string]$Topic,
    [switch]$Follow, [switch]$Lite, [int[]]$Only, [switch]$IncludeStretch
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$file = Join-Path $PSScriptRoot "$Task.ps1"
if (-not (Test-Path $file)) { Write-Host "Unknown task '$Task'. Run: ./dev.ps1 help"; exit 1 }

$taskArgs = @{}
foreach ($key in $PSBoundParameters.Keys) { if ($key -ne 'Task') { $taskArgs[$key] = $PSBoundParameters[$key] } }
try { & $file @taskArgs; exit 0 }
catch { Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red; exit 1 }
