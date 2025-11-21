FROM kalilinux/kali-rolling:latest

# Evitar prompts interativos
ENV DEBIAN_FRONTEND=noninteractive

# Atualizar sistema e instalar ferramentas de ataque
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    tcpdump \
    nmap \
    netcat-traditional \
    net-tools \
    iputils-ping \
    dnsutils \
    vim \
    git \
    python3 \
    python3-pip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Criar diretório para capturas
RUN mkdir -p /captures && chmod 777 /captures

# Script de verificação
RUN echo '#!/bin/bash\n\
echo "=== Attacker Box - Tools Available ==="\n\
echo ""\n\
echo "Network Tools:"\n\
echo "  - tcpdump (packet capture)"\n\
echo "  - nmap (network scanner)"\n\
echo "  - curl (HTTP client)"\n\
echo "  - netcat (TCP/UDP connections)"\n\
echo ""\n\
echo "Target: victim-server (172.20.0.20:80)"\n\
echo ""\n\
echo "Examples:"\n\
echo "  tcpdump -i eth0 -w /captures/attack.pcap port 80"\n\
echo "  nmap -sV 172.20.0.20"\n\
echo "  curl http://172.20.0.20"\n\
' > /info.sh && chmod +x /info.sh

WORKDIR /root

CMD ["/bin/bash"]
