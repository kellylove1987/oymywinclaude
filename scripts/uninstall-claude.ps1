#Requires -Version 5.1

<#
.SYNOPSIS
    Uninstall Claude Code and remove configuration files
.DESCRIPTION
    Removes Claude Code via the built-in uninstaller, cleans up configuration
    files, downloads cache, and profile alias.
#>

. "$PSScriptRoot\helpers.ps1"

$ErrorActionPreference = "Stop"

Write-Host "[INFO] Uninstalling Claude Code..." -ForegroundColor Cyan

# ---- 1. Uninstall via built-in uninstaller ----
$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if ($claudeCmd) {
    Write-Host "[INFO] Running Claude Code uninstaller..." -ForegroundColor Cyan
    try {
        & claude uninstall
        Write-Host "[OK] Claude Code uninstalled" -ForegroundColor Green
    }
    catch {
        Write-Host "[WARN] Built-in uninstaller failed: $_" -ForegroundColor Yellow
    }
}
else {
    Write-Host "[INFO] Claude Code not found, skipping uninstaller" -ForegroundColor Cyan
}

# ---- 2. Remove PowerShell profile alias ----
Write-Host "[INFO] Removing PowerShell profile alias..." -ForegroundColor Cyan
& "$PSScriptRoot/profile-entry.ps1" `
    -Action remove `
    -Line 'if (Get-Command claude.cmd -ErrorAction SilentlyContinue) { Set-Alias -Name claude -Value claude.cmd }' `
    -Comment "Claude Code alias (fnm provides .cmd not .exe)"

# ---- 3. Remove configuration files ----
Write-Host "[INFO] Removing configuration files..." -ForegroundColor Cyan

$removedFiles = @()

# settings.json (but keep other .claude contents like projects, memory, etc.)
$settingsFile = Join-Path $env:USERPROFILE ".claude\settings.json"
if (Test-Path $settingsFile) {
    try {
        Remove-Item -Path $settingsFile -Force -ErrorAction Stop
        $removedFiles += $settingsFile
        Write-Host "[OK] Removed: $settingsFile" -ForegroundColor Green
    }
    catch {
        Write-Host "[WARN] Failed to remove $settingsFile : $_" -ForegroundColor Yellow
    }
}

# .claude.json (onboarding marker)
$claudeJson = Join-Path $env:USERPROFILE ".claude.json"
if (Test-Path $claudeJson) {
    try {
        Remove-Item -Path $claudeJson -Force -ErrorAction Stop
        $removedFiles += $claudeJson
        Write-Host "[OK] Removed: $claudeJson" -ForegroundColor Green
    }
    catch {
        Write-Host "[WARN] Failed to remove $claudeJson : $_" -ForegroundColor Yellow
    }
}

# Downloads cache
$downloadDir = Join-Path $env:USERPROFILE ".claude\downloads"
if (Test-Path $downloadDir) {
    try {
        Remove-Item -Path $downloadDir -Recurse -Force -ErrorAction Stop
        Write-Host "[OK] Removed: $downloadDir" -ForegroundColor Green
    }
    catch {
        Write-Host "[WARN] Failed to remove $downloadDir : $_" -ForegroundColor Yellow
    }
}

# ---- 4. Verify ----
Write-Host ""
if ($removedFiles.Count -gt 0) {
    Write-Host "[OK] Claude Code uninstalled successfully!" -ForegroundColor Green
    Write-Host "   Removed $($removedFiles.Count) configuration file(s)" -ForegroundColor Cyan
}
else {
    Write-Host "[INFO] Claude Code uninstalled (no config files found)" -ForegroundColor Cyan
}

$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if ($claudeCmd) {
    Write-Host "[WARN] claude command still found at: $($claudeCmd.Source)" -ForegroundColor Yellow
    Write-Host "[INFO] You may need to restart your terminal" -ForegroundColor Cyan
}
