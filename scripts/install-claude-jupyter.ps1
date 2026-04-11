#Requires -Version 5.1

<#
.SYNOPSIS
    Configure Claude Code Jupyter MCP server
#>

[CmdletBinding()]
param()

. "$PSScriptRoot\helpers.ps1"

$ErrorActionPreference = "Stop"

# ---- 1. Check Claude Code ----
$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if (-not $claudeCmd) {
    Write-Host "[ERROR] Claude Code not installed" -ForegroundColor Red
    Write-Host "       Run 'just install-claude-cli' first" -ForegroundColor DarkGray
    exit 1
}

# ---- 2. Check if MCP already configured ----
$env:CLAUDE_CODE_GIT_BASH_PATH = "D:\DevEnvs\Git\usr\bin\bash.exe"
$mcpListOutput = & claude mcp list 2>&1
if ($mcpListOutput -match "jupyter" -and $mcpListOutput -match "127\.0\.0\.1:8888") {
    Write-Host "[OK] Already configured: MCP server 'jupyter'" -ForegroundColor Green
    exit 0
}

# ---- 3. Configure MCP server ----
Write-Host "[INFO] Adding MCP server 'jupyter'..." -ForegroundColor Cyan
& claude mcp add jupyter --scope user --transport http http://127.0.0.1:8888/mcp --header "Authorization: Bearer jupyter" 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK] MCP server 'jupyter' configured" -ForegroundColor Green
}
else {
    Write-Host "[WARN] MCP configuration failed, run manually:" -ForegroundColor Yellow
    Write-Host "       claude mcp add jupyter --scope user --transport http http://127.0.0.1:8888/mcp --header `"Authorization: Bearer jupyter`"" -ForegroundColor Gray
    exit 1
}
