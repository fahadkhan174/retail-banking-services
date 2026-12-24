param([switch]$Lite)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Invoke-Compose @('--profile', '*', 'down', '--volumes')
& (Join-Path $PSScriptRoot 'up.ps1') -Lite:$Lite
