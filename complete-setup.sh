#!/bin/bash
# 完整部署脚本
# 自动安装 NVM、Node.js、依赖和启动服务
# 使用方法: bash complete-setup.sh

set -e  # 遇到错误立即退出

echo "=========================================="
echo "EasyDownload 完整部署脚本"
echo "=========================================="
echo ""

# 步骤0: 安装 Git
echo "步骤 0/6: 检查并安装 Git..."
if ! command -v git &> /dev/null; then
    echo "正在安装 Git..."
    if command -v apt-get &> /dev/null; then
        sudo apt-get update
        sudo apt-get install -y git
    elif command -v yum &> /dev/null; then
        sudo yum install -y git
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y git
    else
        echo "错误: 无法自动安装 Git，请手动安装后重试"
        echo "  Ubuntu/Debian: sudo apt-get install git"
        echo "  CentOS/RHEL: sudo yum install git"
        exit 1
    fi
    echo "Git 安装完成"
else
    echo "Git 已安装: $(git --version)"
fi
echo ""

# 步骤1: 安装 NVM
echo "步骤 1/6: 检查并安装 NVM..."
if [ ! -s "$HOME/.nvm/nvm.sh" ]; then
    echo "正在安装 NVM..."
    if command -v curl &> /dev/null; then
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
    elif command -v wget &> /dev/null; then
        wget -qO- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
    else
        echo "错误: 需要 curl 或 wget，请先安装"
        exit 1
    fi
    echo "NVM 安装完成"
else
    echo "NVM 已安装"
fi

# 加载 NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# 步骤2: 安装 Node.js
echo ""
echo "步骤 2/6: 检查并安装 Node.js..."
if ! command -v node &> /dev/null; then
    echo "正在安装 Node.js LTS 版本..."
    nvm install --lts
    nvm use --lts
    nvm alias default node
    echo "Node.js 安装完成"
else
    echo "Node.js 已安装: $(node --version)"
fi

# 显示版本信息
echo "Node.js 版本: $(node --version)"
echo "npm 版本: $(npm --version)"
echo ""

# 步骤3: 安装项目依赖
echo "步骤 3/6: 安装项目依赖..."
if [ ! -d "node_modules" ]; then
    echo "正在安装依赖..."
    npm install express multer cors
    echo "依赖安装完成"
else
    echo "依赖已安装"
fi
echo ""

# 步骤4: 安装 PM2
echo "步骤 4/6: 检查并安装 PM2..."
if ! command -v pm2 &> /dev/null; then
    echo "正在安装 PM2..."
    npm install -g pm2
    echo "PM2 安装完成"
else
    echo "PM2 已安装: $(pm2 --version)"
fi
echo ""

# 步骤5: 创建目录和启动服务
echo "步骤 5/6: 准备启动服务..."

# 创建日志目录
mkdir -p logs

# 检查存储目录
if [ ! -d "/usr/local/easydowload" ]; then
    echo "创建存储目录..."
    sudo mkdir -p /usr/local/easydowload
    sudo chmod 755 /usr/local/easydowload
    echo "请设置目录所有者: sudo chown -R <运行用户>:<组> /usr/local/easydowload"
fi

# 停止已运行的服务（如果存在）
echo "检查已运行的服务..."
pm2 stop easydownload-server 2>/dev/null || true
pm2 delete easydownload-server 2>/dev/null || true

# 启动服务
echo "启动服务..."
pm2 start ecosystem.config.js

# 保存 PM2 进程列表
pm2 save

# 设置开机自启
echo "设置开机自启..."
STARTUP_CMD=$(pm2 startup | tail -n 1)
if [ ! -z "$STARTUP_CMD" ]; then
    echo "请执行以下命令设置开机自启："
    echo "$STARTUP_CMD"
fi

echo ""
echo "=========================================="
echo "部署完成！"
echo "=========================================="
echo ""
echo "服务信息："
echo "  服务名称: easydownload-server"
echo "  运行端口: 3400"
echo "  本地访问: http://127.0.0.1:3400"
echo "  外部访问: https://ningpay.online/easydownload/api"
echo ""
echo "常用命令："
echo "  查看状态: pm2 status"
echo "  查看日志: pm2 logs easydownload-server"
echo "  重启服务: pm2 restart easydownload-server"
echo "  停止服务: pm2 stop easydownload-server"
echo "  实时监控: pm2 monit"
echo ""
echo "重要提示："
echo "  1. 请确保已配置 Nginx 反向代理"
echo "  2. 请设置存储目录所有者: sudo chown -R <用户>:<组> /usr/local/easydowload"
echo "  3. 如需开机自启，请执行上面提示的命令"
echo ""

