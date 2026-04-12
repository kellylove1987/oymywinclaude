#Requires -Version 5.1

<#
.SYNOPSIS
    Show Playwright skills installation status for Claude Code
#>

[CmdletBinding()]
param()

. "$PSScriptRoot\helpers.ps1"

$env:CLAUDE_CODE_GIT_BASH_PATH = "D:\DevEnvs\Git\bin\bash.exe"

Write-Host "--- Playwright Skills ---" -ForegroundColor Cyan

# ---- 1. Check playwright-cli ----
$pwCmd = Get-Command playwright-cli -ErrorAction SilentlyContinue
if (-not $pwCmd) {
    Write-Host "[WARN] playwright-cli: NOT installed" -ForegroundColor Yellow
    Write-Host "  Run 'just install-playwright' first" -ForegroundColor DarkGray
    return
}
Write-Host "[OK] playwright-cli: $($pwCmd.Source)" -ForegroundColor Green

# ---- 2. Check if skills are registered ----
# Try to list installed skills via claude skill list or similar
$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if ($claudeCmd) {
    Set-ConsoleUtf8
    $output = & claude skill list 2>&1
    if ($output -match "playwright") {
        Write-Host "[OK] Playwright skills: registered" -ForegroundColor Green
    }
    else {
        Write-Host "[WARN] Playwright skills: not registered" -ForegroundColor Yellow
        Write-Host "  Run 'just install-playwright-skills' to install" -ForegroundColor DarkGray
    }
}
else {
    Write-Host "[INFO] Claude CLI not found, cannot check skill status" -ForegroundColor Cyan
}
