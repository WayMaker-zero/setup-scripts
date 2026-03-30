# 环境依赖检查工具 (Environment Check)

这是一个用于快速检查当前系统开发环境的自动化脚本工具，提供 Linux/macOS 与 Windows 两个版本。

## 作用
这个脚本会自动检测你的电脑是否安装了以下核心工具：
- **Git**：版本控制工具
- **OpenCode**：开发助手工具
- **NotebookLM**：AI 笔记与知识管理工具

此外，它还会执行更深入的**功能联动检查**，包括：
1. **NotebookLM 登录授权状态**：验证 CLI 是否处于已登录状态。
2. **OpenCode 挂载的 NotebookLM Skill**：检查并确保 OpenCode 具有操作 NotebookLM 的官方 Skill 插件。

---

## 检查与自动修复工作流 (Skill 注入)

本脚本不仅是“发现问题”，还能“**自动解决部分问题**”。在检查 OpenCode 的 NotebookLM Skill 时，流程如下：

1. **探测目标环境**：脚本检查在 OpenCode 的环境目录中 (`~/.config/opencode/skills/notebooklm/SKILL.md`) 是否存在所需的 Skill 文件。如果存在，则直接通过检查。
2. **如果没有，尝试修复**：
    - **Step 1:** 创建 OpenCode 的目标子目录。
    - **Step 2:** 探测是否有遗留在 Claude Code 环境 (`~/.claude/skills/notebooklm/SKILL.md`) 中的老配置文件。
    - **Step 3 (触发下载):** 如果连 Claude Code 目录下也没有，脚本会主动调用 `notebooklm skill install` 命令。由于该命令默认将 Skill 安装下载到 Claude Code 目录，所以这个步骤是为了让它触发下载。
    - **Step 4 (同步配置):** 确认下载完毕后，从 Claude Code 目录将 `SKILL.md` **拷贝**一份到 OpenCode 目录中，完成 Skill 的植入。
3. **安全回退保证**：
    - 如果整个获取或下载过程失败，脚本**绝不会**删除你的 `~/.claude` 文件夹以防产生不可预知的问题。
    - 脚本只会清理掉自己刚才创建的 OpenCode 空子目录，并提示修复失败。

---

## 目录结构
- `check_env.sh`：适用于 Linux 和 macOS 系统 (Bash 脚本)
- `check_env.ps1`：适用于 Windows 系统 (PowerShell 脚本)
- `README.md`：本说明文档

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
