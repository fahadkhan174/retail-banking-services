Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$bad = Get-ChildItem services, shared -Recurse -Directory |
    Where-Object { $_.FullName -match '[\\/]src[\\/]main[\\/]java[\\/]' -and $_.FullName -notmatch '[\\/]target[\\/]' } |
    Where-Object { @(Get-ChildItem $_.FullName -Filter '*.java' -File).Count -gt 0 } |
    Where-Object { -not (Test-Path (Join-Path $_.FullName 'package-info.java')) }
foreach ($d in $bad) { 'MISSING package-info.java: ' + (Resolve-Path -Relative $d.FullName) }
if ($bad) { exit 1 } else { 'ok: every package is marked' }
