param([string]$Service, [switch]$Follow)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
$args = @('--profile', '*', 'logs', '--tail', '100')
if ($Follow) { $args += '-f' }
if ($Service) { $args += $Service }
Invoke-Compose $args
