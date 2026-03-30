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

为了直观地展示脚本在后台是如何智能检查并安全修复 Skill 配置的，请参考以下核心工作流图：

```mermaid
graph TD
    A[检查 NotebookLM 环境] --> B{是否已安装?}
    B -- 否 --> End1[跳过 Skill 检查]
    B -- 是 --> C{OpenCode 目录是否存在\nNotebookLM SKILL.md ?}
    
    C -- 是 --> D[✅ 检查通过: 已安装]
    
    C -- 否 --> E[⚙️ 触发自动修复流程]
    E --> F[1. 创建 OpenCode 的目标空目录]
    
    F --> G{Claude Code 目录是否存在\n遗留的 SKILL.md ?}
    
    G -- 否 --> H[2. 执行 notebooklm skill install \n 工具会自动下载到 Claude 目录]
    H --> I
    
    G -- 是 --> I[3. 从 Claude 目录拷贝 SKILL.md \n 到 OpenCode 目录]
    
    I --> J{拷贝是否成功?}
    
    J -- 是 --> D
    J -- 否 --> K[4. 触发安全回退:\n删除第一步创建的 OpenCode 空目录\n⚠️ 绝不删除 Claude 目录]
    K --> L[❌ 检查失败: 无法获取 Skill]
```

### 工作流细节说明：
* **探测优先**：优先检查 OpenCode 环境（`~/.config/opencode/skills/notebooklm/SKILL.md`）。
* **兼容旧环境**：如果 OpenCode 缺失，会去寻找 Claude Code 的环境（`~/.claude/skills/notebooklm/SKILL.md`）。
* **按需下载**：如果两边都没有，才会主动调用 `notebooklm skill install` 触发官方的下载机制。
* **安全底线**：脚本在任何失败的情况下，**绝不会尝试删除或修改**用户的 `~/.claude` 文件夹，仅清理自己刚刚创建的临时空目录，最大程度保障用户系统的安全与稳定。

---

## 一键执行方式 (推荐)

无需克隆整个仓库，直接在终端中复制并运行以下命令即可完成环境检查。

### 🍎 macOS / 🐧 Linux
打开终端 (Terminal)，执行：
```bash
curl -fsSL https://raw.githubusercontent.com/WayMaker-zero/setup-scripts/main/check_env/check_env.sh | bash
```

### 🪟 Windows
打开 PowerShell，执行：
```powershell
irm https://raw.githubusercontent.com/WayMaker-zero/setup-scripts/main/check_env/check_env.ps1 | iex
```

> **安全提示**：在执行网上的未知一键脚本前，建议先在浏览器中打开上方链接查看其源码，确保来源可信。

---

## 目录结构
- `check_env.sh`：适用于 Linux 和 macOS 系统 (Bash 脚本)
- `check_env.ps1`：适用于 Windows 系统 (PowerShell 脚本)
- `README.md`：本说明文档

---

## 本地运行方式

如果你已经克隆了本仓库：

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
