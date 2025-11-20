#!/bin/bash
# Git 安装脚本
# 使用方法: bash install-git.sh

echo "=========================================="
echo "Git 安装脚本"
echo "=========================================="

# 检查 Git 是否已安装
if command -v git &> /dev/null; then
    echo "Git 已安装，版本信息："
    git --version
    echo ""
    echo "如需重新安装，请使用系统包管理器卸载后重试"
    exit 0
fi

# 检测系统类型
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "错误: 无法检测操作系统类型"
    exit 1
fi

echo "检测到操作系统: $OS"
echo ""

# 根据系统类型安装 Git
case $OS in
    ubuntu|debian)
        echo "使用 apt 安装 Git..."
        sudo apt-get update
        sudo apt-get install -y git
        ;;
    centos|rhel|fedora)
        echo "使用 yum 安装 Git..."
        if command -v dnf &> /dev/null; then
            sudo dnf install -y git
        else
            sudo yum install -y git
        fi
        ;;
    alpine)
        echo "使用 apk 安装 Git..."
        sudo apk add --no-cache git
        ;;
    *)
        echo "错误: 不支持的操作系统: $OS"
        echo "请手动安装 Git："
        echo "  Ubuntu/Debian: sudo apt-get install git"
        echo "  CentOS/RHEL: sudo yum install git"
        echo "  Fedora: sudo dnf install git"
        echo "  Alpine: sudo apk add git"
        exit 1
        ;;
esac

# 检查安装是否成功
if [ $? -eq 0 ] && command -v git &> /dev/null; then
    echo ""
    echo "=========================================="
    echo "Git 安装成功！"
    echo "=========================================="
    echo ""
    git --version
    echo ""
    echo "配置 Git 用户信息（可选）："
    echo "  git config --global user.name \"Your Name\""
    echo "  git config --global user.email \"your.email@example.com\""
    echo ""
else
    echo ""
    echo "错误: Git 安装失败"
    echo "请手动安装 Git 后重试"
    exit 1
fi

