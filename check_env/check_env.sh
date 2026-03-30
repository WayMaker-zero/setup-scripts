#!/usr/bin/env bash

# 定义颜色和格式，使输出更加清晰美观
BOLD='\033[1m'
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # 恢复默认颜色

echo -e "${BOLD}${BLUE}=======================================${NC}"
echo -e "${BOLD}${BLUE}      环境依赖检查工具 (Environment Check)      ${NC}"
echo -e "${BOLD}${BLUE}=======================================${NC}\n"

# 检查工具是否安装的通用函数
check_tool() {
    local cmd=$1
    local name=$2
    local version_flag=${3:---version}
    
    printf "%-25s" "检查 ${name}..."
    
    if command -v "$cmd" >/dev/null 2>&1; then
        local version
        version=$("$cmd" $version_flag 2>/dev/null | head -n 1)
        if [ -z "$version" ]; then
            version="已安装 (无法获取版本号)"
        fi
        echo -e "${GREEN}✅ 正常${NC} \t[${version}]"
        return 0
    else
        echo -e "${RED}❌ 未安装${NC} \t(命令 '$cmd' 未找到)"
        return 1
    fi
}

# 1. 检查 Git
check_tool "git" "Git" "--version"

# 2. 检查 OpenCode
check_tool "opencode" "OpenCode" "--version"

# 3. 检查 NotebookLM
check_tool "notebooklm" "NotebookLM" "--version"
HAS_NOTEBOOKLM=$?

# 4. 检查 NotebookLM 登录状态
printf "%-25s" "检查 NotebookLM 登录状态..."

if [ $HAS_NOTEBOOKLM -eq 0 ]; then
    auth_output=$(notebooklm auth check 2>&1)
    if [ $? -eq 0 ] && echo "$auth_output" | grep -q "Authentication is valid."; then
        echo -e "${GREEN}✅ 已登录${NC}"
    elif echo "$auth_output" | grep -q "Authentication is invalid"; then
        echo -e "${YELLOW}⚠️ 未登录${NC} \t(请运行 'notebooklm auth login')"
    else
        echo -e "${YELLOW}⚠️ 状态未知${NC} \t(执行失败或输出不符合预期，请手动运行 'notebooklm auth check')"
    fi
else
    echo -e "${RED}❌ 无法检查${NC} \t(未安装 NotebookLM)"
fi

# 5. 检查 OpenCode NotebookLM Skill
printf "%-25s" "检查 NotebookLM Skill..."
if [ $HAS_NOTEBOOKLM -eq 0 ]; then
    SKILL_DIR="$HOME/.config/opencode/skills/notebooklm"
    SKILL_FILE="$SKILL_DIR/SKILL.md"
    CLAUDE_SKILL_FILE="$HOME/.claude/skills/notebooklm/SKILL.md"
    
    if [ -f "$SKILL_FILE" ]; then
        echo -e "${GREEN}✅ 已安装${NC}"
    else
        echo -e "${YELLOW}⚠️ 未安装 (正在尝试自动修复...)${NC}"
        
        # 步骤 1: 确保 OpenCode 的目标目录存在
        mkdir -p "$SKILL_DIR"
        
        # 步骤 2: 如果 Claude Code 目录下没有该 Skill，则调用 notebooklm 命令去下载
        # (notebooklm skill install 默认会将文件下载到 .claude/skills 目录下)
        if [ ! -f "$CLAUDE_SKILL_FILE" ]; then
            echo -e "\t\t\t  ↳ 正在调用 notebooklm skill install 下载..."
            notebooklm skill install >/dev/null 2>&1
        fi
        
        # 步骤 3: 尝试从 Claude Code 目录复制到 OpenCode 目录
        if [ -f "$CLAUDE_SKILL_FILE" ]; then
            cp "$CLAUDE_SKILL_FILE" "$SKILL_FILE"
            echo -e "\t\t\t  ↳ ${GREEN}✅ 成功同步 Skill 到 OpenCode 环境${NC}"
        else
            echo -e "\t\t\t  ↳ ${RED}❌ 修复失败 (无法获取 Skill 文件)${NC}"
            # 如果失败，只删掉我们为了 OpenCode 新建的那个空目录
            # 绝对不要删除 ~/.claude 目录，防止引发其他不可预测的问题
            rm -rf "$SKILL_DIR"
        fi
    fi
else
    echo -e "${YELLOW}⚠️ 忽略${NC} \t(因未安装 NotebookLM，跳过检查)"
fi

echo -e "\n${BOLD}${BLUE}=======================================${NC}"
echo -e "${BOLD}${BLUE}               检查完成                ${NC}"
echo -e "${BOLD}${BLUE}=======================================${NC}"
