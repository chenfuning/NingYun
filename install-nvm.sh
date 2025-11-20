#!/bin/bash
# NVM 安装脚本
# 使用方法: bash install-nvm.sh

echo "=========================================="
echo "NVM (Node Version Manager) 安装脚本"
echo "=========================================="

# 检查是否已安装 nvm
if [ -s "$HOME/.nvm/nvm.sh" ]; then
    echo "NVM 已安装，版本信息："
    source "$HOME/.nvm/nvm.sh"
    nvm --version
    echo ""
    echo "如需重新安装，请先卸载："
    echo "  rm -rf ~/.nvm"
    exit 0
fi

# 检查必要的工具
echo "检查必要的工具..."

# 检查 Git
if ! command -v git &> /dev/null; then
    echo "错误: 需要 Git，请先安装 Git"
    echo ""
    echo "请运行: bash install-git.sh"
    echo "或手动安装:"
    echo "  Ubuntu/Debian: sudo apt-get install git"
    echo "  CentOS/RHEL: sudo yum install git"
    exit 1
fi

# 检查 curl 或 wget
if ! command -v curl &> /dev/null && ! command -v wget &> /dev/null; then
    echo "错误: 需要 curl 或 wget，正在安装..."
    if command -v apt-get &> /dev/null; then
        sudo apt-get update
        sudo apt-get install -y curl wget
    elif command -v yum &> /dev/null; then
        sudo yum install -y curl wget
    else
        echo "错误: 无法自动安装 curl/wget，请手动安装后重试"
        exit 1
    fi
fi

# 安装 NVM
echo ""
echo "正在安装 NVM..."
echo ""

# 使用官方安装脚本
if command -v curl &> /dev/null; then
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
else
    wget -qO- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
fi

# 检查安装是否成功
if [ $? -ne 0 ]; then
    echo "错误: NVM 安装失败"
    exit 1
fi

# 加载 NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$HOME/.bashrc" ] && \. "$HOME/.bashrc"

# 验证安装
if command -v nvm &> /dev/null; then
    echo ""
    echo "=========================================="
    echo "NVM 安装成功！"
    echo "=========================================="
    echo ""
    nvm --version
    echo ""
    echo "请执行以下命令使配置生效："
    echo "  source ~/.bashrc"
    echo "  或"
    echo "  source ~/.nvm/nvm.sh"
    echo ""
    echo "然后安装 Node.js："
    echo "  nvm install --lts"
    echo "  nvm use --lts"
    echo "  nvm alias default node"
    echo ""
else
    echo ""
    echo "警告: NVM 命令未找到，请手动执行："
    echo "  source ~/.bashrc"
    echo "  或"
    echo "  source ~/.nvm/nvm.sh"
    echo ""
fi

