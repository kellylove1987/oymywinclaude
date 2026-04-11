#Requires -Version 5.1

<#
.SYNOPSIS
    Install Python LSP (Pyright) for Claude Code
#>

[CmdletBinding()]
param()

. "$PSScriptRoot\helpers.ps1"
Refresh-Environment

# ---- 1. Check Python/pip ----
$pipCmd = Get-Command pip -ErrorAction SilentlyContinue
if (-not $pipCmd) {
    Write-Host "[ERROR] pip not found" -ForegroundColor Red
    Write-Host "       Run 'just install-python' to install Python" -ForegroundColor DarkGray
    exit 1
}

Write-Host "[OK] Python/pip found" -ForegroundColor Green

# ---- 2. Install pyright ----
$pyrightCmd = Get-Command pyright-langserver -ErrorAction SilentlyContinue
if ($pyrightCmd) {
    Show-AlreadyInstalled -Tool "pyright-langserver"
}
else {
    Write-Host "[INFO] Installing pyright via pip..." -ForegroundColor Cyan

    try {
        & pip install pyright 2>&1 | Out-Null
        $pyrightCmd = Get-Command pyright-langserver -ErrorAction SilentlyContinue
        if ($pyrightCmd) {
            Write-Host "[OK] pyright-langserver installed" -ForegroundColor Green
        }
        else {
            Write-Host "[WARN] pyright-langserver not found in PATH" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "[ERROR] Failed to install pyright: $_" -ForegroundColor Red
        exit 1
    }
}

Write-Host "[OK] Python LSP installation completed!" -ForegroundColor Green
