. (Join-Path $PSScriptRoot 'lib.ps1')
$script:failed = $false

function Test-Step {
    param([string]$Name, [scriptblock]$Check, [string]$Fix)
    try   { Write-Host ("  [ OK ] {0,-22} {1}" -f $Name, (& $Check)) }
    catch {
        $script:failed = $true
        Write-Host ("  [FAIL] {0,-22} {1}" -f $Name, $_.Exception.Message) -ForegroundColor Red
        Write-Host "         fix: $Fix"
    }
}

function Get-Out {
    param([string]$File, [string[]]$Arguments)
    # Capture ALL output. Stopping the pipe early (Select-Object -First 1) skips $LASTEXITCODE.
    $out = & $File @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) { throw "$File exited with $LASTEXITCODE" }
    "$(@($out)[0])"
}

Write-Host 'Doctor:'
Test-Step 'PowerShell 7+' { if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'too old' }; "$($PSVersionTable.PSVersion)" } 'winget install Microsoft.PowerShell'
Test-Step 'Java 25' { $v = Get-Out 'java' @('-version'); if ($v -notmatch '"25') { throw "found: $v" }; $v } 'winget install EclipseAdoptium.Temurin.25.JDK'
Test-Step 'Git' { Get-Out 'git' @('--version') } 'winget install Git.Git'
Test-Step 'Node (frontend)' { Get-Out 'node' @('--version') } 'winget install OpenJS.NodeJS.LTS'
Test-Step 'Podman' { Get-Out 'podman' @('--version') } 'winget install RedHat.Podman'
Test-Step 'Podman machine up' { $null = Get-Out 'podman' @('info', '--format', '{{.Host.Arch}}'); 'running' } 'podman machine start'
Test-Step 'Compose provider' { Get-Out 'podman' @('compose', 'version') } 'winget install Docker.DockerCompose'
Test-Step 'Free RAM >= 3 GB' {
    $gb = [math]::Round((Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB, 1)
    if ($gb -lt 3) { throw "only $gb GB free" }; "$gb GB free"
} 'close browsers/IDEs, or lower memory in .wslconfig'
foreach ($port in 5432, 6379, 9092, 8080, 8081) {
    Test-Step "Port $port free" {
        if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue) { throw 'in use' }; 'free'
    } "find the owner: Get-NetTCPConnection -LocalPort $port"
}
if ($script:failed) { throw 'Doctor found problems (see above).' }
Write-Host 'All good.'
