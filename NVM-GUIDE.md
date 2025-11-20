# NVM 安装和使用指南

## 什么是 NVM？

NVM (Node Version Manager) 是 Node.js 的版本管理工具，允许您：
- 安装多个 Node.js 版本
- 在不同版本之间切换
- 为不同项目使用不同版本

## 快速安装

### 方法1: 使用安装脚本（推荐）

```bash
cd server-examples
chmod +x install-nvm.sh
bash install-nvm.sh
```

### 方法2: 手动安装

```bash
# 使用 curl
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash

# 或使用 wget
wget -qO- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
```

### 3. 使配置生效

```bash
# 重新加载 shell 配置
source ~/.bashrc

# 或直接加载 nvm
source ~/.nvm/nvm.sh
```

### 4. 验证安装

```bash
nvm --version
```

应该输出类似：`0.39.7`

## 安装 Node.js

### 安装最新 LTS 版本（推荐）

```bash
# 安装最新的 LTS 版本
nvm install --lts

# 使用 LTS 版本
nvm use --lts

# 设置为默认版本
nvm alias default node
```

### 安装特定版本

```bash
# 安装 Node.js 18.x
nvm install 18

# 安装 Node.js 20.x
nvm install 20

# 使用特定版本
nvm use 18
```

### 查看可用版本

```bash
# 查看所有可用版本
nvm ls-remote

# 查看已安装的版本
nvm ls
```

## 常用命令

### 版本管理

```bash
# 查看当前版本
nvm current

# 查看所有已安装版本
nvm ls

# 切换到指定版本
nvm use 18

# 设置默认版本
nvm alias default 18

# 卸载指定版本
nvm uninstall 14
```

### 查看版本信息

```bash
# 查看 Node.js 版本
node --version
# 或
node -v

# 查看 npm 版本
npm --version
# 或
npm -v
```

## 完整部署流程

### 1. 安装 NVM

```bash
# 使用安装脚本
cd server-examples
chmod +x install-nvm.sh
bash install-nvm.sh

# 使配置生效
source ~/.bashrc
```

### 2. 安装 Node.js

```bash
# 安装 LTS 版本
nvm install --lts

# 使用 LTS 版本
nvm use --lts

# 设置为默认版本
nvm alias default node

# 验证安装
node --version
npm --version
```

### 3. 安装项目依赖

```bash
cd server-examples
npm install express multer cors
```

### 4. 安装 PM2

```bash
npm install -g pm2
```

### 5. 启动服务

```bash
# 创建日志目录
mkdir -p logs

# 启动服务
pm2 start ecosystem.config.js

# 保存进程列表
pm2 save

# 设置开机自启
pm2 startup
```

## 常见问题

### 1. 命令未找到：nvm: command not found

**解决方法：**

```bash
# 方法1: 重新加载配置
source ~/.bashrc

# 方法2: 手动加载
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# 方法3: 检查 .bashrc 或 .zshrc 是否包含 nvm 配置
cat ~/.bashrc | grep nvm
```

如果配置不存在，手动添加到 `~/.bashrc`：

```bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
```

### 2. 新终端窗口 nvm 不可用

**解决方法：**

确保 `~/.bashrc` 或 `~/.zshrc` 包含 nvm 配置，然后：

```bash
source ~/.bashrc
```

### 3. 权限问题

如果遇到权限错误，检查目录权限：

```bash
# 检查 nvm 目录权限
ls -la ~/.nvm

# 修复权限（如果需要）
chmod -R 755 ~/.nvm
```

### 4. 网络问题（无法下载 Node.js）

**解决方法：**

```bash
# 使用国内镜像（如果在中国）
export NVM_NODEJS_ORG_MIRROR=https://npm.taobao.org/mirrors/node
nvm install --lts

# 或使用代理
export http_proxy=http://your-proxy:port
export https_proxy=http://your-proxy:port
nvm install --lts
```

### 5. 安装速度慢

**解决方法：**

```bash
# 使用淘宝镜像
export NVM_NODEJS_ORG_MIRROR=https://npm.taobao.org/mirrors/node
nvm install --lts
```

## 在不同用户下使用

### 为特定用户安装

每个用户需要单独安装 nvm：

```bash
# 切换到目标用户
su - username

# 安装 nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash

# 使配置生效
source ~/.bashrc
```

### 系统级安装（不推荐）

NVM 设计为每个用户独立安装，不建议系统级安装。

## 卸载 NVM

```bash
# 删除 nvm 目录
rm -rf ~/.nvm

# 从 .bashrc 或 .zshrc 中删除 nvm 相关配置
# 编辑 ~/.bashrc，删除以下行：
# export NVM_DIR="$HOME/.nvm"
# [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
# [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# 重新加载配置
source ~/.bashrc
```

## 版本切换示例

```bash
# 查看已安装版本
nvm ls

# 输出示例：
#     v16.20.0
#     v18.17.0
# ->  v20.5.0
#     default -> 20.5.0

# 切换到 v18
nvm use 18

# 切换到 v20
nvm use 20

# 设置默认版本
nvm alias default 20
```

## 项目级版本管理

### 创建 .nvmrc 文件

在项目根目录创建 `.nvmrc` 文件：

```bash
cd server-examples
echo "20" > .nvmrc
```

### 自动切换版本

```bash
# 进入项目目录时自动切换
nvm use

# 或在 .bashrc 中添加（自动切换）
# cd() { builtin cd "$@"; [ -f .nvmrc ] && nvm use; }
```

## 验证安装

完成安装后，验证环境：

```bash
# 检查 nvm
nvm --version

# 检查 Node.js
node --version

# 检查 npm
npm --version

# 检查全局包安装位置
npm config get prefix
```

## 下一步

安装完 NVM 和 Node.js 后，继续：

1. 安装项目依赖：`npm install`
2. 安装 PM2：`npm install -g pm2`
3. 启动服务：`pm2 start ecosystem.config.js`

详细说明请查看 `PM2-GUIDE.md` 和 `QUICK-START.md`

