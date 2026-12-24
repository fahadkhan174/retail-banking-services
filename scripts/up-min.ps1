Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Invoke-Compose @('--profile', 'core', 'up', '-d', '--wait')
