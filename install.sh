#!/bin/bash
# =============================================================
# ERPNext v15 一键安装脚本
# 适用系统：Ubuntu 22.04 LTS (WSL)
# 作者：github.com/a83986475
# =============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}"
echo "╔══════════════════════════════════════════╗"
echo "║     ERPNext v15 一键安装脚本             ║"
echo "║     Ubuntu 22.04 LTS (WSL)               ║"
echo "╚══════════════════════════════════════════╝"
echo -e "${NC}"

# ─── 步骤 1：更新系统 ────────────────────────────────────────
echo -e "${YELLOW}📦 步骤 1/13：更新系统...${NC}"
sudo apt update && sudo apt upgrade -y

# ─── 步骤 2：安装基础依赖 ────────────────────────────────────
echo -e "${YELLOW}📦 步骤 2/13：安装基础依赖...${NC}"
sudo apt install -y git redis-server mariadb-server mariadb-client \
  pkg-config libmariadb-dev gcc build-essential nano curl \
  python3.11 python3.11-venv python3.11-dev \
  wget gpg ca-certificates wkhtmltopdf python3-pip

# ─── 步骤 3：安装 Node.js 20 ─────────────────────────────────
echo -e "${YELLOW}📦 步骤 3/13：安装 Node.js 20...${NC}"
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo bash -
sudo apt install -y nodejs
echo "Node.js 版本：$(node -v)"

# ─── 步骤 4：安装 Yarn ───────────────────────────────────────
echo -e "${YELLOW}📦 步骤 4/13：安装 Yarn...${NC}"
sudo npm install -g yarn

# ─── 步骤 5：安装 Bench CLI ──────────────────────────────────
echo -e "${YELLOW}📦 步骤 5/13：安装 Bench CLI...${NC}"
sudo -H pip3 install frappe-bench

# 修复 PATH：确保 bench 命令可用
export PATH="$PATH:/usr/local/bin:$HOME/.local/bin"
echo 'export PATH="$PATH:/usr/local/bin:$HOME/.local/bin"' >> ~/.bashrc

echo "Bench 版本：$(bench --version)"

# ─── 步骤 6：初始化 Bench ────────────────────────────────────
echo -e "${YELLOW}📦 步骤 6/13：初始化 Bench（需要几分钟）...${NC}"
bench init frappe-bench --frappe-branch version-15
cd frappe-bench

# ─── 步骤 7：配置 MariaDB ────────────────────────────────────
echo -e "${YELLOW}📦 步骤 7/13：配置 MariaDB（UTF8MB4）...${NC}"
sudo tee /etc/mysql/mariadb.conf.d/99-frappe.cnf > /dev/null <<'EOF'
[mysqld]
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

[mysql]
default-character-set = utf8mb4
EOF

sudo systemctl restart mariadb
echo "MariaDB 已配置并重启"

# ─── 步骤 8：设置 MariaDB 密码 ───────────────────────────────
echo -e "${YELLOW}📦 步骤 8/13：设置 MariaDB root 密码...${NC}"
echo -e "${RED}⚠️  请按提示设置 MariaDB root 密码并记住它，后面步骤要用！${NC}"
sudo mariadb-secure-installation

# ─── 步骤 9：输入密码 ────────────────────────────────────────
echo -e "${YELLOW}"
echo "============================================"
echo "请输入密码"
echo "============================================"
echo -e "${NC}"

echo -n "请输入刚才设置的 MariaDB root 密码："
read -s DB_PASSWORD
echo ""

echo -n "请输入 ERPNext 管理员密码（直接回车默认 admin）："
read -s ADMIN_PASSWORD
echo ""
[ -z "$ADMIN_PASSWORD" ] && ADMIN_PASSWORD="admin"

# ─── 步骤 10：获取 ERPNext ───────────────────────────────────
echo -e "${YELLOW}📦 步骤 10/13：下载 ERPNext v15（需要几分钟）...${NC}"
bench get-app --branch version-15 erpnext

# ─── 步骤 11：创建站点 ───────────────────────────────────────
echo -e "${YELLOW}📦 步骤 11/13：创建站点...${NC}"
bench new-site mysite.localhost \
  --admin-password "$ADMIN_PASSWORD" \
  --mariadb-root-password "$DB_PASSWORD"

# ─── 步骤 12：安装 ERPNext ───────────────────────────────────
echo -e "${YELLOW}📦 步骤 12/13：安装 ERPNext 应用...${NC}"
bench use mysite.localhost
bench --site mysite.localhost install-app erpnext

# ─── 步骤 13：开发者模式 & 清除缓存 ─────────────────────────
echo -e "${YELLOW}📦 步骤 13/13：启用开发者模式并清除缓存...${NC}"
bench --site mysite.localhost set-config developer_mode 1
bench --site mysite.localhost clear-cache

# ─── 完成 ────────────────────────────────────────────────────
echo -e "${GREEN}"
echo "╔══════════════════════════════════════════════╗"
echo "║   ✅  ERPNext v15 安装完成！               ║"
echo "╠══════════════════════════════════════════════╣"
echo "║  访问地址：http://localhost:8000             ║"
echo "║  用户名：  Administrator                     ║"
echo "║  密码：    $ADMIN_PASSWORD"
echo "╠══════════════════════════════════════════════╣"
echo "║  启动命令：                                  ║"
echo "║    cd ~/frappe-bench && bench start          ║"
echo "╚══════════════════════════════════════════════╝"
echo -e "${NC}"
