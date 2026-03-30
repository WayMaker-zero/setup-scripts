#!/usr/bin/env bash

# 开启严格模式：遇到错误立即退出，未声明的变量报错，管道中任何一个命令失败整个管道视为失败
set -euo pipefail

# 定义颜色常量，用于美化终端输出
readonly COLOR_GREEN='\033[0;32m'
readonly COLOR_YELLOW='\033[1;33m'
readonly COLOR_RED='\033[0;31m'
readonly COLOR_RESET='\033[0m' # 重置颜色

# --- 辅助函数 ---

# 打印信息
info() {
    echo -e "${COLOR_YELLOW}[INFO]${COLOR_RESET} $1"
}

# 打印成功信息
success() {
    echo -e "${COLOR_GREEN}[SUCCESS]${COLOR_RESET} $1"
}

# 打印错误信息并退出
error() {
    echo -e "${COLOR_RED}[ERROR]${COLOR_RESET} $1" >&2
    exit 1
}

# 检查依赖命令是否存在
check_dependency() {
    local cmd=$1
    if ! command -v "$cmd" &> /dev/null; then
        error "缺少依赖: $cmd. 请先安装."
    fi
}

# --- 主逻辑 ---

main() {
    info "开始执行自动安装与配置脚本..."

    # 1. 检查必要的依赖 (示例: curl, git)
    info "检查依赖项..."
    # check_dependency "curl"
    # check_dependency "git"
    success "依赖项检查通过."

    # 2. 执行配置步骤
    info "步骤 1: 进行基础配置..."
    # TODO: 在这里添加你的配置命令，例如：
    # mkdir -p ~/.config/myapp
    # cp ./config.example.json ~/.config/myapp/config.json
    success "基础配置完成."

    # 3. 执行安装步骤
    info "步骤 2: 安装必要的组件..."
    # TODO: 在这里添加你的安装命令，例如：
    # npm install -g pnpm
    success "组件安装完成."

    success "所有安装与配置任务已顺利完成！"
}

# 执行主函数
main "$@"
