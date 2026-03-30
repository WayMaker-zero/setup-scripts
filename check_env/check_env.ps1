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
        # 运行 auth check 命令，捕获输出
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

Write-Host ""
Write-Host "=======================================" -ForegroundColor Blue
Write-Host "               检查完成                " -ForegroundColor Blue
Write-Host "=======================================" -ForegroundColor Blue
