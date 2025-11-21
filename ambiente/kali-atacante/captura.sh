#!/bin/bash

# Script de Captura de Tráfego com Wireshark/tcpdump
# Máquina Atacante - Kali Linux

set -e

# Cores para output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "=========================================="
echo "Sistema de Captura de Tráfego HTTP"
echo "=========================================="
echo ""

# Verificar se está executando como root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}ERRO:${NC} Este script deve ser executado como root (use sudo)"
    exit 1
fi

# Detectar interface de rede
echo -e "${BLUE}[INFO]${NC} Detectando interfaces de rede..."
INTERFACE=$(ip route | grep default | awk '{print $5}' | head -n1)

if [ -z "$INTERFACE" ]; then
    echo -e "${YELLOW}[AVISO]${NC} Interface padrão não detectada. Interfaces disponíveis:"
    ip link show | grep -E '^[0-9]+:' | awk '{print $2}' | tr -d ':'
    echo ""
    read -p "Digite o nome da interface (ex: eth0): " INTERFACE
fi

echo -e "${GREEN}[OK]${NC} Interface selecionada: $INTERFACE"
echo ""

# IP da vítima
VITIMA_IP="192.168.100.20"

# Verificar conectividade
echo -e "${BLUE}[INFO]${NC} Verificando conectividade com vítima ($VITIMA_IP)..."
if ping -c 2 $VITIMA_IP &> /dev/null; then
    echo -e "${GREEN}[OK]${NC} Vítima acessível"
else
    echo -e "${YELLOW}[AVISO]${NC} Não foi possível pingar a vítima"
    echo "Verifique se a máquina vítima está ligada e na mesma rede"
    read -p "Deseja continuar mesmo assim? (s/n): " continuar
    if [ "$continuar" != "s" ]; then
        exit 1
    fi
fi
echo ""

# Criar diretório para capturas
CAPTURA_DIR="/root/capturas"
mkdir -p $CAPTURA_DIR

# Nome do arquivo de captura
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
CAPTURA_FILE="$CAPTURA_DIR/captura_http_$TIMESTAMP.pcap"

echo "=========================================="
echo "Opções de Captura"
echo "=========================================="
echo ""
echo "1. Captura com Wireshark (interface gráfica)"
echo "2. Captura com tcpdump (linha de comando)"
echo "3. Captura filtrada apenas HTTP (porta 80)"
echo "4. Captura com filtro de IP da vítima"
echo "5. Informações sobre filtros do Wireshark"
echo ""
read -p "Escolha uma opção (1-5): " opcao

case $opcao in
    1)
        echo ""
        echo -e "${BLUE}[INFO]${NC} Iniciando Wireshark..."
        echo "Instruções:"
        echo "  1. Selecione a interface: $INTERFACE"
        echo "  2. Use filtro: http or tcp.port == 80"
        echo "  3. Clique em 'Start Capturing'"
        echo ""
        wireshark &
        ;;
    
    2)
        echo ""
        echo -e "${BLUE}[INFO]${NC} Iniciando captura com tcpdump..."
        echo "Arquivo: $CAPTURA_FILE"
        echo "Interface: $INTERFACE"
        echo ""
        echo -e "${YELLOW}Pressione Ctrl+C para interromper a captura${NC}"
        echo ""
        tcpdump -i $INTERFACE -w $CAPTURA_FILE -v
        ;;
    
    3)
        echo ""
        echo -e "${BLUE}[INFO]${NC} Iniciando captura filtrada (porta 80)..."
        echo "Arquivo: $CAPTURA_FILE"
        echo "Interface: $INTERFACE"
        echo "Filtro: port 80"
        echo ""
        echo -e "${YELLOW}Pressione Ctrl+C para interromper a captura${NC}"
        echo ""
        tcpdump -i $INTERFACE -w $CAPTURA_FILE -v port 80
        ;;
    
    4)
        echo ""
        echo -e "${BLUE}[INFO]${NC} Iniciando captura filtrada por IP..."
        echo "Arquivo: $CAPTURA_FILE"
        echo "Interface: $INTERFACE"
        echo "Filtro: host $VITIMA_IP and port 80"
        echo ""
        echo -e "${YELLOW}Pressione Ctrl+C para interromper a captura${NC}"
        echo ""
        tcpdump -i $INTERFACE -w $CAPTURA_FILE -v "host $VITIMA_IP and port 80"
        ;;
    
    5)
        cat << 'EOF'

========================================
Filtros Úteis do Wireshark
========================================

FILTROS BÁSICOS:
  http                          - Todo tráfego HTTP
  tcp.port == 80                - Todo tráfego na porta 80
  http.request.method == "POST" - Apenas requisições POST
  http.request.method == "GET"  - Apenas requisições GET

FILTROS POR IP:
  ip.addr == 192.168.100.20     - Todo tráfego de/para este IP
  ip.src == 192.168.100.20      - Apenas tráfego originado deste IP
  ip.dst == 192.168.100.20      - Apenas tráfego destinado a este IP

FILTROS DE CONTEÚDO:
  http contains "senha"         - Pacotes contendo a palavra "senha"
  http contains "login"         - Pacotes contendo "login"
  http.request.uri contains "/login.php" - Requisições ao login.php

FILTROS COMBINADOS:
  http and ip.addr == 192.168.100.20 and tcp.port == 80
  http.request.method == "POST" and http contains "senha"

FILTROS DE CREDENCIAIS:
  http.request.method == "POST" and (http contains "password" or http contains "senha")
  http.cookie or http.authorization

ANÁLISE DE FORMULÁRIOS:
  urlencoded-form                - Dados de formulários
  http.file_data                 - Dados enviados em requisições

========================================

COMO USAR NO WIRESHARK:

1. Digite o filtro na barra de filtros (topo da janela)
2. Pressione Enter
3. Clique com botão direito em pacote > Follow > HTTP Stream
4. Analise o conteúdo completo da comunicação

========================================
EOF
        ;;
    
    *)
        echo -e "${RED}[ERRO]${NC} Opção inválida"
        exit 1
        ;;
esac

echo ""
echo "=========================================="
echo "Captura Finalizada"
echo "=========================================="
echo ""

if [ -f "$CAPTURA_FILE" ]; then
    echo -e "${GREEN}[OK]${NC} Arquivo salvo: $CAPTURA_FILE"
    echo ""
    echo "Análise do arquivo:"
    echo "  - Abrir no Wireshark: wireshark $CAPTURA_FILE"
    echo "  - Ver estatísticas: capinfos $CAPTURA_FILE"
    echo "  - Extrair HTTP: tcpdump -r $CAPTURA_FILE -A | grep -A 10 POST"
    echo ""
fi
