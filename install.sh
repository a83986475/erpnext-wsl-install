#!/bin/bash
# =============================================================
# ERPNext v16 一键安装脚本
# 适用系统：Ubuntu 24.04 LTS (WSL2)
# 依赖：Python 3.14 + Node.js 24 + MariaDB 10.6+
# =============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}"
echo "╔══════════════════════════════════════════╗"
echo "║     ERPNext v16 一键安装脚本             ║"
echo "║     Ubuntu 24.04 LTS (WSL2)              ║"
echo "║     Python 3.14 + Node.js 24             ║"
echo "╚══════════════════════════════════════════╝"
echo -e "${NC}"

# ─── 版本检查 ────────────────────────────────────────────────
if ! command -v lsb_release >/dev/null 2>&1; then
  sudo apt update && sudo apt install -y lsb-release
fi
UBUNTU_VERSION=$(lsb_release -rs)
if [[ "$UBUNTU_VERSION" != 24.04* ]]; then
  echo -e "${RED}"
  echo "╔══════════════════════════════════════════╗"
  echo "║  ⚠️  错误：检测到 Ubuntu ${UBUNTU_VERSION}           ║"
  echo "║  ERPNext v16 需要 Ubuntu 24.04 LTS       ║"
  echo "╠══════════════════════════════════════════╣"
  echo "║  解决方案：                              ║"
  echo "║  1. 卸载旧 WSL：wsl --unregister Ubuntu  ║"
  echo "║  2. 安装新版：wsl --install Ubuntu-24.04 ║"
  echo "╚══════════════════════════════════════════╝"
  echo -e "${NC}"
  exit 1
fi
echo -e "${GREEN}✅ Ubuntu ${UBUNTU_VERSION} 确认，继续安装...${NC}"

# ─── 步骤 1：更新系统 ────────────────────────────────────────
echo -e "${YELLOW}📦 步骤 1/13：更新系统...${NC}"
sudo apt update && sudo apt upgrade -y

# ─── 步骤 2：安装基础依赖 ────────────────────────────────────
echo -e "${YELLOW}📦 步骤 2/13：安装基础依赖...${NC}"
sudo apt install -y \
  git curl wget gnupg ca-certificates \
  build-essential pkg-config nano \
  software-properties-common \
  redis-server \
  mariadb-server mariadb-client libmariadb-dev libmysqlclient-dev \
  xvfb libfontconfig wkhtmltopdf \
  python3-dev python3-pip python3-setuptools python3-venv

# ─── 步骤 3：安装 Python 3.14 ───────────────────────────────
echo -e "${YELLOW}📦 步骤 3/13：安装 Python 3.14...${NC}"
sudo add-apt-repository ppa:deadsnakes/ppa -y
sudo apt update
sudo apt install -y python3.14 python3.14-venv python3.14-dev
echo "Python 版本：$(python3.14 --version)"

# ─── 步骤 4：安装 Node.js 24 ────────────────────────────────
echo -e "${YELLOW}📦 步骤 4/13：安装 Node.js 24...${NC}"
curl -fsSL https://deb.nodesource.com/setup_24.x | sudo bash -
sudo apt install -y nodejs
echo "Node.js 版本：$(node -v)"

# ─── 步骤 5：安装 Yarn ──────────────────────────────────────
echo -e "${YELLOW}📦 步骤 5/13：安装 Yarn...${NC}"
sudo npm install -g yarn

# ─── 步骤 6：安装 Bench CLI ─────────────────────────────────
echo -e "${YELLOW}📦 步骤 6/13：安装 Bench CLI...${NC}"
sudo -H pip3 install frappe-bench --break-system-packages
export PATH="$PATH:/usr/local/bin:$HOME/.local/bin"
echo 'export PATH="$PATH:/usr/local/bin:$HOME/.local/bin"' >> ~/.bashrc
echo "Bench 版本：$(bench --version)"

# ─── 步骤 7：初始化 Bench ───────────────────────────────────
echo -e "${YELLOW}📦 步骤 7/13：初始化 Bench（需要几分钟）...${NC}"
bench init frappe-bench --frappe-branch version-16 --python python3.14
cd ~/frappe-bench

# ─── 步骤 8：配置 MariaDB ───────────────────────────────────
echo -e "${YELLOW}📦 步骤 8/13：配置 MariaDB（UTF8MB4）...${NC}"
sudo tee /etc/mysql/mariadb.conf.d/99-frappe.cnf > /dev/null <<'EOCFG'
[mysqld]
character-set-client-handshake = FALSE
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

[mysql]
default-character-set = utf8mb4
EOCFG
sudo systemctl restart mariadb
echo "MariaDB 已配置并重启"

# ─── 步骤 9：设置 MariaDB 密码 ──────────────────────────────
echo -e "${YELLOW}📦 步骤 9/13：设置 MariaDB root 密码...${NC}"
echo -e "${RED}⚠️  请按提示设置 MariaDB root 密码并记住，后面步骤要用！${NC}"
sudo mariadb-secure-installation

# 修复 root 认证方式（解决 bench new-site 1698 错误）
echo -e "${YELLOW}🔧 修复 MariaDB root 认证方式...${NC}"
echo -n "请输入刚才设置的 MariaDB root 密码："
read -s DB_PASSWORD
echo ""
sudo mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password USING PASSWORD('${DB_PASSWORD}'); FLUSH PRIVILEGES;"
echo -e "${GREEN}✅ MariaDB root 认证已修复${NC}"

# ─── 步骤 10：获取 ERPNext ──────────────────────────────────
echo -e "${YELLOW}📦 步骤 10/13：下载 ERPNext v16（需要几分钟）...${NC}"
bench get-app --branch version-16 erpnext

# ─── 步骤 11：输入管理员密码 ────────────────────────────────
echo -n "请输入 ERPNext 管理员密码（直接回车默认 admin）："
read -s ADMIN_PASSWORD
echo ""
[ -z "$ADMIN_PASSWORD" ] && ADMIN_PASSWORD="admin"

# ─── 步骤 12：创建站点 & 安装 ERPNext ───────────────────────
echo -e "${YELLOW}📦 步骤 12/13：创建站点...${NC}"
bench new-site mysite.localhost \
  --admin-password "$ADMIN_PASSWORD" \
  --mariadb-root-password "$DB_PASSWORD"
bench use mysite.localhost
echo -e "${YELLOW}📦 步骤 13/13：安装 ERPNext 应用...${NC}"
bench --site mysite.localhost install-app erpnext
bench --site mysite.localhost set-config developer_mode 1
bench --site mysite.localhost clear-cache

# ─── 完成 ────────────────────────────────────────────────────
echo -e "${GREEN}"
echo "╔══════════════════════════════════════════════╗"
echo "║   ✅  ERPNext v16 安装完成！               ║"
echo "╠══════════════════════════════════════════════╣"
echo "║  访问地址：http://localhost:8000             ║"
echo "║  用户名：  Administrator                     ║"
echo "║  密码：    $ADMIN_PASSWORD"
echo "╠══════════════════════════════════════════════╣"
echo "║  启动命令：                                  ║"
echo "║    cd ~/frappe-bench && bench start          ║"
echo "╚══════════════════════════════════════════════╝"
echo -e "${NC}"
