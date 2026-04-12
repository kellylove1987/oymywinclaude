#Requires -Version 5.1

<#
.SYNOPSIS
    Uninstall Playwright skills from Claude Code
#>

[CmdletBinding()]
param(
    [switch]$Force
)

if (-not $Force) {
    $answer = Read-Host "Uninstall Playwright skills from Claude Code? (yes/no)"
    if ($answer -ne 'yes') {
        Write-Host "Aborted." -ForegroundColor Yellow
        return
    }
}

# ---- 1. Check playwright-cli ----
$pwCmd = Get-Command playwright-cli -ErrorAction SilentlyContinue
if (-not $pwCmd) {
    Write-Host "[WARN] playwright-cli not found, nothing to uninstall" -ForegroundColor Yellow
    return
}

# ---- 2. Uninstall skills ----
Write-Host "[INFO] Uninstalling Playwright skills..." -ForegroundColor Cyan

try {
    & playwright-cli uninstall --skills 2>&1 | ForEach-Object { Write-Host "  $_" -ForegroundColor DarkGray }
    Write-Host "[OK] Playwright skills removed!" -ForegroundColor Green
}
catch {
    Write-Host "[WARN] Failed to uninstall Playwright skills: $_" -ForegroundColor Yellow
}
