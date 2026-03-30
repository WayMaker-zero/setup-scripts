# 环境依赖检查工具 (Environment Check)

这是一个用于快速检查当前系统开发环境的自动化脚本工具。

## 作用
这个脚本会自动检测你的电脑是否安装了以下核心工具：
- **Git**：版本控制工具
- **OpenCode**：开发助手工具
- **NotebookLM**：AI 笔记与知识管理工具

此外，它还会专门检查 **NotebookLM 的登录授权状态**，确保它处于可用状态，避免在后续开发过程中因为未登录导致各种权限错误。

---

## 目录结构
包含针对不同操作系统的版本：
- `check_env.sh`：适用于 Linux 和 macOS 系统 (Bash 脚本)
- `check_env.ps1`：适用于 Windows 系统 (PowerShell 脚本)

---

## 运行方式 (本地执行)

### Linux / macOS
进入当前目录后，执行以下命令：
```bash
# 1. 赋予执行权限 (仅需一次)
chmod +x check_env.sh

# 2. 运行脚本
./check_env.sh
```

### Windows
在 PowerShell 中进入当前目录，执行以下命令：
```powershell
.\check_env.ps1
```
*(注：如果提示权限被禁止，你可能需要先以管理员身份运行 `Set-ExecutionPolicy RemoteSigned`)*

---

## 一键执行方式 (互联网下载并运行)

如果你将这个脚本托管到了公网服务器或 GitHub 上（假设访问地址为 `https://example.com/check_env.sh` 或 `.ps1`），用户可以直接在终端通过一行命令完成下载和执行。

**Linux / macOS 一键执行 (推荐)：**
```bash
curl -fsSL https://example.com/check_env.sh | bash
```

**Windows PowerShell 一键执行 (推荐)：**
```powershell
irm https://example.com/check_env.ps1 | iex
```

> **安全提示**：在执行网上的未知一键脚本前，请务必先下载查看其源码，确保来源可信。
