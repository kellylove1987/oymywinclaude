#Requires -Version 5.1

<#
.SYNOPSIS
    Check TypeScript LSP binary status
#>

[CmdletBinding()]
param()

$nodeDir = "D:\DevEnvs\node"
$binary  = Join-Path $nodeDir "typescript-language-server.exe"
$cliMjs  = Join-Path $nodeDir "node_modules\typescript-language-server\lib\cli.mjs"

if ((Test-Path $binary) -and (Test-Path $cliMjs)) {
    Write-Host "[OK] typescript-language-server: $binary" -ForegroundColor Green
}
else {
    Write-Host "[WARN] typescript-language-server: not found" -ForegroundColor Yellow
    if (-not (Test-Path $cliMjs)) {
        Write-Host "       Run 'just install-typescript-lsp' to install." -ForegroundColor DarkGray
    }
}
