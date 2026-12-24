# The ONE entry point. This file must parse on Windows PowerShell 5.1:
# no &&, ?:, ?? here. Real work lives in scripts/.
if ($PSVersionTable.PSVersion.Major -lt 7) {
    $pwsh = Get-Command pwsh -ErrorAction SilentlyContinue
    if ($pwsh) { & $pwsh.Source -NoProfile -File $PSCommandPath @args; exit $LASTEXITCODE }
    Write-Host 'PowerShell 7 is required. Install: winget install Microsoft.PowerShell'
    exit 1
}
& (Join-Path $PSScriptRoot 'scripts/main.ps1') @args
exit $LASTEXITCODE
