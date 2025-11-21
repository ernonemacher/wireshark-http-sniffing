#!/bin/bash

# Script de Configuração do Site Vulnerável
# Configura o Apache para servir a aplicação HTTP

set -e

echo "=========================================="
echo "Configuração do Site Vulnerável"
echo "=========================================="
echo ""

# Verificar se está executando como root
if [ "$EUID" -ne 0 ]; then 
    echo "ERRO: Este script deve ser executado como root (use sudo)"
    exit 1
fi

# Diretório atual do script
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Diretório do Apache
APACHE_DIR="/var/www/html"

echo "[1/5] Limpando diretório do Apache..."
rm -f $APACHE_DIR/index.html
rm -f $APACHE_DIR/index.php

echo "[2/5] Copiando arquivos do site..."
cp $SCRIPT_DIR/index.html $APACHE_DIR/
cp $SCRIPT_DIR/login.php $APACHE_DIR/

echo "[3/5] Configurando permissões..."
chown -R www-data:www-data $APACHE_DIR
chmod -R 755 $APACHE_DIR

# Criar diretório para logs personalizados
mkdir -p /tmp/site-logs
chown www-data:www-data /tmp/site-logs

echo "[4/5] Configurando Apache para HTTP apenas..."

# Criar arquivo de configuração customizado
cat > /etc/apache2/sites-available/site-vulneravel.conf << 'EOF'
<VirtualHost *:80>
    ServerAdmin webmaster@localhost
    DocumentRoot /var/www/html
    
    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
    
    <Directory /var/www/html>
        Options Indexes FollowSymLinks
        AllowOverride None
        Require all granted
    </Directory>
    
    # Desabilitar HTTPS redirect
    # Forçar HTTP apenas (vulnerável propositalmente)
</VirtualHost>
EOF

# Desabilitar site padrão e habilitar o customizado
a2dissite 000-default.conf 2>/dev/null || true
a2ensite site-vulneravel.conf

echo "[5/5] Reiniciando Apache..."
systemctl restart apache2

# Testar configuração
echo ""
echo "=========================================="
echo "Testando configuração..."
echo "=========================================="
sleep 2

if curl -s -o /dev/null -w "%{http_code}" http://localhost | grep -q "200"; then
    echo "✓ Site acessível via HTTP"
else
    echo "✗ Erro ao acessar site"
fi

echo ""
echo "=========================================="
echo "Configuração Concluída!"
echo "=========================================="
echo ""
echo "Site disponível em:"
echo "  - http://localhost"
echo "  - http://$(hostname -I | awk '{print $1}')"
echo ""
echo "Arquivos:"
echo "  - $APACHE_DIR/index.html (página de login)"
echo "  - $APACHE_DIR/login.php (processamento)"
echo ""
echo "Logs:"
echo "  - /var/log/apache2/access.log"
echo "  - /var/log/apache2/error.log"
echo "  - /tmp/login_attempts.log (tentativas de login)"
echo ""
echo "Credenciais de teste:"
echo "  - admin / Admin@2024"
echo "  - funcionario1 / senha123"
echo "  - gerente / Gerente@Corporativo"
echo ""
