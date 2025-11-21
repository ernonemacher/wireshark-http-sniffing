# Trabalho Prático 2 - Sniffing de Tráfego com Wireshark

Trabalho acadêmico de Segurança da Informação - UTFPR  
**Roteiro Técnico 5**: Análise de Vulnerabilidades em Transmissão de Credenciais HTTP

## 📋 Sobre o Projeto

Este projeto demonstra de forma prática as vulnerabilidades de segurança relacionadas à transmissão de credenciais em texto claro através do protocolo HTTP. Utilizando um ambiente containerizado com Docker, o trabalho simula um cenário real de captura de tráfego de rede e análise de pacotes.

## 🎯 Objetivos

- Demonstrar a captura de credenciais em texto claro usando Wireshark
- Analisar vulnerabilidades de transmissão HTTP insegura
- Identificar CVEs relacionadas (CWE-319, CWE-311)
- Propor medidas de mitigação baseadas em padrões de segurança

## 🛠️ Tecnologias Utilizadas

- **Docker & Docker Compose**: Ambiente containerizado isolado
- **Wireshark 4.6.1**: Análise de pacotes de rede
- **tshark**: Captura de pacotes via linha de comando
- **Apache 2.4.52**: Servidor web vulnerável
- **PHP 8.1**: Backend de autenticação
- **Ubuntu 22.04 LTS**: Sistema operacional do servidor

## 📁 Estrutura do Projeto

```
.
├── README.md                           # Este arquivo
├── Trabalho_Pratico_2.pdf             # Requisitos da atividade
├── docker/
│   ├── docker-compose.yml             # Orquestração dos containers
│   ├── victim/                        # Container do servidor vulnerável
│   │   ├── Dockerfile
│   │   └── site/
│   │       ├── index.html             # Página de login
│   │       └── login.php              # Backend vulnerável
│   └── attacker/                      # Container do atacante
│       └── Dockerfile
├── scripts/
│   └── start-attack.sh                # Script para iniciar ambiente
├── evidencias/
│   └── capturas-reais/                # Evidências da captura
│       ├── captura-login.pcap         # Arquivo de captura Wireshark
│       ├── apache-access.log          # Logs do servidor
│       ├── login-attempts.log         # Tentativas de login
│       ├── print1.png                 # Screenshot 1
│       ├── print2.png                 # Screenshot 2
│       └── demonstracao_sniffer.mp4   # Vídeo demonstrativo
└── relatorio/
    └── RELATORIO-ROTEIRO-5.md         # Relatório técnico completo
```

## 🚀 Como Executar

### Pré-requisitos

- Docker Desktop instalado
- Wireshark instalado (opcional, para análise)
- macOS com ChmodBPF configurado (para captura de pacotes)

### Passo a Passo

1. **Clone o repositório**

```bash
git clone https://github.com/ernonemacher/wireshark-http-sniffing.git
cd wireshark-http-sniffing
```

2. **Inicie o ambiente Docker**

```bash
./scripts/start-attack.sh
```

3. **Acesse a aplicação vulnerável**

```
http://localhost:8888
```

4. **Credenciais de teste**

- Usuário: `admin`
- Senha: `Admin@2024`

5. **Capture o tráfego** (opcional)

```bash
tshark -i lo0 -f "port 8888" -w captura.pcap &
# Faça login no navegador
# Pare a captura com Ctrl+C ou kill
```

6. **Analise os pacotes**

```bash
open -a Wireshark captura.pcap
# Ou use: tshark -r captura.pcap -Y "http.request.method == POST"
```

## 🔍 Vulnerabilidades Demonstradas

| CVE/CWE | Descrição                                                   | CVSS |
| ------- | ----------------------------------------------------------- | ---- |
| CWE-319 | Cleartext Transmission of Sensitive Information             | 9.8  |
| CWE-311 | Missing Encryption of Sensitive Data                        | 7.5  |
| CWE-522 | Insufficiently Protected Credentials                        | 9.8  |
| CWE-523 | Unprotected Transport of Credentials                        | 8.1  |
| CWE-256 | Plaintext Storage of Password                               | 7.5  |
| CWE-916 | Use of Password Hash with Insufficient Computational Effort | 7.5  |

## 🛡️ Medidas de Mitigação Recomendadas

1. **Implementar HTTPS/TLS 1.3**: Criptografia de toda comunicação
2. **HSTS (HTTP Strict Transport Security)**: Forçar uso de HTTPS
3. **Autenticação Multi-Fator (MFA)**: Camada adicional de segurança
4. **IDS/IPS**: Detecção e prevenção de intrusão
5. **Rate Limiting**: Limitar tentativas de login
6. **Hashing bcrypt**: Armazenamento seguro de senhas
7. **Content Security Policy**: Prevenir XSS
8. **Auditoria e Monitoramento**: Logs centralizados
9. **Web Application Firewall (WAF)**: Proteção adicional
10. **Segmentação de Rede**: Isolamento de componentes críticos

## 📊 Evidências

Todas as evidências da execução do trabalho estão disponíveis em `evidencias/capturas-reais/`:

- **captura-login.pcap** (11KB): Captura completa do tráfego HTTP
- **apache-access.log** (2.5KB): Logs de acesso do servidor
- **login-attempts.log** (1.4KB): Registro de tentativas de autenticação
- **print1.png** e **print2.png**: Capturas de tela do Wireshark
- **demonstracao_sniffer.mp4** (13MB): Vídeo da demonstração completa

## 📖 Relatório Completo

O relatório técnico detalhado está disponível em:

- `relatorio/RELATORIO-ROTEIRO-5.md`

O relatório contém:

1. Título do Experimento
2. Objetivo
3. Ferramentas e Ambiente Utilizado
4. Etapas Realizadas (passo a passo detalhado)
5. Evidências
6. Análise Crítica (com CVEs e CVSS)
7. Medidas de Mitigação
8. Conclusão

## ⚠️ Aviso Legal

Este projeto foi desenvolvido **exclusivamente para fins educacionais** no contexto da disciplina de Segurança da Informação da UTFPR.

**IMPORTANTE**:

- Use apenas em ambientes controlados e autorizados
- Não utilize estas técnicas em sistemas sem autorização explícita
- O autor não se responsabiliza por uso indevido deste material

## 👤 Autor

**Erno Nemacher**

- GitHub: [@ernonemacher](https://github.com/ernonemacher)
- Instituição: UTFPR (Universidade Tecnológica Federal do Paraná)

## 📅 Data

Novembro de 2025

## 📄 Licença

Este projeto é disponibilizado para fins educacionais. Todos os direitos reservados.

---

**Disciplina**: Segurança da Informação  
**Trabalho**: Prático 2 - Roteiro Técnico 5  
**Tema**: Sniffing de Tráfego com Wireshark
