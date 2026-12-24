param([string]$Module)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
if (-not $Module) { throw 'Usage: ./dev.ps1 test-module -Module <path>, for example services/account-ledger-service' }
Invoke-Mvnw @('-pl', $Module, '-am', 'test')
