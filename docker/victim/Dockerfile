FROM ubuntu:22.04

# Evitar prompts interativos durante instalação
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=America/Sao_Paulo

# Atualizar sistema e instalar Apache + PHP
RUN apt-get update && apt-get install -y \
    apache2 \
    php \
    libapache2-mod-php \
    php-cli \
    php-common \
    curl \
    vim \
    net-tools \
    iputils-ping \
    tcpdump \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Habilitar módulos Apache
RUN a2enmod rewrite php8.1

# Criar diretório para logs de tentativas
RUN mkdir -p /tmp && chmod 777 /tmp

# Configurar Apache para HTTP (sem HTTPS por padrão - vulnerável)
RUN echo "ServerName localhost" >> /etc/apache2/apache2.conf

# Configurar log personalizado
RUN echo 'LogFormat "%h %l %u %t \"%r\" %>s %b \"%{Referer}i\" \"%{User-Agent}i\"" combined' >> /etc/apache2/apache2.conf

# Expor portas
EXPOSE 80 443

# Copiar site vulnerável
COPY site/ /var/www/html/

# Dar permissões corretas
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# Script de inicialização
RUN echo '#!/bin/bash\n\
echo "[INFO] Iniciando Apache..."\n\
service apache2 start\n\
echo "[INFO] Apache iniciado na porta 80"\n\
echo "[INFO] Site disponível em http://172.20.0.20"\n\
echo "[INFO] Logs em /var/log/apache2/access.log"\n\
tail -f /var/log/apache2/access.log\n\
' > /start.sh && chmod +x /start.sh

# Comando padrão
CMD ["/start.sh"]
