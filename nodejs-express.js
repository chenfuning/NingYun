/**
 * Node.js + Express 服务端示例
 * 需要安装依赖：npm install express multer cors
 */

const express = require('express');
const multer = require('multer');
const cors = require('cors');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = 3400;

// 启用CORS，允许跨域请求
app.use(cors());

// 解析JSON请求体
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// 确保上传目录存在
const uploadDir = '/usr/local/easydowload';
if (!fs.existsSync(uploadDir)) {
  try {
    fs.mkdirSync(uploadDir, { recursive: true, mode: 0o755 });
    console.log(`目录已创建: ${uploadDir}`);
  } catch (error) {
    console.error(`创建目录失败: ${error.message}`);
    console.error('请手动创建目录并设置权限: sudo mkdir -p /usr/local/easydowload && sudo chmod 755 /usr/local/easydowload');
    process.exit(1);
  }
}

// 检查目录权限
try {
  fs.accessSync(uploadDir, fs.constants.R_OK | fs.constants.W_OK);
  console.log(`目录权限检查通过: ${uploadDir}`);
} catch (error) {
  console.error(`目录权限不足: ${error.message}`);
  console.error('请设置目录权限: sudo chmod 755 /usr/local/easydowload');
  console.error('请设置目录所有者: sudo chown -R <运行用户>:<组> /usr/local/easydowload');
}

// 配置multer存储
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, uploadDir);
  },
  filename: function (req, file, cb) {
    // 生成唯一文件名：时间戳 + 随机数 + 原始扩展名
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    const ext = path.extname(file.originalname);
    cb(null, file.fieldname + '-' + uniqueSuffix + ext);
  }
});

// 文件过滤器（可选）
const fileFilter = (req, file, cb) => {
  // 允许所有文件类型，您可以根据需要限制
  // 例如只允许图片：
  // if (file.mimetype.startsWith('image/')) {
  //   cb(null, true);
  // } else {
  //   cb(new Error('只允许上传图片文件'), false);
  // }
  cb(null, true);
};

// 配置multer
const upload = multer({
  storage: storage,
  limits: {
    fileSize: 50 * 1024 * 1024 // 限制文件大小为50MB
  },
  fileFilter: fileFilter
});

/**
 * 文件上传接口
 * POST /api/upload
 */
app.post('/api/upload', upload.single('file'), (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: '没有上传文件'
      });
    }

    // 获取请求的协议和主机（支持反向代理）
    // 优先使用 X-Forwarded-Proto（Nginx设置），否则使用 req.protocol
    const protocol = req.get('x-forwarded-proto') || req.protocol || 'http';
    // 优先使用 Host 头（Nginx设置），否则使用默认值
    const host = req.get('host') || 'localhost:3400';
    const baseUrl = `${protocol}://${host}`;
    
    // 返回文件信息
    res.json({
      success: true,
      message: '上传成功',
      data: {
        filename: req.file.filename,
        originalname: req.file.originalname,
        mimetype: req.file.mimetype,
        size: req.file.size,
        path: `/easydownload/api/download/${req.file.filename}`, // 外部访问路径
        downloadUrl: `${baseUrl}/easydownload/api/download/${req.file.filename}` // 完整下载URL
      }
    });
  } catch (error) {
    console.error('上传错误:', error);
    res.status(500).json({
      success: false,
      message: '上传失败: ' + error.message
    });
  }
});

/**
 * 文件下载接口
 * GET /api/download/:filename
 */
app.get('/api/download/:filename', (req, res) => {
  try {
    const filename = req.params.filename;
    const filePath = path.join(uploadDir, filename);

    // 检查文件是否存在
    if (!fs.existsSync(filePath)) {
      return res.status(404).json({
        success: false,
        message: '文件不存在'
      });
    }

    // 设置响应头
    res.setHeader('Content-Disposition', `attachment; filename="${encodeURIComponent(filename)}"`);
    res.setHeader('Content-Type', 'application/octet-stream');

    // 发送文件
    res.sendFile(filePath);
  } catch (error) {
    console.error('下载错误:', error);
    res.status(500).json({
      success: false,
      message: '下载失败: ' + error.message
    });
  }
});

/**
 * 获取文件列表接口（可选）
 * GET /api/files
 */
app.get('/api/files', (req, res) => {
  try {
    const files = fs.readdirSync(uploadDir).map(filename => {
      const filePath = path.join(uploadDir, filename);
      const stats = fs.statSync(filePath);
      // 获取请求的协议和主机（支持反向代理）
      const protocol = req.get('x-forwarded-proto') || req.protocol || 'http';
      const host = req.get('host') || 'localhost:3400';
      const baseUrl = `${protocol}://${host}`;
      
      return {
        filename: filename,
        size: stats.size,
        uploadTime: stats.birthtime,
        downloadUrl: `${baseUrl}/easydownload/api/download/${filename}` // 完整下载URL
      };
    });

    res.json({
      success: true,
      data: files
    });
  } catch (error) {
    console.error('获取文件列表错误:', error);
    res.status(500).json({
      success: false,
      message: '获取文件列表失败: ' + error.message
    });
  }
});

/**
 * 删除文件接口（可选）
 * DELETE /api/files/:filename
 */
app.delete('/api/files/:filename', (req, res) => {
  try {
    const filename = req.params.filename;
    const filePath = path.join(uploadDir, filename);

    if (!fs.existsSync(filePath)) {
      return res.status(404).json({
        success: false,
        message: '文件不存在'
      });
    }

    fs.unlinkSync(filePath);
    res.json({
      success: true,
      message: '删除成功'
    });
  } catch (error) {
    console.error('删除文件错误:', error);
    res.status(500).json({
      success: false,
      message: '删除失败: ' + error.message
    });
  }
});

// 启动服务器
app.listen(PORT, () => {
  console.log(`服务器运行在 http://localhost:${PORT}`);
  console.log(`上传目录: ${uploadDir}`);
});

