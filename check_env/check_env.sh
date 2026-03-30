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
        # 尝试获取版本信息并只取第一行
        local version
        version=$("$cmd" $version_flag 2>/dev/null | head -n 1)
        
        # 如果获取不到版本号，提供一个默认提示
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
    # 使用专门的 auth check 命令，并将输出捕获
    auth_output=$(notebooklm auth check 2>&1)
    
    # 检查命令执行的退出状态码，同时匹配关键的成功输出文本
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

echo -e "\n${BOLD}${BLUE}=======================================${NC}"
echo -e "${BOLD}${BLUE}               检查完成                ${NC}"
echo -e "${BOLD}${BLUE}=======================================${NC}"
