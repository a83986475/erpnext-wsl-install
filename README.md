# ERPNext v16 一键安装脚本

> 适用系统：**Ubuntu 24.04 LTS（WSL2）**
> ERPNext v16「Sweet Sixteen」- 性能最强、最稳定版本

---

## 🚀 一键安装

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/a83986475/erpnext-wsl-install/main/install.sh)
```

---

## ⚠️ 系统要求（必读）

| 项目 | 要求 |
|------|------|
| 操作系统 | **Ubuntu 24.04 LTS**（v16 不支持 22.04） |
| Python | **3.14+** |
| Node.js | **24** |
| 内存 | 4GB（推荐 8GB） |
| 磁盘 | 10GB 可用空间 |
| WSL 版本 | WSL2 |

### 如果你是 Ubuntu 22.04，需要先升级：

```powershell
# PowerShell（管理员）中运行：
wsl --unregister Ubuntu
wsl --install Ubuntu-24.04
```

---

## 📋 安装步骤说明

| 步骤 | 内容 |
|------|------|
| 1 | 更新系统 |
| 2 | 安装基础依赖（git, redis, mariadb...） |
| 3 | 安装 **Python 3.14**（通过 deadsnakes PPA） |
| 4 | 安装 **Node.js 24**（通过 NodeSource） |
| 5 | 安装 Yarn |
| 6 | 安装 Bench CLI（自动修复 PATH） |
| 7 | 初始化 Bench（**frappe version-16**） |
| 8 | 配置 MariaDB（UTF8MB4） |
| 9 | 设置 MariaDB root 密码 + **修复 1698 认证问题** |
| 10 | 下载 **ERPNext v16** |
| 11 | 输入管理员密码 |
| 12 | 创建站点 mysite.localhost |
| 13 | 安装 ERPNext 应用 + 开发者模式 |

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

## 🆚 v15 vs v16

| 项目 | v15 | v16 |
|------|-----|-----|
| Ubuntu 要求 | 22.04+ | **24.04+** |
| Python | 3.10+ | **3.14+** |
| Node.js | 20 | **24** |
| 性能 | 标准 | **2x 提升** |
| 安全性 | 标准 | **最高** |

---

## ⚠️ 常见问题

### `bench: command not found`
```bash
export PATH="$PATH:/usr/local/bin:$HOME/.local/bin"
source ~/.bashrc
```

### `1698 Access denied for user 'root'@'localhost'`
```bash
# 修复 MariaDB root 认证方式
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('你的密码'); FLUSH PRIVILEGES;"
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

> Made for WSL2 + Ubuntu 24.04 LTS | ERPNext v16 "Sweet Sixteen"
