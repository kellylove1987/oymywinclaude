# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ohmywinclaude — Windows 开发环境一键配置工具。基于 [just](https://github.com/casey/just) 任务 runner，通过幂等 PowerShell 脚本管理开发工具的安装、更新和卸载。支持中国网络环境（直连 → gh-proxy.org 自动回退）。

## Common Commands

```bash
just                   # 列出所有命令
just install-dev       # 安装全部开发工具（不含 WSL）
just uninstall-dev     # 卸载全部开发工具
just status-dev        # 检查全部工具状态
just install-claude    # 安装 Claude Code + 所有插件 + Playwright 技能
just install-wsl       # 安装 WSL (Ubuntu 24.04)
just config-claude     # 深度合并 Claude Code 配置（从模板）
just setup-claude      # 交互式配置 API 密钥
```

justfile 中命令分 4 组：`[group('dev')]` `[group('claude')]` `[group('wsl')]` `[group('config')]`。`just --list` 按组显示。

## Architecture

### Task Runner Layer (justfile)

justfile 是入口，定义 install/uninstall/status/config 四类命令。每个命令调用 `scripts/` 下对应的 PowerShell 脚本。命令用 `[group()]` 分组，复合命令用依赖语法 `(install-git) (install-fzf) ...` 串联。

### Script Layer (scripts/)

三种脚本模式：

1. **通用安装器** `install-tool.ps1` — 用于简单 GitHub Release 工具（fzf, ripgrep, starship, psmux）。参数：`-Repo -ExeName -ArchiveName -TagPrefix -CacheDir`。justfile 直接传参调用。
2. **专用安装脚本** `install-*.ps1` — 复杂工具各有独立脚本（VS Build Tools 需要管理员提权 + 离线 layout，Python 需要版本管理，Claude Code 需要 GCS 分发）。
3. **检查/卸载脚本** `check-*.ps1` / `uninstall-*.ps1` — 与安装一一对应。

所有脚本通过 `. "$PSScriptRoot\helpers.ps1"` 加载共享函数。

### Shared Helpers (scripts/helpers.ps1)

顶层变量（dot-source 时自动生效）：
- `$script:DevSetupRoot` — 缓存根目录 `D:\DevSetup`
- `$script:VSBuildTools_*` — VS Build Tools 共享路径（LayoutDir, Bootstrapper, CacheDir, InstallPath）
- `[Console]::OutputEncoding = UTF8` — 全局编码设置

核心函数分类：
- **下载**: `Save-WithProxy`（直连+代理回退）, `Save-WithCache`（带 SHA256 校验缓存）
- **GitHub**: `Get-GitHubRelease`, `Get-LatestGitHubVersion`
- **PATH**: `Add-UserPath`, `Remove-UserPath`, `Refresh-Environment`
- **版本**: `Compare-SemanticVersion`, `Test-UpgradeRequired`, `Backup-ToolVersion`, `Restore-ToolVersion`
- **输出**: `Show-AlreadyInstalled`, `Show-Installing`, `Show-InstallComplete`, `Show-InstallSuccess`
- **配置**: `Test-ProfileEntry`, `Show-ProfileStatus`（幂等 Profile 管理）
- **Shim**: `Install-ShimExe`, `Remove-ShimExe`（为无 PATH 工具创建 shim）

### Config Layer (templates/)

`ensure-config.ps1` 从 `templates/` 部署配置文件，支持覆盖和深度合并（`-Merge`）。模板包括 starship.toml、psmux.conf、claude-settings.json、hooks。

## Key Conventions

### PowerShell Scripts
- **最低兼容**: `#Requires -Version 5.1`（Windows PowerShell 5.1）
- **幂等性**: 所有安装脚本可安全重复执行
- **参数块**: 使用 `[CmdletBinding()]` 和 `param()`
- **Profile 管理**: 通过 `profile-entry.ps1`，禁止直接操作 `$PROFILE`
- **依赖刷新**: 脚本开头调用 `Refresh-Environment` 以获取前序步骤安装的工具

### Output Format
- 标签: `[OK]` `[INFO]` `[WARN]` `[ERROR]` `[UPGRADE]`
- 颜色: Green=OK, Cyan=INFO, Yellow=WARN, Red=ERROR
- 使用 `Show-*` 辅助函数保持统一

### Installation Paths
- 便携式 CLI: `%USERPROFILE%\.local\bin`（fzf, ripgrep, starship, psmux, just）
- 开发环境: `D:\DevEnvs\`（Git, Rust, Python, Node.js, VS Build Tools）
- 下载缓存: `D:\DevSetup\` + `.sha256` 校验文件

### Download Strategy
- 直连优先，失败自动切换 `gh-proxy.org`
- GitHub API 支持 `GITHUB_TOKEN`；限速回退 `gh-proxy.com`
- SHA256 校验（优先使用 GitHub Release `assets[].digest`）

### Version Management
- `Compare-SemanticVersion` 用于版本比较
- 升级流程: backup → uninstall → install → verify → 失败回滚
- `Test-UpgradeRequired` 返回 `{Required, Reason}` 哈希表

### File Encoding (.gitattributes)
- `.sh`: LF | `.ps1/.psm1/.psd1`: CRLF | `.json/.toml/.yaml/.md`: LF

## LSP (PowerShell Editor Services)

- helpers.ps1 顶层设置自动继承，无需手动调用 `Set-ConsoleUtf8`
- **编辑文件后**: 运行 `touch <file>` 刷新 LSP 缓存
- **验证索引就绪**: touch 后等 ~15 秒，`findReferences` on `Refresh-Environment` 应返回 14 个引用
- **索引完整性**: `documentSymbol` on `helpers.ps1` 应返回 100+ 符号
- 支持: `documentSymbol`, `workspaceSymbol`, `goToDefinition`, `findReferences`, `hover`
- 不支持: `prepareCallHierarchy`, `incomingCalls`, `outgoingCalls`, `goToImplementation`
- `try {}` 块内函数调用的 `goToDefinition` 可能返回空（PSES 限制），用 `findReferences` 反向验证

## Coding Guidelines

- 每个脚本独立可调用 — `install-*.ps1` / `check-*.ps1` / `uninstall-*.ps1` 独立运行
- 优先复用 helpers.ps1 中的函数，避免重复逻辑
- 新增通用工具遵循 `install-tool.ps1` 模式（Repo/Exe/Archive/Tag 参数）
- 复杂工具（VS Build Tools, WSL, Python, Node）使用专用脚本
- VS Build Tools 相关路径必须引用 helpers.ps1 中的 `$script:VSBuildTools_*` 共享常量
- 卸载脚本使用 `-Force` 标志确保非交互运行
- Claude Code 插件安装必须检查 `$LASTEXITCODE`，不得用 `*>$null` 吞掉错误输出
