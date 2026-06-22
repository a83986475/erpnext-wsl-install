# ERPNext WSL 安装脚本

> 适用系统：**Ubuntu 22.04 / 24.04 LTS（WSL2）**
> 提供两种部署方案，按需选择

---

## 🚀 方案一：Docker 部署（推荐）

> ✅ 支持 Ubuntu 22.04 和 24.04 | 无需 Docker Desktop | 最简单

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/a83986475/erpnext-wsl-install/main/docker-install.sh)
```

安装完成后访问：`http://localhost:8080`
用户名：`Administrator` | 密码：`admin`

### Docker 常用命令

```bash
cd ~/frappe_docker

# 启动
docker compose -f pwd.yml up -d

# 停止
docker compose -f pwd.yml down

# 查看日志
docker compose -f pwd.yml logs -f

# 重启
docker compose -f pwd.yml restart
```

---

## 🔧 方案二：原生安装（开发者）

> ⚠️ 需要 Ubuntu 24.04 LTS | 适合需要二次开发的场景

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/a83986475/erpnext-wsl-install/main/install.sh)
```

安装完成后：
```bash
cd ~/frappe-bench && bench start
```

访问：`http://localhost:8000`
用户名：`Administrator` | 密码：安装时设置

---

## 📊 两种方案对比

| 项目 | 🐳 Docker 方案 | 🔧 原生安装 |
|------|--------------|------------|
| Ubuntu 要求 | **22.04 或 24.04** | 仅 24.04 |
| 安装难度 | ⭐ 极简 | ⭐⭐⭐⭐ |
| 安装时间 | 5-10 分钟 | 30-60 分钟 |
| 访问端口 | 8080 | 8000 |
| 适合场景 | 快速使用、生产 | 开发、定制 |
| 升级维护 | 简单 | 复杂 |

---

## 🖥️ 系统要求

| 项目 | 最低要求 |
|------|----------|
| WSL 版本 | WSL2 |
| 内存 | 4GB（推荐 8GB）|
| 磁盘 | 10GB 可用空间 |
| Docker 方案 | Ubuntu 22.04 或 24.04 |
| 原生方案 | Ubuntu **24.04** |

---

## 🌐 启用中文界面

1. 登录后点击右上角头像 → **My Settings**
2. **Language** → 选择 `中文 (简体)`
3. 点击 **Save** → 刷新页面

---

## ⚠️ 常见问题

### Docker：每次重启 WSL 需重新启动 Docker
```bash
sudo service docker start
```
> 脚本已自动写入 `~/.bashrc`，重新打开终端即可自动启动

### Docker：端口 8080 被占用
```bash
# 修改 pwd.yml 中的端口，例如改为 8081
sed -i 's/8080:8080/8081:8080/' ~/frappe_docker/pwd.yml
docker compose -f ~/frappe_docker/pwd.yml up -d
```

### 原生安装：`bench: command not found`
```bash
export PATH="$PATH:/usr/local/bin:$HOME/.local/bin"
source ~/.bashrc
```

### 原生安装：`1698 Access denied for user 'root'@'localhost'`
```bash
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('你的密码'); FLUSH PRIVILEGES;"
```

---

> Made for WSL2 | ERPNext v16 | Docker Engine or Native Install
