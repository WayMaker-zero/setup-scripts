# PowerShell 环境依赖检查工具

Write-Host "=======================================" -ForegroundColor Blue
Write-Host "      环境依赖检查工具 (Environment Check)      " -ForegroundColor Blue
Write-Host "=======================================" -ForegroundColor Blue
Write-Host ""

function Check-Tool {
    param (
        [string]$Cmd,
        [string]$Name,
        [string]$VersionFlag = "--version"
    )
    
    $paddedName = "检查 $Name...".PadRight(25)
    Write-Host $paddedName -NoNewline

    $commandExists = Get-Command $Cmd -ErrorAction SilentlyContinue
    if ($commandExists) {
        try {
            $version = & $Cmd $VersionFlag 2>&1 | Select-Object -First 1
            if ([string]::IsNullOrWhiteSpace($version)) {
                $version = "已安装 (无法获取版本号)"
            }
            Write-Host "✅ 正常" -ForegroundColor Green -NoNewline
            Write-Host " `t[$version]"
            return $true
        } catch {
            Write-Host "✅ 正常" -ForegroundColor Green -NoNewline
            Write-Host " `t[运行报错]"
            return $true
        }
    } else {
        Write-Host "❌ 未安装" -ForegroundColor Red -NoNewline
        Write-Host " `t(命令 '$Cmd' 未找到)"
        return $false
    }
}

# 1. 检查 Git
Check-Tool "git" "Git" | Out-Null

# 2. 检查 OpenCode
Check-Tool "opencode" "OpenCode" | Out-Null

# 3. 检查 NotebookLM
$hasNotebookLm = Check-Tool "notebooklm" "NotebookLM"

# 4. 检查 NotebookLM 登录状态
$paddedAuth = "检查 NotebookLM 登录状态...".PadRight(25)
Write-Host $paddedAuth -NoNewline

if ($hasNotebookLm) {
    try {
        $authOutput = & notebooklm auth check 2>&1 | Out-String
        $exitCode = $LASTEXITCODE

        if ($exitCode -eq 0 -and $authOutput -match "Authentication is valid.") {
            Write-Host "✅ 已登录" -ForegroundColor Green
        } elseif ($authOutput -match "Authentication is invalid") {
            Write-Host "⚠️ 未登录" -ForegroundColor Yellow -NoNewline
            Write-Host " `t(请运行 'notebooklm auth login')"
        } else {
            Write-Host "⚠️ 状态未知" -ForegroundColor Yellow -NoNewline
            Write-Host " `t(执行失败或输出不符合预期)"
        }
    } catch {
         Write-Host "⚠️ 状态未知" -ForegroundColor Yellow -NoNewline
         Write-Host " `t(无法调用 auth 命令)"
    }
} else {
    Write-Host "❌ 无法检查" -ForegroundColor Red -NoNewline
    Write-Host " `t(未安装 NotebookLM)"
}

# 5. 检查 OpenCode NotebookLM Skill
$paddedSkill = "检查 NotebookLM Skill...".PadRight(25)
Write-Host $paddedSkill -NoNewline

if ($hasNotebookLm) {
    $skillDir = Join-Path $env:USERPROFILE ".config\opencode\skills\notebooklm"
    $skillFile = Join-Path $skillDir "SKILL.md"
    $claudeSkillFile = Join-Path $env:USERPROFILE ".claude\skills\notebooklm\SKILL.md"
    
    if (Test-Path $skillFile) {
        Write-Host "✅ 已安装" -ForegroundColor Green
    } else {
        Write-Host "⚠️ 未安装 (正在尝试自动修复...)" -ForegroundColor Yellow
        
        # 步骤 1: 确保 OpenCode 的目标目录存在
        New-Item -ItemType Directory -Force -Path $skillDir | Out-Null
        
        # 步骤 2: 如果 Claude Code 目录下没有该 Skill，则调用 notebooklm 命令去下载
        # (notebooklm skill install 默认会将文件下载到 .claude\skills 目录下)
        if (-Not (Test-Path $claudeSkillFile)) {
            Write-Host "  `t↳ 正在调用 notebooklm skill install 下载..." -ForegroundColor Gray
            & notebooklm skill install 2>&1 | Out-Null
        }
        
        # 步骤 3: 尝试从 Claude Code 目录复制到 OpenCode 目录
        if (Test-Path $claudeSkillFile) {
            Copy-Item $claudeSkillFile $skillFile -Force
            Write-Host "  `t↳ ✅ 成功同步 Skill 到 OpenCode 环境" -ForegroundColor Green
        } else {
            Write-Host "  `t↳ ❌ 修复失败 (无法获取 Skill 文件)" -ForegroundColor Red
            # 如果失败，只删掉我们为了 OpenCode 新建的那个空目录
            # 绝对不要删除 .claude 目录，防止引发其他不可预测的问题
            Remove-Item $skillDir -Recurse -Force
        }
    }
} else {
    Write-Host "⚠️ 忽略" -ForegroundColor Yellow -NoNewline
    Write-Host " `t(因未安装 NotebookLM，跳过检查)"
}

Write-Host ""
Write-Host "=======================================" -ForegroundColor Blue
Write-Host "               检查完成                " -ForegroundColor Blue
Write-Host "=======================================" -ForegroundColor Blue
