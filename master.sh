#!/bin/bash
#
# master.sh — Provisionamento do nó Manager (Docker Swarm)
# Executado automaticamente pelo Vagrant na VM "master"
#

set -e  # Interrompe o script se qualquer comando falhar

echo "============================================"
echo " [MASTER] Iniciando provisionamento..."
echo "============================================"

# ---------------------------------------------------------------
# 1. Atualização dos pacotes do sistema
# ---------------------------------------------------------------
echo "[MASTER] Atualizando pacotes..."
apt-get update -y
apt-get upgrade -y

# ---------------------------------------------------------------
# 2. Instalação do Docker
# ---------------------------------------------------------------
echo "[MASTER] Instalando Docker..."

# Dependências para adicionar repositórios HTTPS
apt-get install -y \
  apt-transport-https \
  ca-certificates \
  curl \
  gnupg \
  lsb-release

# Chave GPG oficial do Docker
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Repositório estável do Docker
echo \
  "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io

# Garante que o serviço Docker inicie com o sistema
systemctl enable docker
systemctl start docker

echo "[MASTER] Docker instalado com sucesso: $(docker --version)"

# ---------------------------------------------------------------
# 3. Inicialização do Docker Swarm
#    --advertise-addr: IP fixo do master na rede privada
# ---------------------------------------------------------------
MASTER_IP="192.168.50.10"

echo "[MASTER] Inicializando Swarm no IP ${MASTER_IP}..."
docker swarm init --advertise-addr "${MASTER_IP}"

# ---------------------------------------------------------------
# 4. Persistência do token de Worker
#    A pasta /vagrant é o diretório compartilhado (synced folder)
#    entre o host e todas as VMs — os workers leem este arquivo.
# ---------------------------------------------------------------
TOKEN_FILE="/vagrant/worker_token"

echo "[MASTER] Salvando token de worker em ${TOKEN_FILE}..."
docker swarm join-token -q worker > "${TOKEN_FILE}"

echo "============================================"
echo " [MASTER] Swarm inicializado com sucesso!"
echo " Token salvo em: ${TOKEN_FILE}"
echo "============================================"
docker node ls
