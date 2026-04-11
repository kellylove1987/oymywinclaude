#Requires -Version 5.1

<#
.SYNOPSIS
    Check Python LSP (Pyright) binary status
#>

[CmdletBinding()]
param()

. "$PSScriptRoot\helpers.ps1"
Refresh-Environment

$cmd = Get-Command pyright-langserver -ErrorAction SilentlyContinue
if ($cmd) {
    Write-Host "[OK] pyright-langserver: $($cmd.Source)" -ForegroundColor Green
}
else {
    Write-Host "[WARN] pyright-langserver: not found" -ForegroundColor Yellow
}
