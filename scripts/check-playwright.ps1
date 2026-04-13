#Requires -Version 5.1

<#
.SYNOPSIS
    Show Playwright CLI installation status
#>

[CmdletBinding()]
param()

. "$PSScriptRoot\helpers.ps1"
Refresh-Environment

Write-Host "--- Playwright CLI ---" -ForegroundColor Cyan

$pwCmd = Get-Command playwright-cli -ErrorAction SilentlyContinue
if (-not $pwCmd) {
    Write-Host "[NOT INSTALLED]" -ForegroundColor Red
    Write-Host "  Run 'just install-playwright' to install" -ForegroundColor DarkGray
    return
}

$ver = (& playwright-cli --version 2>$null | Out-String).Trim()
Write-Host "[OK] $ver" -ForegroundColor Green
Write-Host "  Location: $($pwCmd.Source)" -ForegroundColor DarkGray
