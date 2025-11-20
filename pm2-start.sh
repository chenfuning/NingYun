#!/bin/bash
# PM2 启动脚本
# 使用方法: bash pm2-start.sh

echo "=========================================="
echo "EasyDownload 服务启动脚本"
echo "=========================================="

# 检查 NVM 是否安装
if [ -s "$HOME/.nvm/nvm.sh" ]; then
    echo "加载 NVM..."
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
fi

# 检查 Node.js 是否安装
if ! command -v node &> /dev/null; then
    echo "错误: 未找到 Node.js"
    echo ""
    echo "请先安装 NVM 和 Node.js："
    echo "  1. 运行安装脚本: bash install-nvm.sh"
    echo "  2. 执行: source ~/.bashrc"
    echo "  3. 执行: nvm install --lts"
    echo "  4. 执行: nvm use --lts"
    echo "  5. 执行: nvm alias default node"
    echo ""
    echo "或查看详细指南: cat NVM-GUIDE.md"
    exit 1
fi

# 显示 Node.js 和 npm 版本
echo "Node.js 版本: $(node --version)"
echo "npm 版本: $(npm --version)"
echo ""

# 检查 PM2 是否安装
if ! command -v pm2 &> /dev/null; then
    echo "正在安装 PM2..."
    npm install -g pm2
    if [ $? -ne 0 ]; then
        echo "错误: PM2 安装失败"
        exit 1
    fi
fi

# 创建日志目录
mkdir -p logs

# 检查依赖是否安装
if [ ! -d "node_modules" ]; then
    echo "正在安装依赖..."
    npm install
fi

# 检查存储目录是否存在
if [ ! -d "/usr/local/easydowload" ]; then
    echo "创建存储目录..."
    sudo mkdir -p /usr/local/easydowload
    sudo chmod 755 /usr/local/easydowload
    echo "请设置目录所有者: sudo chown -R <运行用户>:<组> /usr/local/easydowload"
fi

# 停止已运行的服务（如果存在）
echo "检查已运行的服务..."
pm2 stop easydownload-server 2>/dev/null
pm2 delete easydownload-server 2>/dev/null

# 启动服务
echo "启动服务..."
pm2 start ecosystem.config.js

# 保存 PM2 进程列表
pm2 save

# 设置开机自启
echo "设置开机自启..."
pm2 startup

echo ""
echo "=========================================="
echo "服务启动完成！"
echo "=========================================="
echo ""
echo "常用命令："
echo "  查看状态: pm2 status"
echo "  查看日志: pm2 logs easydownload-server"
echo "  重启服务: pm2 restart easydownload-server"
echo "  停止服务: pm2 stop easydownload-server"
echo "  删除服务: pm2 delete easydownload-server"
echo ""
echo "服务运行在: http://127.0.0.1:3400"
echo "通过 Nginx 访问: https://ningpay.online/easydownload/api"
echo ""

