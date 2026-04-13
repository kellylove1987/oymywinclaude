set windows-shell := ["pwsh", "-NoLogo", "-NoProfileLoadTime", "-Command"]

scripts   := justfile_directory() / "scripts"
templates := justfile_directory() / "templates"

# Nerd Fonts patched Cascadia Code (CaskaydiaCove)
cascadia_font_url     := "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/CascadiaCode.zip"
cascadia_font_name    := "CascadiaCode"
cascadia_font_pattern := "CaskaydiaCove"

# Claude Code default API endpoint (ZhiPu)
cc_default_api := "https://open.bigmodel.cn/api/anthropic"

default:
    @just --list

# =============================================
#  install
# =============================================

[doc('Install all development tools (excludes WSL)')]
install-dev: (install-git) (install-fzf) (install-jq) (install-ripgrep) (install-psfzf) (install-pses) (install-starship) (install-psmux) (create-vsbuildtools-layout) (install-vsbuildtools) (install-rust) (install-python) (install-jupyter) (install-node) (install-font) (install-python-lsp) (install-typescript-lsp) (install-playwright) (install-claude-plugin-all)

[doc('Install Git for Windows (Portable, D:\\DevEnvs)')]
[group('dev')]
install-git:
    @& "{{scripts}}/install-git.ps1"

[doc('Install fzf')]
[group('dev')]
install-fzf:
    @& "{{scripts}}/install-tool.ps1" \
        -Repo "junegunn/fzf" \
        -ExeName "fzf.exe" \
        -ArchiveName "fzf-{version}-windows_amd64.zip" \
        -TagPrefix "v" \
        -CacheDir "fzf"

[doc('Install jq - Command-line JSON processor')]
[group('dev')]
install-jq:
    @& "{{scripts}}/install-jq.ps1"

[doc('Install ripgrep - Fast text search tool')]
[group('dev')]
install-ripgrep:
    @& "{{scripts}}/install-tool.ps1" \
        -Repo "BurntSushi/ripgrep" \
        -ExeName "rg.exe" \
        -ArchiveName "ripgrep-{version}-x86_64-pc-windows-msvc.zip" \
        -TagPrefix "" \
        -CacheDir "ripgrep"

[doc('Install PSFzf module')]
[group('dev')]
install-psfzf:
    @& "{{scripts}}/install-module.ps1" \
        -Repo "kelleyma49/PSFzf" \
        -ModuleName "PSFzf" \
        -TagPrefix "v"
    @& "{{scripts}}/profile-entry.ps1" \
        -Action add \
        -Line 'Import-Module PSFzf; Set-PsFzfOption -PSReadLineChordProvider ''Ctrl+t'' -PSReadLineChordReverseHistory ''Ctrl+r''' \
        -Comment "PSFzf fuzzy finder"

[doc('Install PowerShellEditorServices module (LSP)')]
[group('dev')]
install-pses:
    @& "{{scripts}}/install-pses.ps1"

[doc('Install starship prompt')]
[group('dev')]
install-starship:
    @& "{{scripts}}/install-tool.ps1" \
        -Repo "starship/starship" \
        -ExeName "starship.exe" \
        -ArchiveName "starship-x86_64-pc-windows-msvc.zip" \
        -TagPrefix "v" \
        -CacheDir "starship"
    @& "{{scripts}}/profile-entry.ps1" \
        -Action add \
        -Line 'Invoke-Expression (&starship init powershell)' \
        -Comment "Starship prompt"
    @& "{{scripts}}/ensure-config.ps1" \
        -Path "$env:USERPROFILE\.config\starship.toml" \
        -TemplatePath "{{templates}}/starship.toml" \
        -EditAfter $false

[doc('Install psmux terminal multiplexer')]
[group('dev')]
install-psmux:
    @& "{{scripts}}/install-tool.ps1" \
        -Repo "psmux/psmux" \
        -ExeName "psmux.exe" \
        -ArchiveName "psmux-{tag}-windows-x64.zip" \
        -TagPrefix "v" \
        -CacheDir "psmux"

[doc('Create VS Build Tools offline layout (~3-5 GB download)')]
[group('dev')]
create-vsbuildtools-layout:
    @& "{{scripts}}/create-vsbuildtools-layout.ps1"

[doc('Install VS Build Tools (Rust MSVC deps) — requires admin')]
[group('dev')]
install-vsbuildtools:
    @& "{{scripts}}/install-vsbuildtools.ps1"

[doc('Install Rust toolchain (D:\\DevEnvs)')]
[group('dev')]
install-rust version="stable":
    @& "{{scripts}}/install-rust.ps1" -Version "{{version}}"

[doc('Install Python + uv (D:\\DevEnvs)')]
[group('dev')]
install-python version="3.14.4":
    @& "{{scripts}}/install-python.ps1" \
        -PythonVersion "{{version}}"

[doc('Install Node.js (D:\\DevEnvs\\node)')]
[group('dev')]
install-node version="24.14.1":
    @& "{{scripts}}/install-node.ps1" -Version "{{version}}"

[doc('Install Playwright CLI (@playwright/cli)')]
[group('dev')]
install-playwright:
    @& "{{scripts}}/install-playwright.ps1"

[doc('Install CaskaydiaCove Nerd Font (Cascadia Code + Nerd Font icons)')]
[group('dev')]
install-font:
    @& "{{scripts}}/install-font.ps1" \
        -Url "{{cascadia_font_url}}" \
        -FontName "{{cascadia_font_name}}" \
        -FilePattern "{{cascadia_font_pattern}}"

[doc('Install Python LSP (Pyright) for Claude Code')]
[group('dev')]
install-python-lsp:
    @& "{{scripts}}/install-python-lsp.ps1"

[doc('Install TypeScript LSP for Claude Code')]
[group('dev')]
install-typescript-lsp:
    @& "{{scripts}}/install-typescript-lsp.ps1"

[doc('Install Claude Code and all plugins')]
install-claude: (install-claude-cli) (install-claude-jupyter) (install-claude-plugin-all) (install-playwright-skills)

[doc('Install Claude Code CLI (GCS distribution)')]
[group('claude')]
install-claude-cli *args:
    @& "{{scripts}}/install-claude.ps1" {{args}}

[doc('Install jupyter-core + jupyter-mcp via uv tool')]
[group('dev')]
install-jupyter:
    @& "{{scripts}}/install-jupyter.ps1"

[doc('Install Claude Code Jupyter MCP server')]
[group('claude')]
install-claude-jupyter:
    @& "{{scripts}}/install-claude-jupyter.ps1"

[doc('Install all Claude Code plugins (Python + TypeScript + PowerShell)')]
[group('claude')]
install-claude-plugin-all:
    @& "{{scripts}}/install-claude-plugin.ps1" all

[doc('Register Python LSP plugin (Pyright)')]
[group('claude')]
install-claude-plugin-python:
    @& "{{scripts}}/install-claude-plugin.ps1" python

[doc('Register TypeScript LSP plugin')]
[group('claude')]
install-claude-plugin-typescript:
    @& "{{scripts}}/install-claude-plugin.ps1" typescript

[doc('Register PowerShell LSP plugin (local-dev marketplace)')]
[group('claude')]
install-claude-plugin-powershell:
    @& "{{scripts}}/install-claude-plugin.ps1" powershell

[doc('Register Claude Code plugin by name')]
[group('claude')]
install-claude-plugin *args:
    @& "{{scripts}}/install-claude-plugin.ps1" {{args}}

[doc('Install Playwright skills for Claude Code')]
[group('claude')]
install-playwright-skills:
    @& "{{scripts}}/install-playwright-skills.ps1"

[doc('Setup Claude Code API credentials (interactive)')]
[group('claude')]
setup-claude *args:
    @echo ""
    @echo "🤖 Claude Code Configuration"
    @echo ""
    @& "{{scripts}}/set-claude-env.ps1" -Interactive {{args}}

# =============================================
#  WSL Management
# =============================================

# WSL 默认配置
wsl_base_dir := "D:/WSL"
wsl_image := "D:/WSL/ubuntu-24.04.4-wsl-amd64.wsl"
wsl_distro := "ai-linux"
wsl_user := "ray"
wsl_pass := "ubuntu"

[doc('Install default WSL environment (Ubuntu 24.04 + ai-linux)')]
[group('wsl')]
install-wsl:
    @& "{{scripts}}/install-wsl.ps1" \
        -DistroName "{{wsl_distro}}" \
        -OriginalWslFile "{{wsl_image}}" \
        -TargetDir "{{wsl_base_dir}}/{{wsl_distro}}" \
        -LinuxUser "{{wsl_user}}" \
        -LinuxPass "{{wsl_pass}}" \
        -InitScriptPath "{{scripts}}/Ubuntu-Init.sh"

# =============================================
#  uninstall
# =============================================

[doc('Uninstall all development tools (excludes WSL)')]
uninstall-dev: _pre-uninstall-check (uninstall-git) (uninstall-fzf) (uninstall-jq) (uninstall-ripgrep) (uninstall-psfzf) (uninstall-pses) (uninstall-starship) (uninstall-psmux) (uninstall-vsbuildtools) (uninstall-rust) (uninstall-python) (uninstall-jupyter) (uninstall-node) (uninstall-font) (uninstall-python-lsp) (uninstall-typescript-lsp) (uninstall-playwright) _post-uninstall-summary

[doc('Uninstall Git for Windows')]
[group('dev')]
uninstall-git:
    @& "{{scripts}}/uninstall-git.ps1"

[doc('Uninstall fzf')]
[group('dev')]
uninstall-fzf:
    @& "{{scripts}}/uninstall-tool.ps1" -ExeName "fzf.exe"

[doc('Uninstall jq')]
[group('dev')]
uninstall-jq:
    @& "{{scripts}}/uninstall-jq.ps1"

[doc('Uninstall ripgrep')]
[group('dev')]
uninstall-ripgrep:
    @& "{{scripts}}/uninstall-tool.ps1" -ExeName "rg.exe"

[doc('Uninstall PSFzf module')]
[group('dev')]
uninstall-psfzf:
    @& "{{scripts}}/profile-entry.ps1" \
        -Action remove \
        -Line 'Import-Module PSFzf; Set-PsFzfOption -PSReadLineChordProvider ''Ctrl+t'' -PSReadLineChordReverseHistory ''Ctrl+r''' \
        -Comment "PSFzf fuzzy finder"
    @& "{{scripts}}/uninstall-module.ps1" -ModuleName "PSFzf"

[doc('Uninstall PowerShellEditorServices module')]
[group('dev')]
uninstall-pses:
    @& "{{scripts}}/uninstall-module.ps1" -ModuleName "PowerShellEditorServices"

[doc('Uninstall starship prompt')]
[group('dev')]
uninstall-starship:
    @& "{{scripts}}/profile-entry.ps1" \
        -Action remove \
        -Line 'Invoke-Expression (&starship init powershell)' \
        -Comment "Starship prompt"
    @& "{{scripts}}/uninstall-tool.ps1" -ExeName "starship.exe"

[doc('Uninstall psmux')]
[group('dev')]
uninstall-psmux:
    @& "{{scripts}}/uninstall-tool.ps1" -ExeName "psmux.exe"
    @& "{{scripts}}/uninstall-tool.ps1" -ExeName "pmux.exe"
    @& "{{scripts}}/uninstall-tool.ps1" -ExeName "tmux.exe"

[doc('Uninstall VS Build Tools')]
[group('dev')]
uninstall-vsbuildtools:
    @& "{{scripts}}/uninstall-vsbuildtools.ps1" -Force

[doc('Uninstall Rust toolchain')]
[group('dev')]
uninstall-rust:
    @& "{{scripts}}/uninstall-rust.ps1"

[doc('Uninstall Python + uv')]
[group('dev')]
uninstall-python:
    @& "{{scripts}}/uninstall-python.ps1"

[doc('Uninstall fnm + Node.js')]
[group('dev')]
uninstall-node:
    @& "{{scripts}}/uninstall-node.ps1"

[doc('Uninstall Playwright CLI')]
[group('dev')]
uninstall-playwright:
    @& "{{scripts}}/uninstall-playwright.ps1" -Force

[doc('Uninstall CaskaydiaCove Nerd Font')]
[group('dev')]
uninstall-font:
    @& "{{scripts}}/uninstall-font.ps1" \
        -FontName "{{cascadia_font_name}}" \
        -FilePattern "{{cascadia_font_pattern}}"

[doc('Uninstall Python LSP (Pyright) for Claude Code')]
[group('dev')]
uninstall-python-lsp:
    @Write-Host "[INFO] To remove Python LSP support:" -ForegroundColor Cyan
    @Write-Host "  1. Uninstall pyright: pip uninstall pyright" -ForegroundColor DarkGray
    @Write-Host "  2. Remove plugin: claude plugin uninstall pyright-lsp@claude-plugins-official" -ForegroundColor DarkGray

[doc('Uninstall TypeScript LSP for Claude Code')]
[group('dev')]
uninstall-typescript-lsp:
    @& "{{scripts}}/uninstall-typescript-lsp.ps1"

[doc('Uninstall default WSL environment')]
[group('wsl')]
uninstall-wsl:
    @& "{{scripts}}/uninstall-wsl.ps1" -DistroName "{{wsl_distro}}" -TargetDir "{{wsl_base_dir}}/{{wsl_distro}}" -RemoveBackup

[doc('Uninstall Claude Code and all plugins')]
uninstall-claude: (uninstall-claude-cli) (uninstall-claude-jupyter) (uninstall-claude-plugin-all) (uninstall-playwright-skills)

[doc('Uninstall Claude Code CLI and configuration')]
[group('claude')]
uninstall-claude-cli:
    @& "{{scripts}}/uninstall-claude.ps1"

[doc('Uninstall jupyter-core via uv tool')]
[group('dev')]
uninstall-jupyter:
    @& "{{scripts}}/uninstall-jupyter.ps1"

[doc('Uninstall Claude Code Jupyter MCP server')]
[group('claude')]
uninstall-claude-jupyter:
    @claude mcp remove jupyter --scope user

[doc('Uninstall all Claude Code plugins')]
[group('claude')]
uninstall-claude-plugin-all:
    @& "{{scripts}}/uninstall-claude-plugin.ps1" all

[doc('Unregister Python LSP plugin')]
[group('claude')]
uninstall-claude-plugin-python:
    @& "{{scripts}}/uninstall-claude-plugin.ps1" python

[doc('Unregister TypeScript LSP plugin')]
[group('claude')]
uninstall-claude-plugin-typescript:
    @& "{{scripts}}/uninstall-claude-plugin.ps1" typescript

[doc('Unregister PowerShell LSP plugin + local-dev marketplace')]
[group('claude')]
uninstall-claude-plugin-powershell:
    @& "{{scripts}}/uninstall-claude-plugin.ps1" powershell

[doc('Unregister Claude Code plugin by name')]
[group('claude')]
uninstall-claude-plugin *args:
    @& "{{scripts}}/uninstall-claude-plugin.ps1" {{args}}

[doc('Uninstall Playwright skills from Claude Code')]
[group('claude')]
uninstall-playwright-skills:
    @& "{{scripts}}/uninstall-playwright-skills.ps1" -Force

# =============================================
#  status
# =============================================

[doc('Show status of all development tools (excludes WSL)')]
status-dev: (status-git) (status-fzf) (status-jq) (status-ripgrep) (status-psfzf) (status-pses) (status-starship) (status-psmux) (status-vsbuildtools) (status-rust) (status-python) (status-jupyter) (status-node) (status-font) (status-python-lsp) (status-typescript-lsp) (status-playwright)

[doc('Show Git status')]
[group('dev')]
status-git:
    @& "{{scripts}}/check-git.ps1"

[doc('Show fzf status')]
[group('dev')]
status-fzf:
    @& "{{scripts}}/check-tool.ps1" \
        -Repo "junegunn/fzf" \
        -ExeName "fzf.exe" \
        -TagPrefix "v"

[doc('Show jq status')]
[group('dev')]
status-jq:
    @& "{{scripts}}/check-jq.ps1"

[doc('Show ripgrep status')]
[group('dev')]
status-ripgrep:
    @& "{{scripts}}/check-ripgrep.ps1"

[doc('Show PSFzf status')]
[group('dev')]
status-psfzf:
    @& "{{scripts}}/check-module.ps1" -ModuleName "PSFzf"

[doc('Show PowerShellEditorServices status')]
[group('dev')]
status-pses:
    @& "{{scripts}}/check-module.ps1" -ModuleName "PowerShellEditorServices"

[doc('Show starship status')]
[group('dev')]
status-starship:
    @& "{{scripts}}/check-tool.ps1" \
        -Repo "starship/starship" \
        -ExeName "starship.exe" \
        -TagPrefix "v" \
        -ProfileLine "Invoke-Expression (&starship init powershell)" \
        -ProfileLabel "Starship prompt"

[doc('Show psmux status')]
[group('dev')]
status-psmux:
    @& "{{scripts}}/check-tool.ps1" \
        -Repo "psmux/psmux" \
        -ExeName "psmux.exe" \
        -TagPrefix "v"

[doc('Show VS Build Tools layout status')]
[group('dev')]
status-vsbuildtools-layout:
    @& "{{scripts}}/check-vsbuildtools-layout.ps1"

[doc('Show VS Build Tools status')]
[group('dev')]
status-vsbuildtools:
    @& "{{scripts}}/check-vsbuildtools.ps1"

[doc('Show Rust status')]
[group('dev')]
status-rust:
    @& "{{scripts}}/check-rust.ps1"

[doc('Show Python + uv status')]
[group('dev')]
status-python:
    @& "{{scripts}}/check-python.ps1"

[doc('Show fnm + Node.js status')]
[group('dev')]
status-node:
    @& "{{scripts}}/check-node.ps1"

[doc('Show font status')]
[group('dev')]
status-font:
    @& "{{scripts}}/check-font.ps1" \
        -FontName "{{cascadia_font_name}}" \
        -FilePattern "{{cascadia_font_pattern}}"

[doc('Show Python LSP (Pyright) status')]
[group('dev')]
status-python-lsp:
    @& "{{scripts}}/check-python-lsp.ps1"

[doc('Show TypeScript LSP status')]
[group('dev')]
status-typescript-lsp:
    @& "{{scripts}}/check-typescript-lsp.ps1"

[doc('Show Playwright CLI status')]
[group('dev')]
status-playwright:
    @& "{{scripts}}/check-playwright.ps1"

[doc('Show WSL status')]
[group('wsl')]
status-wsl:
    @& "{{scripts}}/check-wsl.ps1" -DistroName "{{wsl_distro}}" -ExpectedUser "{{wsl_user}}"

[doc('Show jupyter-core status')]
[group('dev')]
status-jupyter:
    @& "{{scripts}}/check-jupyter.ps1"

[doc('Show Claude Code status')]
status-claude: (status-claude-cli) (status-claude-jupyter) (status-playwright-skills)

[doc('Show Claude Code CLI status')]
[group('claude')]
status-claude-cli:
    @& "{{scripts}}/check-claude.ps1"

[doc('Show Claude Code Jupyter MCP status')]
[group('claude')]
status-claude-jupyter:
    @& "{{scripts}}/check-claude-jupyter.ps1"

[doc('Show Playwright skills status')]
[group('claude')]
status-playwright-skills:
    @& "{{scripts}}/check-playwright-skills.ps1"

[doc('Show all Claude Code plugins status')]
[group('claude')]
status-claude-plugin-all:
    @& "{{scripts}}/check-claude-plugin.ps1" all

[doc('Show Claude Code plugin status')]
[group('claude')]
status-claude-plugin *args:
    @& "{{scripts}}/check-claude-plugin.ps1" {{args}}

[doc('Show Python LSP plugin status')]
[group('claude')]
status-claude-plugin-python:
    @& "{{scripts}}/check-claude-plugin.ps1" python

[doc('Show TypeScript LSP plugin status')]
[group('claude')]
status-claude-plugin-typescript:
    @& "{{scripts}}/check-claude-plugin.ps1" typescript

[doc('Show PowerShell LSP plugin status')]
[group('claude')]
status-claude-plugin-powershell:
    @& "{{scripts}}/check-claude-plugin.ps1" powershell

# =============================================
#  config
# =============================================

[doc('Reset starship config (force overwrite from template)')]
[group('config')]
config-starship:
    @& "{{scripts}}/ensure-config.ps1" \
        -Path "$env:USERPROFILE\.config\starship.toml" \
        -TemplatePath "{{templates}}/starship.toml"

[doc('Reset psmux config (force overwrite from template)')]
[group('config')]
config-psmux:
    @& "{{scripts}}/ensure-config.ps1" \
        -Path "$env:USERPROFILE\.config\psmux\psmux.conf" \
        -TemplatePath "{{templates}}/psmux.conf"

[doc('Add convenience aliases to PS5 + PS7 profiles (jy = jupyter lab)')]
[group('config')]
config-alias:
    @& "{{scripts}}/profile-entry.ps1" \
        -Action add \
        -BlockName "aliases" \
        -Line 'function jy { jupyter lab --port 8888 --IdentityProvider.token jupyter --ip 127.0.0.1 }' \
        -Comment "alias: jy -> jupyter lab"
    @Write-Host ""
    @Write-Host "[INFO] Restart PowerShell or run: . `$PROFILE" -ForegroundColor Cyan

[doc('Deploy Claude Code config (deep merge from template) and hooks')]
[group('config')]
config-claude:
    @& "{{scripts}}/ensure-config.ps1" \
        -Path "$env:USERPROFILE\.claude\settings.json" \
        -TemplatePath "{{templates}}/claude-settings.json" \
        -Merge
    @& "{{scripts}}/ensure-config.ps1" \
        -Path "$env:USERPROFILE\.claude\hooks\fix-bash-encoding.py" \
        -TemplatePath "{{templates}}/hooks\fix-bash-encoding.py" \
        -EditAfter:$false

# =============================================
#  Pre/Post uninstall (private)
# =============================================

[private]
_pre-uninstall-check:
    @Write-Host ""
    @Write-Host "=============================================" -ForegroundColor Yellow
    @Write-Host "  IMPORTANT: Close all other PowerShell"       -ForegroundColor Yellow
    @Write-Host "  windows before proceeding, or DLL files"     -ForegroundColor Yellow
    @Write-Host "  may be locked and uninstall will fail."      -ForegroundColor Yellow
    @Write-Host ""                                              -ForegroundColor Yellow
    @Write-Host "  If locked, run from cmd.exe instead:"        -ForegroundColor Yellow
    @Write-Host "    cmd /c ""just uninstall"""                 -ForegroundColor Cyan
    @Write-Host "=============================================" -ForegroundColor Yellow
    @Write-Host ""
    @$answer = Read-Host "Continue? (yes/no)"; if ($answer -ne 'yes') { Write-Host "Aborted." -ForegroundColor Red; exit 1 }

[private]
_post-uninstall-summary:
    @Write-Host ""
    @Write-Host "=============================================" -ForegroundColor Green
    @Write-Host "  Uninstall complete." -ForegroundColor Green
    @Write-Host "  If any [WARN] appeared above, close all" -ForegroundColor Yellow
    @Write-Host "  PowerShell windows and manually delete" -ForegroundColor Yellow
    @Write-Host "  the listed paths." -ForegroundColor Yellow
    @Write-Host "=============================================" -ForegroundColor Green