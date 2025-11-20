# 部署指南 - 云空间共享服务

本文档提供将文件传输服务部署到Linux服务器的详细步骤。

## 目录结构

所有文件将保存在 `/usr/local/easydowload` 目录下，供移动端共享访问。

## 前置准备

### 1. 服务器要求
- Linux 操作系统（Ubuntu/CentOS/Debian等）
- Node.js 12+ 或 Python 3.6+ 或 Java 8+
- 足够的磁盘空间
- 网络访问权限

### 2. 创建存储目录

```bash
# 创建目录
sudo mkdir -p /usr/local/easydowload

# 设置目录权限
sudo chmod 755 /usr/local/easydowload

# 查看当前运行服务的用户（根据实际情况选择）
# Node.js (PM2)
ps aux | grep node

# Python (systemd)
systemctl status your-service

# 设置目录所有者（示例：node用户）
sudo chown -R node:node /usr/local/easydowload

# 或者使用 www-data（Apache/Nginx常用）
sudo chown -R www-data:www-data /usr/local/easydowload
```

## Node.js + Express 部署

### 1. 安装依赖

```bash
cd /path/to/your/project
npm install express multer cors
```

### 2. 使用 PM2 运行（推荐）

```bash
# 安装 PM2
npm install -g pm2

# 启动服务
pm2 start server-examples/nodejs-express.js --name file-server

# 设置开机自启
pm2 startup
pm2 save

# 查看状态
pm2 status
pm2 logs file-server
```

### 3. 使用 systemd 运行

创建服务文件 `/etc/systemd/system/file-server.service`:

```ini
[Unit]
Description=File Transfer Server
After=network.target

[Service]
Type=simple
User=node
WorkingDirectory=/path/to/your/project
ExecStart=/usr/bin/node /path/to/your/project/server-examples/nodejs-express.js
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

启动服务：

```bash
sudo systemctl daemon-reload
sudo systemctl enable file-server
sudo systemctl start file-server
sudo systemctl status file-server
```

## Python + Flask 部署

### 1. 安装依赖

```bash
pip3 install flask flask-cors gunicorn
```

### 2. 使用 Gunicorn 运行（推荐）

```bash
# 启动服务
gunicorn -w 4 -b 0.0.0.0:5000 server-examples:app

# 后台运行
nohup gunicorn -w 4 -b 0.0.0.0:5000 server-examples:app > /var/log/file-server.log 2>&1 &
```

### 3. 使用 systemd 运行

创建服务文件 `/etc/systemd/system/file-server.service`:

```ini
[Unit]
Description=File Transfer Server
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/path/to/your/project
ExecStart=/usr/local/bin/gunicorn -w 4 -b 0.0.0.0:5000 server-examples:app
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

启动服务：

```bash
sudo systemctl daemon-reload
sudo systemctl enable file-server
sudo systemctl start file-server
sudo systemctl status file-server
```

## Nginx 反向代理配置

### 1. 安装 Nginx

```bash
# Ubuntu/Debian
sudo apt update
sudo apt install nginx

# CentOS/RHEL
sudo yum install nginx
```

### 2. 配置 Nginx

编辑 `/etc/nginx/sites-available/file-server`（或创建新配置文件）：

```nginx
server {
    listen 80;
    server_name your-domain.com;  # 修改为您的域名或IP

    client_max_body_size 100M;
    client_body_timeout 300s;

    location /api/ {
        proxy_pass http://localhost:3000;  # 或 5000（Python）
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_request_buffering off;
    }
}
```

启用配置：

```bash
# Ubuntu/Debian
sudo ln -s /etc/nginx/sites-available/file-server /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# CentOS/RHEL
sudo cp /etc/nginx/sites-available/file-server /etc/nginx/conf.d/
sudo nginx -t
sudo systemctl reload nginx
```

## 防火墙配置

```bash
# Ubuntu/Debian (UFW)
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 3000/tcp  # Node.js端口（如果直接访问）
sudo ufw allow 5000/tcp  # Python端口（如果直接访问）

# CentOS/RHEL (firewalld)
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --permanent --add-service=https
sudo firewall-cmd --permanent --add-port=3000/tcp
sudo firewall-cmd --permanent --add-port=5000/tcp
sudo firewall-cmd --reload
```

## 安全建议

### 1. 使用 HTTPS

```bash
# 使用 Let's Encrypt 免费证书
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

### 2. 限制访问IP（可选）

在 Nginx 配置中添加：

```nginx
location /api/ {
    allow 192.168.1.0/24;  # 允许内网访问
    deny all;              # 拒绝其他访问
    # ... 其他配置
}
```

### 3. 添加身份验证

在服务端代码中添加JWT或API Key验证。

### 4. 定期备份

```bash
# 创建备份脚本
cat > /usr/local/bin/backup-easydowload.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/backup/easydowload"
SOURCE_DIR="/usr/local/easydowload"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p $BACKUP_DIR
tar -czf $BACKUP_DIR/backup_$DATE.tar.gz -C $SOURCE_DIR .
find $BACKUP_DIR -name "backup_*.tar.gz" -mtime +7 -delete
EOF

chmod +x /usr/local/bin/backup-easydowload.sh

# 添加到 crontab（每天凌晨2点备份）
crontab -e
# 添加：0 2 * * * /usr/local/bin/backup-easydowload.sh
```

## 监控和维护

### 1. 查看日志

```bash
# Node.js (PM2)
pm2 logs file-server

# Python (systemd)
sudo journalctl -u file-server -f

# Nginx
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

### 2. 磁盘空间监控

```bash
# 查看目录大小
du -sh /usr/local/easydowload

# 设置磁盘配额（可选）
# 编辑 /etc/fstab，添加 usrquota,grpquota
```

### 3. 性能监控

```bash
# 查看进程资源使用
top
htop

# 查看网络连接
netstat -tulpn | grep :3000
```

## 故障排查

### 1. 权限问题

```bash
# 检查目录权限
ls -ld /usr/local/easydowload

# 检查文件权限
ls -l /usr/local/easydowload/

# 修复权限
sudo chmod -R 755 /usr/local/easydowload
sudo chown -R <用户>:<组> /usr/local/easydowload
```

### 2. 端口占用

```bash
# 查看端口占用
sudo lsof -i :3000
sudo netstat -tulpn | grep :3000

# 杀死占用进程
sudo kill -9 <PID>
```

### 3. 服务无法启动

```bash
# 查看服务状态
sudo systemctl status file-server

# 查看详细错误
sudo journalctl -u file-server -n 50
```

## 测试部署

### 1. 测试上传接口

```bash
curl -X POST http://your-server/api/upload \
  -F "file=@/path/to/test.jpg"
```

### 2. 测试下载接口

```bash
curl -O http://your-server/api/download/test.jpg
```

### 3. 在 uniapp 中配置

在 `pages/index/index.vue` 的服务器配置中输入：
```
http://your-server/api
```

## 完成

部署完成后，移动端就可以通过 uniapp 应用上传和下载文件到 `/usr/local/easydowload` 目录了。

