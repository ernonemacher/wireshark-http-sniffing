#!/bin/bash

# Script de Configuração - Máquina Atacante Kali Linux
# Trabalho de Segurança da Informação - Sniffing de Tráfego

set -e

echo "=========================================="
echo "Configuração da Máquina Atacante - Kali"
echo "=========================================="
echo ""

# Verificar se está executando como root
if [ "$EUID" -ne 0 ]; then 
    echo "ERRO: Este script deve ser executado como root (use sudo)"
    exit 1
fi

# Atualizar repositórios
echo "[1/5] Atualizando repositórios..."
apt update -y

# Instalar Wireshark (se não estiver instalado)
echo "[2/5] Verificando instalação do Wireshark..."
if ! command -v wireshark &> /dev/null; then
    echo "Instalando Wireshark..."
    DEBIAN_FRONTEND=noninteractive apt install -y wireshark
    
    # Permitir captura sem root
    dpkg-reconfigure -p low wireshark-common
    usermod -a -G wireshark $(logname)
else
    echo "Wireshark já instalado"
fi

# Instalar ferramentas adicionais
echo "[3/5] Instalando ferramentas adicionais..."
apt install -y \
    tcpdump \
    nmap \
    curl \
    net-tools \
    iptables \
    dsniff

# Configurar rede estática
echo "[4/5] Configurando interface de rede..."
cat > /etc/network/interfaces.d/eth0 << 'EOF'
# Configuração para rede interna
auto eth0
iface eth0 inet static
    address 192.168.100.10
    netmask 255.255.255.0
    gateway 192.168.100.1
EOF

echo "Configuração de rede criada"
echo "Para aplicar: sudo ifdown eth0 && sudo ifup eth0"
echo "ATENÇÃO: Ajuste o nome da interface conforme seu sistema"
echo ""

# Criar diretório para capturas
echo "[5/5] Criando diretórios de trabalho..."
mkdir -p /root/capturas
mkdir -p /root/logs
chmod 700 /root/capturas /root/logs

echo ""
echo "=========================================="
echo "Instalação Concluída!"
echo "=========================================="
echo ""
echo "Ferramentas instaladas:"
echo "  ✓ Wireshark"
echo "  ✓ tcpdump"
echo "  ✓ nmap"
echo "  ✓ dsniff"
echo ""
echo "Próximos passos:"
echo "1. Aplicar configuração de rede"
echo "2. Verificar conectividade com vítima: ping 192.168.100.20"
echo "3. Executar: ./captura.sh"
echo ""
echo "Diretórios criados:"
echo "  - /root/capturas (arquivos .pcap)"
echo "  - /root/logs (logs de análise)"
echo ""
