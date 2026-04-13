# OhMyWinClaude

Windows 开发环境一键配置工具。基于 [just](https://github.com/casey/just) 任务 runner，通过幂等 PowerShell 脚本管理开发工具的安装、更新和卸载。

## 功能特性

- **幂等安装** — 所有脚本可安全重复执行，已安装的工具自动跳过
- **离线缓存** — 下载文件缓存在本地，支持 SHA256 完整性校验
- **中国网络友好** — 直连失败自动切换 gh-proxy.org 镜像
- **统一输出** — `[OK]` / `[INFO]` / `[WARN]` / `[ERROR]` 彩色标签
- **版本管理** — 自动检测新版本，支持升级与失败回滚
- **模块化** — 每个工具独立脚本，可单独调用或组合执行

## 快速开始

```powershell
# 1. 安装 just（任务运行器）
.\justinit.ps1

# 2. 安装全部开发工具
just install-dev

# 3. 检查安装状态
just status-dev
```

## 前置要求

- Windows 10/11（64 位）
- PowerShell 5.1+（系统自带）
- 管理员权限（安装 VS Build Tools 时需要）

## 工具分类

| 类别 | 工具 |
|------|------|
| CLI 工具 | Git, fzf, jq, ripgrep |
| Shell 增强 | PSFzf, starship, psmux |
| 编程语言 | Rust, Python + uv, Node.js |
| 构建工具 | VS Build Tools (MSVC) |
| 字体 | CaskaydiaCove Nerd Font |
| 语言服务 | Pyright, TypeScript Language Server, PowerShell Editor Services |
| Claude Code | CLI, 插件, MCP 服务, Playwright 技能 |
| 数据科学 | jupyter-core + jupyter-mcp (via uv) |
| WSL | Ubuntu 24.04 (distro: ai-linux, 安装到 `D:\WSL`) |

## Claude Code 配置

`just install-claude` 会自动注册以下 LSP 插件和 MCP 服务：

### LSP 插件

| 插件 | 来源 | 说明 |
|------|------|------|
| `pyright-lsp@claude-plugins-official` | 官方插件市场 | Python LSP（跳转定义、引用查找、补全等） |
| `typescript-lsp@claude-plugins-official` | 官方插件市场 | TypeScript LSP（跳转定义、引用查找、补全等） |
| `powershell-lsp@local-dev` | 本地市场 (`marketplace/`) | PowerShell LSP（跳转定义、引用查找、补全等） |

### MCP 服务

| 服务 | 端点 | 说明 |
|------|------|------|
| jupyter | `http://127.0.0.1:8888/mcp` | Jupyter MCP 服务（通过 `jupyter-mcp-server` 启动） |

### Playwright 技能

通过 `playwright-cli install --skills` 注册，提供浏览器自动化能力。

## 常用命令

```bash
just                        # 列出所有可用命令
just install-dev            # 安装全部开发工具
just uninstall-dev          # 卸载全部开发工具
just status-dev             # 检查全部工具状态
just install-claude         # 安装 Claude Code + 插件 + Playwright
just install-wsl            # 安装 WSL（需先下载镜像到 D:\WSL）
just config-claude         # 从模板更新 Claude Code 配置
just setup-claude <key>     # 交互式配置 API 密钥
just status-claude          # 检查 Claude Code 完整状态
just create-vsbuildtools-layout  # 创建 VS Build Tools 离线 layout
just config-starship        # 重置 starship 提示符配置
just config-alias           # 添加便捷别名（jy = jupyter lab）
```

## 安装路径

| 用途 | 路径 |
|------|------|
| 便携式 CLI 工具 | `%USERPROFILE%\.local\bin` |
| Git | `D:\DevEnvs\Git` |
| Rust | `D:\DevEnvs\Rust` |
| Python | `D:\DevEnvs\Python` |
| Node.js | `D:\DevEnvs\node` |
| VS Build Tools | `D:\DevEnvs\VSBuildTools` |
| 下载缓存 | `D:\DevSetup\` |
| VS Build Tools 缓存 | `C:\VSBuildToolsCache` |
| WSL 发行版 | `D:\WSL\ai-linux\` |

## WSL 安装说明

WSL 不包含在 `just install-dev` 中，需手动安装：

1. 下载 Ubuntu 24.04 WSL 镜像：
   https://releases.ubuntu.com/releases/noble/ubuntu-24.04.4-wsl-amd64.wsl
2. 保存到 `D:\WSL\ubuntu-24.04.4-wsl-amd64.wsl`
3. 运行 `just install-wsl`

## 镜像与下载源

### 国内镜像（直连失败时自动回退）

| 用途 | 地址 | 说明 |
|------|------|------|
| GitHub Release 下载 | `https://gh-proxy.org/` | 全局文件下载代理（fzf, ripgrep, starship, psmux, Git 等） |
| GitHub API 查询 | `https://gh-proxy.com/` | API 限速回退（版本检查） |
| Claude Code API 端点 | `https://open.bigmodel.cn/api/anthropic` | 智谱 GLM（默认 API） |
| Node.js | `https://mirrors.ustc.edu.cn/node/` | 中科大镜像 |
| npm registry | `https://registry.npmmirror.com/` | 淘宝镜像（写入 `.npmrc`） |
| PyPI / uv | `https://mirrors.ustc.edu.cn/pypi/simple/` | 中科大镜像（写入 `pip.conf`） |
| Python 安装包 | `https://mirrors.ustc.edu.cn/python/` | 中科大镜像 |
| Rust 下载 | `https://rsproxy.cn/` | rsproxy 镜像（crate index） |
| Rust rustup | `https://static.rust-lang.org/rustup/` | rustup-init.exe 官方源 |

### 国外直连地址

| 用途 | 地址 |
|------|------|
| GitHub Release 下载 | `https://github.com/{owner}/{repo}/releases/download/` |
| GitHub API | `https://api.github.com/repos/{owner}/{repo}/releases` |
| VS Build Tools | `https://aka.ms/vs/17/release/vs_buildtools.exe` |
| Claude Code CLI | `https://storage.googleapis.com/claude-code-dist-.../`（GCS 分发） |
| WSL Ubuntu 镜像 | `https://releases.ubuntu.com/releases/noble/ubuntu-24.04.4-wsl-amd64.wsl` |
| Rust | `https://static.rust-lang.org/rustup/`（rustup-init.exe 官方） |
| Nerd Font | `https://github.com/ryanoasis/nerd-fonts/releases/` |
| PowerShellEditorServices | `https://github.com/PowerShell/PowerShellEditorServices` |
| scoop-better-shimexe | `https://github.com/kiennq/scoop-better-shimexe/releases/` |

## 远期规划

- [ ] Claude Code 更多 MCP 服务和插件
- [ ] WSL 一键配置（网络代理、dotfiles 同步等）
- [ ] 工具版本锁定与批量升级

## 许可证

MIT
