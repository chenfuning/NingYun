# Git 安装和使用指南

## 为什么需要 Git？

- NVM 安装脚本需要 Git 来克隆仓库
- Node.js 项目通常使用 Git 进行版本控制
- npm 包管理器可能需要 Git 来安装某些包

## 快速安装

### 方法1: 使用安装脚本（推荐）

```bash
cd server-examples
chmod +x install-git.sh
bash install-git.sh
```

### 方法2: 手动安装

#### Ubuntu/Debian

```bash
sudo apt-get update
sudo apt-get install -y git
```

#### CentOS/RHEL

```bash
sudo yum install -y git
```

#### Fedora

```bash
sudo dnf install -y git
```

#### Alpine Linux

```bash
sudo apk add --no-cache git
```

## 验证安装

```bash
git --version
```

应该输出类似：`git version 2.34.1`

## 配置 Git（可选但推荐）

### 设置用户信息

```bash
# 设置用户名
git config --global user.name "Your Name"

# 设置邮箱
git config --global user.email "your.email@example.com"

# 查看配置
git config --list
```

### 其他常用配置

```bash
# 设置默认编辑器
git config --global core.editor vim

# 设置默认分支名
git config --global init.defaultBranch main

# 设置换行符处理（Windows）
git config --global core.autocrlf true

# 设置换行符处理（Linux/Mac）
git config --global core.autocrlf input
```

## 完整部署流程（包含 Git）

### 1. 安装 Git

```bash
cd server-examples
chmod +x install-git.sh
bash install-git.sh
```

### 2. 安装 NVM

```bash
chmod +x install-nvm.sh
bash install-nvm.sh
source ~/.bashrc
```

### 3. 安装 Node.js

```bash
nvm install --lts
nvm use --lts
nvm alias default node
```

### 4. 安装依赖和启动服务

```bash
npm install express multer cors
npm install -g pm2
pm2 start ecosystem.config.js
```

## 常见问题

### 1. 权限问题

如果遇到权限错误：

```bash
# 检查当前用户权限
whoami

# 使用 sudo 安装
sudo apt-get install git
```

### 2. 网络问题

如果下载慢，可以配置镜像源：

```bash
# Ubuntu/Debian 配置阿里云镜像
sudo sed -i 's/archive.ubuntu.com/mirrors.aliyun.com/g' /etc/apt/sources.list
sudo apt-get update
```

### 3. 版本过旧

如果需要最新版本，可以从源码编译：

```bash
# 安装编译依赖
sudo apt-get install -y make libssl-dev libghc-zlib-dev libcurl4-gnutls-dev libexpat1-dev gettext unzip

# 下载源码
cd /tmp
wget https://github.com/git/git/archive/v2.42.0.tar.gz
tar -xzf v2.42.0.tar.gz
cd git-2.42.0

# 编译安装
make prefix=/usr/local all
sudo make prefix=/usr/local install
```

## Git 基本使用

### 初始化仓库

```bash
git init
```

### 克隆仓库

```bash
git clone https://github.com/user/repo.git
```

### 查看状态

```bash
git status
```

### 添加文件

```bash
git add .
git add filename
```

### 提交更改

```bash
git commit -m "commit message"
```

### 查看提交历史

```bash
git log
git log --oneline
```

## 下一步

安装完 Git 后，继续：

1. 安装 NVM：`bash install-nvm.sh`
2. 安装 Node.js：`nvm install --lts`
3. 安装项目依赖：`npm install`
4. 启动服务：`pm2 start ecosystem.config.js`

详细说明请查看 `NVM-GUIDE.md` 和 `QUICK-START.md`

