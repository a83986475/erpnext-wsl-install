# ERPNext v15 一键安装脚本

> 适用系统：**Ubuntu 22.04 LTS（WSL）**

---

## 🚀 一键安装

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/a83986475/erpnext-wsl-install/main/install.sh)
```

---

## 📋 安装步骤说明

| 步骤 | 内容 |
|------|------|
| 1 | 更新系统 |
| 2 | 安装基础依赖（git, redis, mariadb, python3.11...） |
| 3 | 安装 Node.js 20（通过 NodeSource） |
| 4 | 安装 Yarn |
| 5 | 安装 Bench CLI（自动修复 PATH） |
| 6 | 初始化 Bench（frappe version-15） |
| 7 | 配置 MariaDB（UTF8MB4） |
| 8 | 设置 MariaDB root 密码 |
| 9 | 输入密码（交互式） |
| 10 | 下载 ERPNext v15 |
| 11 | 创建站点 mysite.localhost |
| 12 | 安装 ERPNext 应用 |
| 13 | 启用开发者模式 & 清除缓存 |

---

## ✅ 安装完成后

```bash
# 进入目录
cd ~/frappe-bench

# 启动服务
bench start
```

然后在 **Windows 浏览器** 中访问：

```
http://localhost:8000
用户名：Administrator
密码：你设置的密码（默认 admin）
```

---

## 🌐 启用中文界面

1. 登录后点击右上角头像 → **My Settings**
2. **Language** → 选择 `中文 (简体)`
3. 点击 **Save** → 刷新页面

---

## ⚠️ 常见问题

### `bench: command not found`
```bash
export PATH="$PATH:/usr/local/bin:$HOME/.local/bin"
source ~/.bashrc
```

### MariaDB 无法启动
```bash
sudo systemctl restart mariadb
sudo systemctl status mariadb
```

### Redis 无法启动
```bash
sudo systemctl restart redis-server
sudo systemctl status redis-server
```

---

## 🖥️ 系统要求

| 项目 | 最低要求 |
|------|----------|
| 操作系统 | Ubuntu 22.04 LTS |
| 内存 | 4GB（推荐 8GB） |
| 磁盘 | 10GB 可用空间 |
| WSL 版本 | WSL2 |

---

> Made for WSL2 + Ubuntu 22.04.5 LTS
