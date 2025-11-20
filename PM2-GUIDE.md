# PM2 部署指南

## 什么是 PM2？

PM2 是 Node.js 应用的进程管理器，提供以下功能：
- 自动重启应用（崩溃时）
- 日志管理
- 性能监控
- 集群模式（多进程）
- 开机自启

## 安装 PM2

```bash
npm install -g pm2
```

## 快速启动

### 方法1: 使用配置文件（推荐）

```bash
cd server-examples
pm2 start ecosystem.config.js
```

### 方法2: 使用启动脚本

```bash
cd server-examples
chmod +x pm2-start.sh
bash pm2-start.sh
```

### 方法3: 直接启动

```bash
cd server-examples
pm2 start nodejs-express.js --name easydownload-server
```

## 常用命令

### 查看服务状态

```bash
pm2 status
pm2 list
```

### 查看日志

```bash
# 查看所有日志
pm2 logs easydownload-server

# 查看最近100行日志
pm2 logs easydownload-server --lines 100

# 实时查看日志
pm2 logs easydownload-server --lines 0

# 清空日志
pm2 flush easydownload-server
```

### 服务管理

```bash
# 重启服务
pm2 restart easydownload-server

# 停止服务
pm2 stop easydownload-server

# 删除服务
pm2 delete easydownload-server

# 重载服务（零停机重启）
pm2 reload easydownload-server
```

### 监控

```bash
# 实时监控（CPU、内存）
pm2 monit

# 查看详细信息
pm2 show easydownload-server

# 查看进程信息
pm2 info easydownload-server
```

## 开机自启

### 1. 保存当前进程列表

```bash
pm2 save
```

### 2. 生成开机自启脚本

```bash
pm2 startup
```

这会输出一个命令，类似：
```bash
sudo env PATH=$PATH:/usr/bin /usr/lib/node_modules/pm2/bin/pm2 startup systemd -u your-user --hp /home/your-user
```

复制并执行这个命令。

### 3. 验证

```bash
# 重启服务器
sudo reboot

# 重启后检查服务是否自动启动
pm2 status
```

## 集群模式（多进程）

如果需要提高性能，可以使用集群模式：

编辑 `ecosystem.config.js`：

```javascript
module.exports = {
  apps: [{
    name: 'easydownload-server',
    script: './nodejs-express.js',
    instances: 'max', // 使用所有CPU核心
    exec_mode: 'cluster', // 集群模式
    // ... 其他配置
  }]
};
```

然后重启：

```bash
pm2 restart ecosystem.config.js
```

## 日志管理

### 日志位置

- 错误日志: `./logs/err.log`
- 输出日志: `./logs/out.log`
- 合并日志: `./logs/combined.log`

### 日志轮转

安装 pm2-logrotate：

```bash
pm2 install pm2-logrotate
pm2 set pm2-logrotate:max_size 10M
pm2 set pm2-logrotate:retain 7
pm2 set pm2-logrotate:compress true
```

## 性能监控

### 查看资源使用

```bash
pm2 monit
```

### 查看详细信息

```bash
pm2 show easydownload-server
```

输出包括：
- 进程ID
- 运行时间
- CPU使用率
- 内存使用
- 重启次数
- 日志路径

## 环境变量

### 在配置文件中设置

编辑 `ecosystem.config.js`：

```javascript
env: {
  NODE_ENV: 'production',
  PORT: 3400,
  UPLOAD_DIR: '/usr/local/easydowload'
}
```

### 启动时设置

```bash
pm2 start ecosystem.config.js --env production
```

## 故障排查

### 1. 服务无法启动

```bash
# 查看详细错误信息
pm2 logs easydownload-server --err

# 检查端口是否被占用
netstat -tulpn | grep 3400
lsof -i :3400
```

### 2. 服务频繁重启

```bash
# 查看重启原因
pm2 logs easydownload-server --lines 100

# 检查内存使用
pm2 monit
```

### 3. 日志文件过大

```bash
# 清空日志
pm2 flush easydownload-server

# 安装日志轮转
pm2 install pm2-logrotate
```

### 4. 端口冲突

如果3400端口被占用，可以：

1. 修改 `nodejs-express.js` 中的端口
2. 或使用环境变量：

```bash
PORT=3401 pm2 start ecosystem.config.js
```

## 完整部署流程

```bash
# 1. 进入项目目录
cd server-examples

# 2. 安装依赖
npm install

# 3. 创建日志目录
mkdir -p logs

# 4. 创建存储目录
sudo mkdir -p /usr/local/easydowload
sudo chmod 755 /usr/local/easydowload
sudo chown -R www:www /usr/local/easydowload

# 5. 启动服务
pm2 start ecosystem.config.js

# 6. 保存进程列表
pm2 save

# 7. 设置开机自启
pm2 startup
# 执行输出的命令

# 8. 查看状态
pm2 status
pm2 logs easydownload-server
```

## 更新服务

```bash
# 1. 停止服务
pm2 stop easydownload-server

# 2. 更新代码（git pull 或其他方式）

# 3. 安装新依赖（如有）
npm install

# 4. 重启服务
pm2 restart easydownload-server

# 或使用重载（零停机）
pm2 reload easydownload-server
```

## 卸载 PM2

```bash
# 停止所有服务
pm2 stop all
pm2 delete all

# 卸载 PM2
npm uninstall -g pm2

# 删除开机自启
pm2 unstartup
```

## 配置文件说明

`ecosystem.config.js` 主要配置项：

- `name`: 应用名称
- `script`: 启动脚本路径
- `instances`: 实例数量（1 或 'max'）
- `exec_mode`: 执行模式（'fork' 或 'cluster'）
- `env`: 环境变量
- `error_file`: 错误日志路径
- `out_file`: 输出日志路径
- `watch`: 是否监听文件变化
- `max_memory_restart`: 内存限制
- `autorestart`: 自动重启

## 完成

配置完成后，您的 Node.js 服务将通过 PM2 管理，具备自动重启、日志管理、性能监控等功能。

