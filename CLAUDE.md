# ohmywinclaude

Windows development environment setup tool managed by `just`. Installs, manages, and uninstalls dev tools (Git, fzf, ripgrep, Rust, Python, Node.js, VS Build Tools, Claude Code, WSL, etc.) with idempotent PowerShell scripts.

## Project Structure

```
justfile              # Task runner: install/uninstall/status/config commands
justinit.ps1          # Bootstrap: installs `just` itself (China-network-friendly)
scripts/
  helpers.ps1         # Shared functions: Save-WithProxy, Save-WithCache, Get-GitHubRelease,
                      #   Add-UserPath, Test-FileHash, Backup/Restore, version management
  install-tool.ps1    # Generic GitHub Release installer (fzf, ripgrep, starship, psmux)
  uninstall-tool.ps1  # Generic uninstaller (removes exe from ~/.local/bin + PATH)
  check-tool.ps1      # Generic status checker (version, PATH, latest release)
  profile-entry.ps1   # Add/remove lines from PS5 + PS7 $PROFILE (idempotent)
  ensure-config.ps1   # Deploy config files from templates/
  install-*.ps1       # Per-tool install scripts
  uninstall-*.ps1     # Per-tool uninstall scripts
  check-*.ps1         # Per-tool status check scripts
  Ubuntu-Init.sh      # WSL init script (runs inside Linux)
templates/
  starship.toml       # Starship prompt config
  psmux.conf          # psmux (tmux) config
  claude-settings.json # Claude Code settings template
```

## Key Conventions

### PowerShell scripts
- **Minimum compatibility**: `#Requires -Version 5.1` (Windows PowerShell 5.1)
- All install scripts **must be idempotent** — safe to run multiple times
- Shared functions live in `scripts/helpers.ps1`, loaded via `. "$PSScriptRoot\helpers.ps1"`
- Use `[CmdletBinding()]` and `param()` blocks for all scripts that accept arguments
- Profile entries managed by `profile-entry.ps1` — never manipulate `$PROFILE` directly
- Config files deployed via `ensure-config.ps1` from `templates/`

### Output format
- Use bracketed tags: `[OK]`, `[INFO]`, `[WARN]`, `[ERROR]`, `[UPGRADE]`
- Color coding: Green=OK, Cyan=INFO, Yellow=WARN, Red=ERROR
- Helper output functions: `Show-AlreadyInstalled`, `Show-Installing`, `Show-InstallComplete`, `Show-InstallSuccess`

### Installation paths
- Portable CLI tools: `%USERPROFILE%\.local\bin` (fzf, ripgrep, starship, psmux, just)
- Development environments: `D:\DevEnvs\` (Git, Rust, Python, Node.js/fnm, VS Build Tools)
- Download cache: `D:\DevSetup\` with `.sha256` companion files for integrity

### Download strategy
- Direct download first, then `gh-proxy.org` fallback (China network)
- GitHub API calls support `GITHUB_TOKEN` env var; rate limit falls back to `gh-proxy.com`
- SHA256 verification against GitHub release `assets[].digest` when available

### Version management
- Use `Compare-SemanticVersion` (helpers.ps1) for version comparisons
- Upgrade flow: backup -> uninstall old -> install new -> verify -> rollback on failure
- `Test-UpgradeRequired` returns `{Required, Reason}` hashtable

### File encoding & line endings (`.gitattributes`)
- Shell scripts (`.sh`): LF
- PowerShell scripts (`.ps1`, `.psm1`, `.psd1`): CRLF
- Config files (`.json`, `.toml`, `.yaml`, `.md`): LF

### LSP (PowerShell Editor Services)
- `helpers.ps1` sets `[Console]::OutputEncoding = UTF8` at top level — all dot-sourcing scripts get it automatically
- Shared helpers use auto-init pattern: settings that should always apply go at `helpers.ps1` top level, not in functions requiring manual calls
- **After editing files in-session**: LSP cache is stale until refreshed. Run `touch <file>` on modified files before relying on `findReferences` / `goToDefinition` results
- **Verify index readiness**: after touch, wait ~5 seconds, then run a known canary query (e.g. `findReferences` on `Refresh-Environment` should return 9 references). If count is wrong, index isn't ready yet
- **Index completeness**: `documentSymbol` on `helpers.ps1` should return 100+ symbols when fully indexed; fewer means still building
- Supported ops: `documentSymbol`, `workspaceSymbol`, `goToDefinition`, `findReferences`, `hover`
- Unsupported ops: `prepareCallHierarchy`, `incomingCalls`, `outgoingCalls`, `goToImplementation`

## Common Commands

```bash
just                   # List all available commands
just install-dev       # Install all development tools
just uninstall-dev     # Uninstall all development tools
just status-dev        # Check status of all tools
just install-claude    # Install Claude Code + all plugins
just status-dev        # Check what's installed and what needs updating
```

## Tool Categories

| Category | Tools |
|----------|-------|
| CLI essentials | Git, fzf, jq, ripgrep |
| Shell enhancement | PSFzf, starship, psmux |
| Languages | Rust, Python + uv, Node.js |
| Build tools | VS Build Tools (MSVC for Rust) |
| Fonts | CaskaydiaCove Nerd Font |
| LSP (Claude Code) | Pyright, typescript-language-server |
| Claude Code | CLI, Jupyter MCP, plugins |
| WSL | Ubuntu 24.04 (distro: ai-linux) |

## Coding Guidelines

- Keep scripts self-contained — each `install-*.ps1` / `check-*.ps1` / `uninstall-*.ps1` is independently callable
- Prefer existing helper functions over duplicating logic
- New generic tools should follow the `install-tool.ps1` pattern (repo/exe/archive/tag params)
- Tools with complex install logic (VS Build Tools, WSL, Python, Node) get dedicated scripts
- Use `Refresh-Environment` at script start when depending on tools installed by previous steps
- All uninstall scripts should use `-Force` flag pattern for non-interactive operation
