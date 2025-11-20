# 快速部署指南

## 配置总结

- **Node.js 服务端口**: 3400
- **Nginx 外部路径**: `/easydownload/api/`
- **文件存储目录**: `/usr/local/easydowload`
- **服务器域名**: `ningpay.online`

## 部署步骤

### 0. 安装 Git（如果未安装）

```bash
# 使用安装脚本
cd server-examples
chmod +x install-git.sh
bash install-git.sh

# 验证安装
git --version
```

详细说明请查看 `GIT-GUIDE.md`

### 1. 安装 NVM 和 Node.js（如果未安装）

```bash
# 使用安装脚本
chmod +x install-nvm.sh
bash install-nvm.sh

# 使配置生效
source ~/.bashrc

# 安装 Node.js LTS 版本
nvm install --lts
nvm use --lts
nvm alias default node

# 验证安装
node --version
npm --version
```

详细说明请查看 `NVM-GUIDE.md`

### 2. 创建存储目录并设置权限

```bash
sudo mkdir -p /usr/local/easydowload
sudo chmod 755 /usr/local/easydowload
sudo chown -R www:www /usr/local/easydowload  # 根据您的nginx运行用户调整
```

### 3. 安装项目依赖

```bash
cd server-examples
npm install express multer cors
```

### 4. 启动 Node.js 服务

#### 方法1: 使用 PM2 配置文件（推荐）

```bash
# 安装 PM2（如果未安装）
npm install -g pm2

# 创建日志目录
mkdir -p logs

# 使用配置文件启动
pm2 start ecosystem.config.js

# 保存进程列表
pm2 save

# 设置开机自启
pm2 startup
# 执行输出的命令
```

#### 方法2: 使用启动脚本

```bash
chmod +x pm2-start.sh
bash pm2-start.sh
```

#### 方法3: 直接启动（测试用）

```bash
node nodejs-express.js
```

服务将运行在 `http://127.0.0.1:3400`

**PM2 常用命令：**
```bash
pm2 status                    # 查看状态
pm2 logs easydownload-server   # 查看日志
pm2 restart easydownload-server # 重启服务
pm2 stop easydownload-server    # 停止服务
pm2 monit                      # 实时监控
```

详细说明请查看 `PM2-GUIDE.md`

### 5. 更新 Nginx 配置

将 `nginx-org.conf` 中的新配置添加到您的 nginx 主配置文件：

```bash
# 备份原配置
cp /www/server/nginx/conf/nginx.conf /www/server/nginx/conf/nginx.conf.backup

# 编辑配置文件（根据您的实际路径）
vi /www/server/nginx/conf/nginx.conf
```

在 `server` 块中添加：

```nginx
location /easydownload/api/ {
  proxy_pass http://127.0.0.1:3400/api/;
  proxy_set_header Host $host;
  proxy_set_header X-Real-IP $remote_addr;
  proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
  proxy_set_header X-Forwarded-Proto $scheme;
  
  client_max_body_size 100m;
  proxy_connect_timeout 300;
  proxy_send_timeout 300;
  proxy_read_timeout 300;
  
  add_header Access-Control-Allow-Origin *;
  add_header Access-Control-Allow-Methods 'GET, POST, DELETE, OPTIONS';
  add_header Access-Control-Allow-Headers '*';
  
  if ($request_method = 'OPTIONS') {
    add_header Access-Control-Allow-Origin *;
    add_header Access-Control-Allow-Methods 'GET, POST, DELETE, OPTIONS';
    add_header Access-Control-Allow-Headers '*';
    add_header Access-Control-Max-Age 1728000;
    add_header Content-Type 'text/plain charset=UTF-8';
    add_header Content-Length 0;
    return 204;
  }
}
```

### 6. 重新加载 Nginx

```bash
# 测试配置
nginx -t

# 重新加载
nginx -s reload
# 或
systemctl reload nginx
```

### 7. 配置 uniapp 客户端

在 uniapp 应用的首页，配置服务器地址：

```
https://ningpay.online/easydownload/api
```

## 测试

### 测试上传接口

```bash
curl -X POST https://ningpay.online/easydownload/api/upload \
  -F "file=@/path/to/test.jpg"
```

### 测试下载接口

```bash
curl -O https://ningpay.online/easydownload/api/download/文件名
```

### 测试文件列表接口

```bash
curl https://ningpay.online/easydownload/api/files
```

## API 接口地址

- **上传**: `POST https://ningpay.online/easydownload/api/upload`
- **下载**: `GET https://ningpay.online/easydownload/api/download/:filename`
- **文件列表**: `GET https://ningpay.online/easydownload/api/files`
- **删除文件**: `DELETE https://ningpay.online/easydownload/api/files/:filename`

## 常见问题

### 1. 502 Bad Gateway
- 检查 Node.js 服务是否运行：`ps aux | grep node`
- 检查端口是否监听：`netstat -tulpn | grep 3400`
- 检查防火墙：确保本地可以访问 3400 端口

### 2. 413 Request Entity Too Large
- 检查 Nginx 的 `client_max_body_size` 配置
- 检查 Node.js 的 `fileSize` 限制（默认 50MB）

### 3. 跨域问题
- 确认 Nginx 配置中的 CORS 头已添加
- 确认 Node.js 服务中的 CORS 中间件已启用

### 4. 文件权限问题
```bash
# 检查目录权限
ls -ld /usr/local/easydowload

# 修复权限
sudo chmod 755 /usr/local/easydowload
sudo chown -R www:www /usr/local/easydowload
```

## 完成

部署完成后，您的 uniapp 应用就可以通过 `https://ningpay.online/easydownload/api` 访问文件传输服务了！

