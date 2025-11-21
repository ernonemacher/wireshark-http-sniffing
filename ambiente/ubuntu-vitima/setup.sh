#!/bin/bash

# Script de Configuração - Máquina Vítima Ubuntu
# Trabalho de Segurança da Informação - Sniffing de Tráfego
# Este script configura o ambiente completo da máquina vítima

set -e

echo "=========================================="
echo "Configuração da Máquina Vítima - Ubuntu"
echo "=========================================="
echo ""

# Verificar se está executando como root
if [ "$EUID" -ne 0 ]; then 
    echo "ERRO: Este script deve ser executado como root (use sudo)"
    exit 1
fi

# Atualizar repositórios
echo "[1/6] Atualizando repositórios do sistema..."
apt update -y

# Instalar Apache2
echo "[2/6] Instalando Apache2..."
apt install -y apache2

# Instalar PHP
echo "[3/6] Instalando PHP e módulos necessários..."
apt install -y php libapache2-mod-php php-mysql

# Habilitar módulos do Apache
echo "[4/6] Habilitando módulos do Apache..."
a2enmod php7.4 2>/dev/null || a2enmod php7.3 2>/dev/null || a2enmod php

# Configurar rede estática (opcional - descomentar se necessário)
echo "[5/6] Configurando interface de rede..."
# Esta configuração pode variar dependendo da versão do Ubuntu
# Ubuntu 18.04+ usa netplan, Ubuntu 16.04 usa /etc/network/interfaces

# Criar arquivo de configuração netplan
cat > /etc/netplan/01-netcfg.yaml << 'EOF'
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: no
      addresses:
        - 192.168.100.20/24
      gateway4: 192.168.100.1
      nameservers:
        addresses:
          - 8.8.8.8
          - 8.8.4.4
EOF

echo "Configuração de rede criada. Para aplicar, execute: sudo netplan apply"
echo "ATENÇÃO: Ajuste o nome da interface (enp0s3) conforme seu sistema"
echo ""

# Configurar firewall para permitir HTTP
echo "[6/6] Configurando firewall..."
ufw allow 80/tcp
ufw allow 22/tcp
echo "y" | ufw enable 2>/dev/null || true

# Verificar status dos serviços
echo ""
echo "=========================================="
echo "Verificando serviços instalados..."
echo "=========================================="
systemctl status apache2 --no-pager || true
echo ""

# Informações finais
echo "=========================================="
echo "Instalação Concluída!"
echo "=========================================="
echo ""
echo "Próximos passos:"
echo "1. Aplicar configuração de rede: sudo netplan apply"
echo "2. Verificar IP: ip addr show"
echo "3. Executar: ./site-vulneravel/config-apache.sh"
echo "4. Testar acesso: http://192.168.100.20"
echo ""
echo "Diretório web: /var/www/html"
echo "Logs do Apache: /var/log/apache2/"
echo ""
