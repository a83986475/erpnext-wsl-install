#!/bin/bash
# =============================================================
# ERPNext v16 Docker 一键安装脚本
# 适用系统：Ubuntu 22.04 / 24.04 LTS (WSL2)
# 无需 Docker Desktop，直接安装 Docker Engine
# =============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}"
echo "╔══════════════════════════════════════════════════╗"
echo "║       ERPNext v16 Docker 一键安装脚本           ║"
echo "║       Ubuntu 22.04 / 24.04 (WSL2)               ║"
echo "║       无需 Docker Desktop                        ║"
echo "╚══════════════════════════════════════════════════╝"
echo -e "${NC}"

# ─── 步骤 1：卸载旧版 Docker ─────────────────────────────────
echo -e "${YELLOW}📦 步骤 1/6：清理旧版 Docker...${NC}"
sudo apt remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

# ─── 步骤 2：安装 Docker Engine ──────────────────────────────
echo -e "${YELLOW}📦 步骤 2/6：安装 Docker Engine...${NC}"
sudo apt update
sudo apt install -y ca-certificates curl gnupg lsb-release

sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
  sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin

echo -e "${GREEN}✅ Docker 版本：$(docker --version)${NC}"
echo -e "${GREEN}✅ Docker Compose 版本：$(docker compose version)${NC}"

# ─── 步骤 3：启动 Docker & 免 sudo ───────────────────────────
echo -e "${YELLOW}📦 步骤 3/6：启动 Docker 服务...${NC}"
sudo service docker start
sudo usermod -aG docker $USER

# 写入 .bashrc 开机自启
if ! grep -q 'service docker start' ~/.bashrc; then
  echo '' >> ~/.bashrc
  echo '# 自动启动 Docker（WSL 不支持 systemd 自启）' >> ~/.bashrc
  echo 'sudo service docker start > /dev/null 2>&1' >> ~/.bashrc
fi

# ─── 步骤 4：克隆 frappe_docker ──────────────────────────────
echo -e "${YELLOW}📦 步骤 4/6：克隆 frappe_docker 仓库...${NC}"
if [ -d "$HOME/frappe_docker" ]; then
  echo "frappe_docker 目录已存在，跳过克隆"
  cd ~/frappe_docker
else
  git clone https://github.com/frappe/frappe_docker ~/frappe_docker
  cd ~/frappe_docker
fi

# ─── 步骤 5：启动 ERPNext ─────────────────────────────────────
echo -e "${YELLOW}📦 步骤 5/6：启动 ERPNext（首次拉取镜像约需 5-10 分钟）...${NC}"
newgrp docker <<EODOCKER
cd ~/frappe_docker
docker compose -f pwd.yml up -d
EODOCKER

# ─── 步骤 6：等待启动完成 ────────────────────────────────────
echo -e "${YELLOW}📦 步骤 6/6：等待服务启动（约 60 秒）...${NC}"
for i in $(seq 60 -1 1); do
  printf "\r等待中... ${i}s "
  sleep 1
done
echo ""

# ─── 完成 ────────────────────────────────────────────────────
echo -e "${GREEN}"
echo "╔══════════════════════════════════════════════════╗"
echo "║   ✅  ERPNext v16 Docker 部署完成！             ║"
echo "╠══════════════════════════════════════════════════╣"
echo "║  访问地址：http://localhost:8080                 ║"
echo "║  用户名：  Administrator                         ║"
echo "║  密码：    admin                                 ║"
echo "╠══════════════════════════════════════════════════╣"
echo "║  常用命令：                                      ║"
echo "║    启动：docker compose -f pwd.yml up -d         ║"
echo "║    停止：docker compose -f pwd.yml down          ║"
echo "║    日志：docker compose -f pwd.yml logs -f       ║"
echo "╚══════════════════════════════════════════════════╝"
echo -e "${NC}"
echo -e "${YELLOW}⚠️  请重新打开终端或运行 'newgrp docker' 以使 docker 免 sudo 生效${NC}"
