#Requires -Version 5.1

<#
.SYNOPSIS
    Register Claude Code LSP plugins (plugin only, no binary installation)
.DESCRIPTION
    Checks if language server binaries exist (warn only), then registers
    plugins via 'claude plugin install'. Does NOT install language servers.
#>

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("all", "python", "typescript", "powershell", "")]
    [string]$PluginType = "all"
)

. "$PSScriptRoot\helpers.ps1"

$env:CLAUDE_CODE_GIT_BASH_PATH = "D:\DevEnvs\Git\bin\bash.exe"

Write-Host ""
Write-Host "=== Register Claude Code Plugins ===" -ForegroundColor Cyan
Write-Host ""

function Test-Binary {
    param([string]$Label, [string]$Command)
    $cmd = Get-Command $Command -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Host "[OK] $Label : $($cmd.Source)" -ForegroundColor Green
        return $true
    }
    Write-Host "[WARN] $Label not found — plugin won't work without it" -ForegroundColor Yellow
    return $false
}

function Register-Plugin {
    param([string]$PluginId)
    $output = & claude plugin list 2>&1
    $escaped = [regex]::Escape($PluginId)
    if ($output -match $escaped) {
        Write-Host "[OK] $PluginId : already registered" -ForegroundColor Green
        return $true
    }
    else {
        $installOutput = & claude plugin install $PluginId 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "[OK] $PluginId : registered" -ForegroundColor Green
            return $true
        }
        else {
            Write-Host "[ERROR] $PluginId : install failed (exit code $LASTEXITCODE)" -ForegroundColor Red
            Write-Host "       Output: $installOutput" -ForegroundColor DarkGray
            return $false
        }
    }
}

# ---- Python LSP ----
if ($PluginType -eq "all" -or $PluginType -eq "python") {
    Write-Host "[INFO] Python LSP (Pyright)..." -ForegroundColor Cyan
    [void](Test-Binary "pyright-langserver" "pyright-langserver")
    Register-Plugin "pyright-lsp@claude-plugins-official"
    Write-Host ""
}

# ---- TypeScript LSP ----
if ($PluginType -eq "all" -or $PluginType -eq "typescript") {
    Write-Host "[INFO] TypeScript LSP..." -ForegroundColor Cyan
    [void](Test-Binary "typescript-language-server" "typescript-language-server")
    Register-Plugin "typescript-lsp@claude-plugins-official"
    Write-Host ""
}

# ---- PowerShell LSP ----
if ($PluginType -eq "all" -or $PluginType -eq "powershell") {
    Write-Host "[INFO] PowerShell LSP..." -ForegroundColor Cyan

    # Check PES module
    $pes = Get-Module -ListAvailable PowerShellEditorServices -ErrorAction SilentlyContinue |
        Sort-Object Version -Descending | Select-Object -First 1
    if ($pes) {
        Write-Host "[OK] PowerShellEditorServices $($pes.Version)" -ForegroundColor Green
    }
    else {
        Write-Host "[WARN] PowerShellEditorServices not found — plugin won't work" -ForegroundColor Yellow
        Write-Host "       Run 'just install-pses' to install." -ForegroundColor DarkGray
    }

    # Register local marketplace + plugin
    $marketplacePath = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\marketplace"))
    if (-not (Test-Path (Join-Path $marketplacePath ".claude-plugin\marketplace.json"))) {
        Write-Host "[ERROR] Local marketplace not found: $marketplacePath" -ForegroundColor Red
    }
    else {
        $output = & claude plugin list 2>&1
        if ($output -notmatch "powershell-lsp@local-dev") {
            & claude plugin marketplace add $marketplacePath *>$null
            Register-Plugin "powershell-lsp@local-dev"
        }
        else {
            Write-Host "[OK] powershell-lsp@local-dev : already registered" -ForegroundColor Green
        }
    }
    Write-Host ""
}

# ---- Summary ----
$plugins = switch ($PluginType) {
    "python"    { @("pyright-lsp@claude-plugins-official") }
    "typescript" { @("typescript-lsp@claude-plugins-official") }
    "powershell" { @("powershell-lsp@local-dev") }
    default     { @("pyright-lsp@claude-plugins-official", "typescript-lsp@claude-plugins-official", "powershell-lsp@local-dev") }
}
Write-Host "[INFO] Plugin status:" -ForegroundColor Cyan
$output = & claude plugin list 2>&1
foreach ($id in $plugins) {
    $short = $id -replace '@.*', ''
    if ($output -match [regex]::Escape($id)) {
        Write-Host "     $short : enabled" -ForegroundColor Green
    }
    else {
        Write-Host "     $short : NOT installed" -ForegroundColor DarkGray
    }
}
Write-Host ""
