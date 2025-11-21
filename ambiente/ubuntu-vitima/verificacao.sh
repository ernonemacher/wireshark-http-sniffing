#!/bin/bash

# Script de Verificação - Máquina Vítima
# Verifica se todos os componentes estão funcionando corretamente

echo "=========================================="
echo "Verificação do Ambiente - Máquina Vítima"
echo "=========================================="
echo ""

# Cores para output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

check_service() {
    local service=$1
    if systemctl is-active --quiet $service; then
        echo -e "${GREEN}[OK]${NC} $service está rodando"
        return 0
    else
        echo -e "${RED}[ERRO]${NC} $service não está rodando"
        return 1
    fi
}

check_port() {
    local port=$1
    local service=$2
    if netstat -tuln | grep -q ":$port "; then
        echo -e "${GREEN}[OK]${NC} Porta $port ($service) está aberta"
        return 0
    else
        echo -e "${RED}[ERRO]${NC} Porta $port ($service) não está aberta"
        return 1
    fi
}

check_file() {
    local file=$1
    if [ -f "$file" ]; then
        echo -e "${GREEN}[OK]${NC} Arquivo existe: $file"
        return 0
    else
        echo -e "${RED}[ERRO]${NC} Arquivo não encontrado: $file"
        return 1
    fi
}

# Verificar serviços
echo "1. Verificando serviços..."
check_service apache2
echo ""

# Verificar portas
echo "2. Verificando portas..."
check_port 80 "HTTP"
echo ""

# Verificar arquivos do site
echo "3. Verificando arquivos do site..."
check_file "/var/www/html/index.html"
check_file "/var/www/html/login.php"
echo ""

# Verificar configuração de rede
echo "4. Configuração de rede:"
ip addr show | grep "inet " | grep -v "127.0.0.1"
echo ""

# Testar acesso HTTP local
echo "5. Testando acesso HTTP local..."
if curl -s -o /dev/null -w "%{http_code}" http://localhost | grep -q "200"; then
    echo -e "${GREEN}[OK]${NC} Servidor HTTP respondendo"
else
    echo -e "${RED}[ERRO]${NC} Servidor HTTP não está respondendo"
fi
echo ""

# Verificar logs
echo "6. Últimas entradas do log de acesso:"
if [ -f /var/log/apache2/access.log ]; then
    tail -n 5 /var/log/apache2/access.log
else
    echo -e "${YELLOW}[AVISO]${NC} Log de acesso não encontrado"
fi
echo ""

# Verificar logs de erro
echo "7. Últimas entradas do log de erro:"
if [ -f /var/log/apache2/error.log ]; then
    tail -n 5 /var/log/apache2/error.log
else
    echo -e "${YELLOW}[AVISO]${NC} Log de erro não encontrado"
fi
echo ""

echo "=========================================="
echo "Verificação Concluída"
echo "=========================================="
echo ""
echo "Se todos os itens estão [OK], o ambiente está pronto."
echo "Acesse de outra máquina: http://$(hostname -I | awk '{print $1}')"
echo ""
