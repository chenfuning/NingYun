#!/bin/bash
# 设置 easydowload 目录权限的脚本
# 使用方法: sudo bash setup-permissions.sh

# 创建目录
mkdir -p /usr/local/easydowload

# 设置目录所有者（根据实际情况修改用户名）
# 例如：chown -R www-data:www-data /usr/local/easydowload
# 或者：chown -R node:node /usr/local/easydowload
# 或者：chown -R your-user:your-group /usr/local/easydowload

# 设置目录权限（755：所有者可读写执行，组和其他用户可读执行）
chmod 755 /usr/local/easydowload

# 如果需要递归设置权限（如果目录已存在且有文件）
# chmod -R 755 /usr/local/easydowload

echo "目录 /usr/local/easydowload 已创建并设置权限"
echo "请根据您的服务运行用户，手动设置目录所有者："
echo "  sudo chown -R <用户名>:<组名> /usr/local/easydowload"
echo ""
echo "例如："
echo "  sudo chown -R www-data:www-data /usr/local/easydowload  (Apache/Nginx)"
echo "  sudo chown -R node:node /usr/local/easydowload  (Node.js)"
echo "  sudo chown -R tomcat:tomcat /usr/local/easydowload  (Tomcat)"

