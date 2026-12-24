Write-Host 'Tasks:'
Get-ChildItem -Path $PSScriptRoot -Filter '*.ps1' | Where-Object { $_.BaseName -notin 'main', 'lib' } |
    ForEach-Object { Write-Host "  $($_.BaseName)" }
