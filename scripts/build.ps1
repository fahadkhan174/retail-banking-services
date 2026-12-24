Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib.ps1')
Invoke-Mvnw @('-T', '1C', 'clean', 'package', '-DskipTests')
