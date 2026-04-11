#Requires -Version 5.1

<#
.SYNOPSIS
    Check Claude Code Jupyter MCP server configuration status
#>

. "$PSScriptRoot\helpers.ps1"

Write-Host "--- Checking Claude Code Jupyter MCP ---" -ForegroundColor Cyan
Write-Host ""

# ---- 1. Check Claude Code ----
$claudeCmd = Get-Command claude -ErrorAction SilentlyContinue
if (-not $claudeCmd) {
    Write-Host "[WARN] Claude Code not installed" -ForegroundColor Yellow
    Write-Host "       Run 'just install-claude-cli' to install" -ForegroundColor DarkGray
    exit 0
}

# ---- 2. Check MCP configuration ----
try {
    $env:CLAUDE_CODE_GIT_BASH_PATH = "D:\DevEnvs\Git\usr\bin\bash.exe"
    $mcpListOutput = & claude mcp list 2>&1

    if ($mcpListOutput -match "jupyter" -and $mcpListOutput -match "127\.0\.0\.1:8888") {
        Write-Host "[OK] jupyter MCP server configured (http://127.0.0.1:8888/mcp)" -ForegroundColor Green
    }
    else {
        Write-Host "[WARN] jupyter MCP server not configured" -ForegroundColor Yellow
        Write-Host "       Run 'just install-claude-jupyter' to configure" -ForegroundColor DarkGray
    }
}
catch {
    Write-Host "[WARN] Cannot check MCP configuration" -ForegroundColor Yellow
}
