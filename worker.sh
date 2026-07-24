#!/bin/bash
#
# worker.sh — Provisionamento dos nós Worker (Docker Swarm)
# Executado automaticamente pelo Vagrant em node01, node02 e node03
#

set -e  # Interrompe o script se qualquer comando falhar

HOSTNAME=$(hostname)

echo "============================================"
echo " [${HOSTNAME}] Iniciando provisionamento..."
echo "============================================"

# ---------------------------------------------------------------
# 1. Atualização dos pacotes do sistema
# ---------------------------------------------------------------
echo "[${HOSTNAME}] Atualizando pacotes..."
apt-get update -y
apt-get upgrade -y

# ---------------------------------------------------------------
# 2. Instalação do Docker
# ---------------------------------------------------------------
echo "[${HOSTNAME}] Instalando Docker..."

apt-get install -y \
  apt-transport-https \
  ca-certificates \
  curl \
  gnupg \
  lsb-release

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

echo \
  "deb [arch=amd64 signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io

systemctl enable docker
systemctl start docker

echo "[${HOSTNAME}] Docker instalado: $(docker --version)"

# ---------------------------------------------------------------
# 3. Aguarda o token gerado pelo Master
#    O provisionamento das VMs pode ocorrer em paralelo;
#    este loop evita race condition com o master.sh
# ---------------------------------------------------------------
TOKEN_FILE="/vagrant/worker_token"
MASTER_IP="192.168.50.10"
MAX_ATTEMPTS=30   # ~5 minutos (30 x 10s)
ATTEMPT=0

echo "[${HOSTNAME}] Aguardando token do Master em ${TOKEN_FILE}..."

while [ ! -f "${TOKEN_FILE}" ]; do
  ATTEMPT=$((ATTEMPT + 1))
  if [ "${ATTEMPT}" -ge "${MAX_ATTEMPTS}" ]; then
    echo "[${HOSTNAME}] ERRO: Timeout aguardando o token do Master."
    exit 1
  fi
  echo "[${HOSTNAME}] Tentativa ${ATTEMPT}/${MAX_ATTEMPTS} — token ainda não disponível. Aguardando 10s..."
  sleep 10
done

WORKER_TOKEN=$(cat "${TOKEN_FILE}")

# ---------------------------------------------------------------
# 4. Ingresso no cluster Swarm como Worker
# ---------------------------------------------------------------
echo "[${HOSTNAME}] Entrando no Swarm em ${MASTER_IP}:2377..."
docker swarm join \
  --token "${WORKER_TOKEN}" \
  "${MASTER_IP}:2377"

echo "============================================"
echo " [${HOSTNAME}] Conectado ao cluster com sucesso!"
echo "============================================"
