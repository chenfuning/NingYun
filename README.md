# 服务端实现指南

本文档提供了不同后端框架的文件上传和下载实现示例。

## 接口规范

### 1. 文件上传接口

**请求方式：** `POST /api/upload`

**请求格式：** `multipart/form-data`

**请求参数：**
- `file`: 文件（必填）

**响应格式：**
```json
{
  "success": true,
  "message": "上传成功",
  "data": {
    "filename": "唯一文件名",
    "originalname": "原始文件名",
    "mimetype": "文件MIME类型",
    "size": 文件大小（字节）,
    "path": "/api/download/唯一文件名"
  }
}
```

**错误响应：**
```json
{
  "success": false,
  "message": "错误信息"
}
```

### 2. 文件下载接口

**请求方式：** `GET /api/download/:filename`

**响应：** 文件流

**错误响应：**
- 404: 文件不存在
- 500: 服务器错误

## 实现示例

### Node.js + Express
- 文件：`nodejs-express.js`
- 运行：`node nodejs-express.js`
- 端口：3000

### Python + Flask
- 文件：`python-flask.py`
- 运行：`python python-flask.py`
- 端口：5000

### Java + Spring Boot
- 文件：`java-springboot.md`
- 按照文档中的代码实现

## 重要配置

### 1. CORS 跨域配置
确保服务端允许跨域请求，uniapp客户端才能正常访问。

### 2. 文件大小限制
根据实际需求设置合理的文件大小限制（建议50MB以内）。

### 3. 文件存储
- **存储路径**: `/usr/local/easydowload`（所有示例已配置）
- 开发环境：可以存储在本地目录
- 生产环境：建议使用云存储（OSS、S3等）或分布式文件系统

#### 目录权限设置
在Linux服务器上，需要设置目录权限以确保服务可以正常读写：

```bash
# 创建目录
sudo mkdir -p /usr/local/easydowload

# 设置目录权限（755：所有者可读写执行，组和其他用户可读执行）
sudo chmod 755 /usr/local/easydowload

# 设置目录所有者（根据您的服务运行用户）
# 例如 Node.js 使用 node 用户：
sudo chown -R node:node /usr/local/easydowload

# 例如 Python/Flask 使用 www-data 用户：
sudo chown -R www-data:www-data /usr/local/easydowload

# 例如 Java/Tomcat 使用 tomcat 用户：
sudo chown -R tomcat:tomcat /usr/local/easydowload
```

也可以使用提供的脚本：
```bash
sudo bash setup-permissions.sh
```

### 4. 安全性考虑

#### 文件类型验证
```javascript
// 只允许特定类型的文件
const allowedTypes = ['image/jpeg', 'image/png', 'application/pdf'];
if (!allowedTypes.includes(file.mimetype)) {
  return res.status(400).json({ success: false, message: '不支持的文件类型' });
}
```

#### 文件大小限制
```javascript
// 限制单个文件大小
limits: {
  fileSize: 10 * 1024 * 1024 // 10MB
}
```

#### 文件名安全处理
```javascript
// 防止路径遍历攻击
const filename = path.basename(req.params.filename);
```

#### 身份验证
```javascript
// 添加JWT或Session验证
app.use('/api/upload', authenticateToken);
```

## 云存储方案（推荐生产环境使用）

### 阿里云OSS示例（Node.js）

```javascript
const OSS = require('ali-oss');

const client = new OSS({
  region: 'oss-cn-hangzhou',
  accessKeyId: 'your-access-key-id',
  accessKeySecret: 'your-access-key-secret',
  bucket: 'your-bucket-name'
});

app.post('/api/upload', upload.single('file'), async (req, res) => {
  try {
    const result = await client.put(req.file.originalname, req.file.path);
    res.json({
      success: true,
      data: {
        url: result.url,
        path: result.name
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

### 腾讯云COS示例（Node.js）

```javascript
const COS = require('cos-nodejs-sdk-v5');

const cos = new COS({
  SecretId: 'your-secret-id',
  SecretKey: 'your-secret-key'
});

app.post('/api/upload', upload.single('file'), async (req, res) => {
  try {
    const result = await cos.putObject({
      Bucket: 'your-bucket-name',
      Region: 'ap-guangzhou',
      Key: req.file.originalname,
      Body: fs.createReadStream(req.file.path)
    });
    res.json({
      success: true,
      data: {
        url: result.Location
      }
    });
  } catch (error) {
    res.status(500).json({ success: false, message: error.message });
  }
});
```

## 测试接口

### 使用 curl 测试上传
```bash
curl -X POST http://localhost:3000/api/upload \
  -F "file=@/path/to/your/file.jpg"
```

### 使用 Postman 测试
1. 选择 POST 方法
2. URL: `http://localhost:3000/api/upload`
3. Body 选择 form-data
4. Key 选择 file，类型选择 File
5. Value 选择要上传的文件
6. 发送请求

## 常见问题

### 1. 跨域问题
确保服务端配置了CORS，允许uniapp的域名访问。

### 2. 文件大小限制
检查服务端和nginx（如有）的文件大小限制配置。

### 3. 文件路径问题
确保上传目录有写入权限，下载路径正确。

**重要**: 如果使用 `/usr/local/easydowload` 目录，请确保：
1. 目录已创建：`sudo mkdir -p /usr/local/easydowload`
2. 目录权限正确：`sudo chmod 755 /usr/local/easydowload`
3. 目录所有者正确：`sudo chown -R <服务运行用户>:<组> /usr/local/easydowload`
4. 服务运行用户有读写权限

如果遇到权限错误，检查服务运行用户：
```bash
# Node.js (PM2)
ps aux | grep node

# Python (systemd)
systemctl status your-service

# Java (systemd)
systemctl status your-service
```

### 4. 中文文件名乱码
确保响应头设置了正确的编码：
```javascript
res.setHeader('Content-Disposition', 
  `attachment; filename*=UTF-8''${encodeURIComponent(filename)}`);
```

## 下一步

1. 根据您的技术栈选择合适的示例代码
2. 修改服务器地址配置（在 `utils/fileTransfer.js` 中）
3. 部署服务端代码
4. 测试文件上传和下载功能

