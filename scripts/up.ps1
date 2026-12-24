param([switch]$Lite)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
$profiles = @('--profile', 'core', '--profile', 'apps')
if (-not $Lite) { $profiles += '--profile', 'obs', '--profile', 'tools' }
Invoke-Compose ($profiles + @('up', '-d', '--wait'))
