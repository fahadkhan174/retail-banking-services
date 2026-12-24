Set-StrictMode -Version Latest

function Get-RepoRoot { Split-Path -Parent $PSScriptRoot }

# Run a native program; fail loudly on a non-zero exit code.
function Invoke-Native {
    param([Parameter(Mandatory)][string]$File, [string[]]$Arguments = @())
    & $File @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$File $($Arguments -join ' ') failed with exit code $LASTEXITCODE" }
}

# The ONLY place that knows we use Podman.
function Invoke-Compose {
    param([Parameter(Mandatory)][string[]]$Arguments)
    $file = Join-Path (Get-RepoRoot) 'docker-compose.yml'
    Invoke-Native 'podman' (@('compose', '-p', 'banking', '-f', $file) + $Arguments)
}

function Get-Mvnw { Join-Path (Get-RepoRoot) $(if ($IsWindows) { 'mvnw.cmd' } else { 'mvnw' }) }
function Invoke-Mvnw {
    param([Parameter(Mandatory)][string[]]$Arguments)
    Push-Location (Get-RepoRoot)
    try { Invoke-Native (Get-Mvnw) $Arguments } finally { Pop-Location }
}
