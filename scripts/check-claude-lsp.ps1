#Requires -Version 5.1

<#
.SYNOPSIS
    Check Claude Code LSP plugins installation status
#>

[CmdletBinding()]
param()

. "$PSScriptRoot\helpers.ps1"

Write-Host ""
Write-Host "--- Claude Code LSP Plugins ---" -ForegroundColor Cyan
Write-Host ""

# ---- 1. Check Claude Code ----
$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if (-not $claudeCmd) {
    Write-Host "[NOT INSTALLED] Claude Code" -ForegroundColor Red
    Write-Host "     Run 'just install-claude' to install Claude Code" -ForegroundColor DarkGray
    exit 0
}

Write-Host "[OK] Claude Code installed" -ForegroundColor Green
Write-Host ""

# ---- 2. Check Python LSP (Pyright) ----
Write-Host "Python LSP (Pyright):" -ForegroundColor Cyan
Write-Host ""

$pyrightCmd = Get-Command pyright-langserver -ErrorAction SilentlyContinue
if ($pyrightCmd) {
    Write-Host "     pyright-langserver: installed" -ForegroundColor Green
    Write-Host "     Location: $($pyrightCmd.Source)" -ForegroundColor DarkGray
}
else {
    Write-Host "     pyright-langserver: NOT installed" -ForegroundColor Yellow
    Write-Host "     Run 'just install-python-lsp' to install" -ForegroundColor DarkGray
}

# Check Claude plugin
try {
    Set-ConsoleUtf8
    $env:CLAUDE_CODE_GIT_BASH_PATH = "D:\DevEnvs\Git\bin\bash.exe"
    $pluginOutput = & claude plugin list 2>&1
    if ($pluginOutput -match "pyright-lsp@claude-plugins-official") {
        if ($pluginOutput -match "pyright-lsp@claude-plugins-official[\s\S]*Status.*✓ enabled") {
            Write-Host "     pyright-lsp plugin: enabled" -ForegroundColor Green
        }
        else {
            Write-Host "     pyright-lsp plugin: installed (disabled)" -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "     pyright-lsp plugin: NOT installed" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "     pyright-lsp plugin: cannot check" -ForegroundColor DarkGray
}

Write-Host ""

# ---- 3. Check TypeScript LSP ----
Write-Host "TypeScript LSP:" -ForegroundColor Cyan
Write-Host ""

$tslsCmd = Get-Command typescript-language-server -ErrorAction SilentlyContinue
if ($tslsCmd) {
    Write-Host "     typescript-language-server: installed" -ForegroundColor Green
    Write-Host "     Location: $($tslsCmd.Source)" -ForegroundColor DarkGray
}
else {
    Write-Host "     typescript-language-server: NOT installed" -ForegroundColor Yellow
    Write-Host "     Run 'just install-typescript-lsp' to install" -ForegroundColor DarkGray
}

# Check Claude plugin
try {
    Set-ConsoleUtf8
    $env:CLAUDE_CODE_GIT_BASH_PATH = "D:\DevEnvs\Git\bin\bash.exe"
    $pluginOutput = & claude plugin list 2>&1
    if ($pluginOutput -match "typescript-lsp@claude-plugins-official") {
        if ($pluginOutput -match "typescript-lsp@claude-plugins-official[\s\S]*Status.*✓ enabled") {
            Write-Host "     typescript-lsp plugin: enabled" -ForegroundColor Green
        }
        else {
            Write-Host "     typescript-lsp plugin: installed (disabled)" -ForegroundColor Yellow
        }
    }
    else {
        Write-Host "     typescript-lsp plugin: NOT installed" -ForegroundColor Yellow
    }
}
catch {
    Write-Host "     typescript-lsp plugin: cannot check" -ForegroundColor DarkGray
}

Write-Host ""

# ---- 4. Check PowerShell LSP ----
Write-Host "PowerShell LSP:" -ForegroundColor Cyan
Write-Host ""

$pwshCmd = Get-Command pwsh -ErrorAction SilentlyContinue
if (-not $pwshCmd) {
    Write-Host "     pwsh: NOT installed" -ForegroundColor Yellow
    Write-Host "     PowerShell 7+ is required for PowerShell LSP" -ForegroundColor DarkGray
}
else {
    Write-Host "     pwsh: installed" -ForegroundColor Green

    # Check PowerShellEditorServices module
    $pesModule = $null
    try {
        $pesModule = Get-Module -ListAvailable PowerShellEditorServices -ErrorAction Stop |
            Sort-Object Version -Descending | Select-Object -First 1
    }
    catch {}

    if ($pesModule) {
        Write-Host "     PowerShellEditorServices: $($pesModule.Version)" -ForegroundColor Green
    }
    else {
        Write-Host "     PowerShellEditorServices: NOT installed" -ForegroundColor Yellow
        Write-Host "     Run 'just install-pses' to install" -ForegroundColor DarkGray
    }

    # Check Claude plugin
    try {
        Set-ConsoleUtf8
        $env:CLAUDE_CODE_GIT_BASH_PATH = "D:\DevEnvs\Git\bin\bash.exe"
        $pluginOutput = & claude plugin list 2>&1
        if ($pluginOutput -match "powershell-lsp@") {
            Write-Host "     powershell-lsp plugin: enabled" -ForegroundColor Green
        }
        else {
            Write-Host "     powershell-lsp plugin: NOT installed" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "     powershell-lsp plugin: cannot check" -ForegroundColor DarkGray
    }
}

Write-Host ""

# ---- 5. Check ENABLE_LSP_TOOL ----
Write-Host "LSP Configuration:" -ForegroundColor Cyan
Write-Host ""

$settingsFile = Join-Path $env:USERPROFILE ".claude\settings.json"
$lspEnabled = $false
if (Test-Path $settingsFile) {
    try {
        $settings = Get-Content $settingsFile -Raw | ConvertFrom-Json
        if ($settings.env.ENABLE_LSP_TOOL -eq 1) { $lspEnabled = $true }
    }
    catch {}
}

if ($lspEnabled) {
    Write-Host "     ENABLE_LSP_TOOL: enabled" -ForegroundColor Green
}
else {
    Write-Host "     ENABLE_LSP_TOOL: disabled" -ForegroundColor Yellow
    Write-Host "     Run 'just config-claude' to enable LSP support" -ForegroundColor DarkGray
}

Write-Host ""

# ---- 6. Summary ----
Write-Host "--- Quick Actions ---" -ForegroundColor Cyan
Write-Host ""
Write-Host "Install all LSPs:" -ForegroundColor DarkGray
Write-Host "     just install-claude-lsp" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Install specific LSP:" -ForegroundColor DarkGray
Write-Host "     just install-claude-lsp python" -ForegroundColor DarkGray
Write-Host "     just install-claude-lsp typescript" -ForegroundColor DarkGray
Write-Host "     just install-claude-lsp powershell" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Check status:" -ForegroundColor DarkGray
Write-Host "     just status-claude-lsp" -ForegroundColor DarkGray
Write-Host ""
