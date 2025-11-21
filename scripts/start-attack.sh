#!/bin/bash

# Script de Inicialização do Ambiente de Ataque
# Trabalho de Segurança da Informação - UTFPR

set -e

# Cores para output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Banner
echo -e "${BLUE}"
echo "============================================="
echo "   AMBIENTE DE SIMULAÇÃO DE ATAQUE"
echo "   Trabalho de Segurança da Informação"
echo "============================================="
echo -e "${NC}"

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    echo -e "${RED}[ERRO] Docker não está instalado!${NC}"
    echo "Instale com: brew install --cask docker"
    exit 1
fi

# Verificar se Docker está rodando
if ! docker info &> /dev/null; then
    echo -e "${RED}[ERRO] Docker não está rodando!${NC}"
    echo "Inicie o Docker Desktop e tente novamente."
    exit 1
fi

echo -e "${GREEN}[OK] Docker está instalado e rodando${NC}"

# Navegar para diretório docker
cd "$(dirname "$0")/../docker"

echo ""
echo -e "${YELLOW}[INFO] Construindo containers...${NC}"
echo "Isso pode levar alguns minutos na primeira execução."
echo ""

# Construir e iniciar containers
docker-compose up -d --build

# Aguardar containers iniciarem
echo ""
echo -e "${YELLOW}[INFO] Aguardando containers iniciarem...${NC}"
sleep 5

# Verificar status
echo ""
echo -e "${GREEN}[OK] Verificando containers...${NC}"
docker-compose ps

# Verificar conectividade
echo ""
echo -e "${YELLOW}[INFO] Testando conectividade...${NC}"

# Testar vítima
if curl -s http://localhost:8080 > /dev/null; then
    echo -e "${GREEN}✓ Servidor vítima respondendo em http://localhost:8080${NC}"
else
    echo -e "${RED}✗ Erro ao conectar com servidor vítima${NC}"
fi

# Testar container atacante
if docker exec attacker-box ping -c 1 172.20.0.20 &> /dev/null; then
    echo -e "${GREEN}✓ Atacante pode alcançar vítima (172.20.0.20)${NC}"
else
    echo -e "${RED}✗ Atacante não consegue alcançar vítima${NC}"
fi

echo ""
echo -e "${BLUE}=============================================${NC}"
echo -e "${GREEN}AMBIENTE PRONTO!${NC}"
echo -e "${BLUE}=============================================${NC}"
echo ""
echo "URLs de acesso:"
echo "  - Site vulnerável: ${GREEN}http://localhost:8080${NC}"
echo "  - Container vítima: ${GREEN}172.20.0.20${NC}"
echo "  - Container atacante: ${GREEN}172.20.0.10${NC}"
echo ""
echo "Comandos úteis:"
echo "  - Ver logs da vítima:"
echo "    ${YELLOW}docker exec victim-server tail -f /var/log/apache2/access.log${NC}"
echo ""
echo "  - Entrar no container atacante:"
echo "    ${YELLOW}docker exec -it attacker-box bash${NC}"
echo ""
echo "  - Capturar tráfego do atacante:"
echo "    ${YELLOW}docker exec attacker-box tcpdump -i eth0 -w /captures/attack.pcap port 80${NC}"
echo ""
echo "  - Parar ambiente:"
echo "    ${YELLOW}docker-compose down${NC}"
echo ""
echo "Próximos passos:"
echo "  1. Abrir Wireshark: ${YELLOW}sudo wireshark${NC}"
echo "  2. Capturar interface: ${YELLOW}lo0${NC} ou ${YELLOW}en0${NC}"
echo "  3. Filtrar porta: ${YELLOW}port 8080${NC}"
echo "  4. Executar ataques: ${YELLOW}./scripts/capture-traffic.sh${NC}"
echo ""
echo -e "${GREEN}Boa sorte com o trabalho!${NC}"
