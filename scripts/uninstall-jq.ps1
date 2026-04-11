#Requires -Version 5.1

<#
.SYNOPSIS
    Uninstall jq - Command-line JSON processor
#>

[CmdletBinding()]
param()

$binDir  = "$env:USERPROFILE\.local\bin"
$exePath = "$binDir\jq.exe"

if (Test-Path $exePath) {
    try {
        Remove-Item $exePath -Force -ErrorAction Stop
        Write-Host "[OK] Removed: $exePath" -ForegroundColor Green
    }
    catch {
        $hresult = $_.Exception.HResult
        # 0x80070020 = ERROR_SHARING_VIOLATION (file locked by another process)
        if ($hresult -eq -2147024864) {
            Write-Host "[WARN] jq.exe is locked (in use by another process)." -ForegroundColor Yellow
            Write-Host "       Close all terminals/sessions, then manually delete:" -ForegroundColor Yellow
            Write-Host "       $exePath" -ForegroundColor White
            Write-Host "       Or run: cmd /c del `"$exePath`"" -ForegroundColor Cyan
        }
        else {
            Write-Host "[WARN] Could not remove jq.exe : $_" -ForegroundColor Yellow
            Write-Host "       Manually delete: $exePath" -ForegroundColor White
        }
    }
}
else {
    Write-Host "[SKIP] $exePath does not exist" -ForegroundColor DarkGray
}

Write-Host "[OK] jq uninstalled" -ForegroundColor Green
Write-Host "     ~/.local/bin and PATH preserved (other tools may use them)" -ForegroundColor DarkGray
