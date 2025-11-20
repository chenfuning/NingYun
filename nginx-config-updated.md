# Nginx 配置更新说明

## 已完成的配置更新

### 1. Nginx 配置
在 `server-examples/nginx-org.conf` 中添加了以下配置：

```nginx
location /easydownload/api/ {
  proxy_pass http://127.0.0.1:3400/api/;
  proxy_set_header Host $host;
  proxy_set_header X-Real-IP $remote_addr;
  proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
  proxy_set_header X-Forwarded-Proto $scheme;
  
  # 文件上传大小限制
  client_max_body_size 100m;
  
  # 超时设置
  proxy_connect_timeout 300;
  proxy_send_timeout 300;
  proxy_read_timeout 300;
  
  # 跨域支持
  add_header Access-Control-Allow-Origin *;
  add_header Access-Control-Allow-Methods 'GET, POST, DELETE, OPTIONS';
  add_header Access-Control-Allow-Headers '*';
}
```

### 2. Node.js 服务端口
已更新为 **3400** 端口

### 3. API 路径映射
- 外部访问路径：`/easydownload/api/*`
- 内部服务路径：`http://127.0.0.1:3400/api/*`

## 部署步骤

### 1. 启动 Node.js 服务

```bash
cd /path/to/server-examples
node nodejs-express.js
```

服务将运行在 `http://127.0.0.1:3400`

### 2. 更新 Nginx 配置

将更新后的配置添加到您的 nginx 配置文件中，然后：

```bash
# 测试配置
nginx -t

# 重新加载配置
nginx -s reload
# 或
systemctl reload nginx
```

### 3. 配置 uniapp 客户端

在 uniapp 应用的首页，配置服务器地址为：

**HTTPS（推荐）：**
```
https://ningpay.online/easydownload/api
```

**HTTP：**
```
http://your-server-ip/easydownload/api
```

## API 接口说明

### 上传接口
- **URL**: `POST /easydownload/api/upload`
- **完整URL**: `https://ningpay.online/easydownload/api/upload`

### 下载接口
- **URL**: `GET /easydownload/api/download/:filename`
- **完整URL**: `https://ningpay.online/easydownload/api/download/:filename`

### 文件列表接口
- **URL**: `GET /easydownload/api/files`
- **完整URL**: `https://ningpay.online/easydownload/api/files`

### 删除文件接口
- **URL**: `DELETE /easydownload/api/files/:filename`
- **完整URL**: `https://ningpay.online/easydownload/api/files/:filename`

## 测试

### 测试上传接口
```bash
curl -X POST https://ningpay.online/easydownload/api/upload \
  -F "file=@/path/to/test.jpg"
```

### 测试下载接口
```bash
curl -O https://ningpay.online/easydownload/api/download/test.jpg
```

## 注意事项

1. **端口安全**：3400 端口只在本地监听，不对外开放，通过 Nginx 反向代理访问
2. **文件大小**：已配置最大上传文件大小为 100MB
3. **超时设置**：已配置 300 秒超时，适合大文件传输
4. **跨域支持**：已配置 CORS，支持跨域请求
5. **HTTPS**：您的服务器已配置 SSL，建议使用 HTTPS 访问

## 故障排查

### 1. 502 Bad Gateway
- 检查 Node.js 服务是否运行在 3400 端口
- 检查防火墙是否允许本地访问 3400 端口

### 2. 413 Request Entity Too Large
- 检查 Nginx 的 `client_max_body_size` 配置
- 检查 Node.js 的 `fileSize` 限制

### 3. 404 Not Found
- 确认 Nginx 配置中的 `location /easydownload/api/` 路径正确
- 确认 `proxy_pass` 指向正确的后端地址

### 4. 跨域问题
- 检查 Nginx 配置中的 CORS 头设置
- 检查 Node.js 服务中的 CORS 中间件配置

