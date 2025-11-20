/**
 * PM2 配置文件
 * 使用方法: pm2 start ecosystem.config.js
 */

module.exports = {
  apps: [{
    name: 'easydownload-server',
    script: './nodejs-express.js',
    instances: 1, // 单实例运行，如需多实例可设置为 'max' 或具体数字
    exec_mode: 'fork', // fork 模式（单实例）或 cluster 模式（多实例）
    
    // 环境变量
    env: {
      NODE_ENV: 'production',
      PORT: 3400
    },
    
    // 开发环境变量
    env_development: {
      NODE_ENV: 'development',
      PORT: 3400
    },
    
    // 日志配置
    error_file: './logs/err.log',
    out_file: './logs/out.log',
    log_file: './logs/combined.log',
    time: true, // 日志添加时间戳
    log_date_format: 'YYYY-MM-DD HH:mm:ss Z',
    merge_logs: true, // 合并日志
    
    // 自动重启配置
    autorestart: true,
    watch: false, // 生产环境建议关闭，开发环境可设置为 true
    max_memory_restart: '500M', // 内存超过500M自动重启
    
    // 进程管理
    min_uptime: '10s', // 最小运行时间
    max_restarts: 10, // 最大重启次数
    restart_delay: 4000, // 重启延迟时间（毫秒）
    
    // 忽略监听的文件（watch模式时）
    ignore_watch: [
      'node_modules',
      'logs',
      '*.log',
      '.git'
    ],
    
    // 实例间负载均衡（cluster模式）
    instance_var: 'INSTANCE_ID'
  }]
};

