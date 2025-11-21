# Roteiro Técnico 5: Sniffing de Tráfego com Wireshark

**Disciplina:** Segurança e Auditoria em Sistemas  
**Professor:** Erinaldo da Silva Pereira  
**Aluno:** Eduardo Nemacher  
**Data:** 21 de novembro de 2025

---

## 1. Título do Experimento

**Captura e Análise de Credenciais em Tráfego HTTP Não Criptografado Utilizando Wireshark**

---

## 2. Objetivo

Demonstrar, em ambiente controlado, a vulnerabilidade de transmissão de dados sensíveis (credenciais de autenticação) através do protocolo HTTP sem criptografia, evidenciando como ferramentas de análise de rede podem capturar e expor essas informações em texto claro. O experimento visa compreender:

- Como funciona a captura de pacotes em rede local
- A diferença entre HTTP e HTTPS em termos de segurança
- Técnicas de análise forense de tráfego de rede
- Riscos associados à transmissão de dados sem criptografia
- Medidas de mitigação e boas práticas de segurança

---

## 3. Ferramentas e Ambiente Utilizado

### 3.1 Ferramentas

| Ferramenta         | Versão | Finalidade                                        |
| ------------------ | ------ | ------------------------------------------------- |
| Wireshark          | 4.6.1  | Análise de tráfego de rede e captura de pacotes   |
| tshark             | 4.6.1  | Captura de pacotes via linha de comando           |
| Docker             | 24.0+  | Virtualização de containers para ambiente isolado |
| Docker Compose     | 2.0+   | Orquestração de múltiplos containers              |
| Apache HTTP Server | 2.4.52 | Servidor web da máquina vítima                    |
| PHP                | 8.1    | Processamento de formulário de login              |
| curl               | 8.7.1  | Cliente HTTP para testes                          |

### 3.2 Ambiente Virtual

**Arquitetura:**

```
┌─────────────────────────────────────────┐
│         macOS Host                      │
│                                         │
│  ┌──────────────────────────────────┐  │
│  │   Docker Network (Bridge)        │  │
│  │   172.20.0.0/16                  │  │
│  │                                  │  │
│  │  ┌────────────────────────────┐ │  │
│  │  │  victim-server             │ │  │
│  │  │  IP: 172.20.0.20           │ │  │
│  │  │  - Ubuntu 22.04 LTS        │ │  │
│  │  │  - Apache 2.4.52           │ │  │
│  │  │  - PHP 8.1                 │ │  │
│  │  │  - Site HTTP (porta 80)    │ │  │
│  │  │  Port Mapping: 8888→80     │ │  │
│  │  └────────────────────────────┘ │  │
│  │                                  │  │
│  │  ┌────────────────────────────┐ │  │
│  │  │  attacker-box              │ │  │
│  │  │  IP: 172.20.0.10           │ │  │
│  │  │  - Kali Linux base         │ │  │
│  │  │  - tcpdump, nmap, curl     │ │  │
│  │  └────────────────────────────┘ │  │
│  └──────────────────────────────────┘  │
│            ▲                            │
│            │ Captura de Tráfego         │
│            │                            │
│  ┌─────────┴────────────┐              │
│  │   Wireshark/tshark   │              │
│  │   Interface: lo0     │              │
│  └──────────────────────┘              │
└─────────────────────────────────────────┘
```

**Especificações dos Containers:**

**Container Vítima (victim-server):**

- Sistema Operacional: Ubuntu 22.04.5 LTS
- Servidor Web: Apache/2.4.52
- Linguagem: PHP 8.1
- Aplicação: Sistema de login vulnerável
- Porta Exposta: 8888 (host) → 80 (container)
- Rede: 172.20.0.20/16

**Container Atacante (attacker-box):**

- Sistema Operacional: Kali Linux (rolling)
- Ferramentas: tcpdump, nmap, curl, netcat
- Rede: 172.20.0.10/16
- Capacidades: NET_ADMIN, NET_RAW

### 3.3 Aplicação Web Vulnerável

**Características:**

- Frontend: HTML5 + CSS3 (formulário de login)
- Backend: PHP (processamento de credenciais)
- Autenticação: Validação hardcoded (propositalmente insegura)
- Protocolo: HTTP (sem TLS/SSL)
- Log: Registro de tentativas em `/tmp/login_attempts.log`

**Credenciais Válidas para Teste:**

- admin / Admin@2024
- funcionario1 / senha123
- gerente / Gerente@Corporativo
- usuario.teste / teste@123

---

## 4. Etapas Realizadas

### 4.1 Preparação do Ambiente

**Passo 1: Instalação do Wireshark**

```bash
brew install --cask wireshark
```

- Wireshark instalado com sucesso
- ChmodBPF configurado para captura de pacotes

**Passo 2: Inicialização dos Containers**

```bash
cd /Users/ernonemacher/utfpr/attack
./scripts/start-attack.sh
```

Resultado:

```
[OK] Docker está instalado e rodando
[+] Building containers...
[+] Container victim-server   Started
[+] Container attacker-box    Started
✓ Servidor vítima respondendo em http://localhost:8888
✓ Atacante pode alcançar vítima (172.20.0.20)
```

**Passo 3: Verificação dos Containers**

```bash
docker ps
```

Saída:

```
CONTAINER ID   IMAGE             STATUS          PORTS
73d0a52d1b1b   docker-victim     Up 30 minutes   0.0.0.0:8888->80/tcp
225afc0ca197   docker-attacker   Up 30 minutes
```

### 4.2 Reconhecimento do Alvo

**Passo 4: Identificação de Serviços**

```bash
curl -I http://localhost:8888
```

Resposta:

```
HTTP/1.1 200 OK
Server: Apache/2.4.52 (Ubuntu)
Content-Type: text/html
```

**Análise:** Servidor web Apache identificado, respondendo na porta 8888.

### 4.3 Captura de Tráfego

**Passo 5: Iniciar Captura com tshark**

```bash
tshark -i lo0 -f "port 8888" \
  -w /Users/ernonemacher/utfpr/attack/evidencias/capturas-reais/captura-login.pcap &
```

**Configuração da Captura:**

- Interface: `lo0` (loopback)
- Filtro: `port 8888`
- Formato: PCAP (Packet Capture)

### 4.4 Execução do Ataque

**Passo 6: Tentativa de Login via Navegador**

1. Acessar http://localhost:8888 no navegador
2. Preencher formulário:
   - Usuário: `admin`
   - Senha: `Admin@2024`
3. Submeter formulário (método POST)

**Resultado:** Login bem-sucedido, página de boas-vindas exibida.

**Passo 7: Parar Captura**

```bash
sudo kill $(cat /tmp/tshark.pid)
```

Arquivo gerado: `captura-login.pcap` (11 KB)

### 4.5 Análise Forense

**Passo 8: Análise no Wireshark**

```bash
open -a Wireshark evidencias/capturas-reais/captura-login.pcap
```

**Filtros Aplicados:**

```
http.request.method == "POST"
```

**Pacotes Identificados:**

- Frame com POST para `/login.php`
- Método: POST
- Host: localhost:8888
- Content-Type: application/x-www-form-urlencoded

**Passo 9: Extração de Credenciais**

No Wireshark, ao expandir o pacote HTTP POST:

```
Hypertext Transfer Protocol
    POST /login.php HTTP/1.1
    Host: localhost:8888
    Content-Type: application/x-www-form-urlencoded
    Content-Length: 30

    HTML Form URL Encoded: application/x-www-form-urlencoded
        Form item: "usuario" = "admin"
        Form item: "senha" = "Admin@2024"
```

**EVIDÊNCIA CRÍTICA:** Credenciais completamente visíveis em texto claro!

**Passo 10: Verificação de Logs**

**Logs do Apache:**

```bash
docker exec victim-server tail /var/log/apache2/access.log
```

Saída:

```
192.168.65.1 - - [21/Nov/2025:22:38:15 +0000] "POST /login.php HTTP/1.1" 200 3675
```

**Logs de Tentativas:**

```bash
docker exec victim-server cat /tmp/login_attempts.log
```

Saída:

```
[2025-11-21 22:38:15] IP: 192.168.65.1 | Usuario: admin | Senha: Admin@2024 | User-Agent: Mozilla/5.0
```

**Correlação:** Timestamp dos logs do Apache coincide com o timestamp do pacote capturado no Wireshark, confirmando a autenticidade da captura.

---

## 5. Evidências

### 5.1 Capturas de Tela

**Evidência 1: Wireshark - Pacote POST Capturado**

- Localização: `evidencias/capturas-reais/screenshot-wireshark-post.png`
- Descrição: Lista de pacotes com filtro `http.request.method == "POST"` aplicado
- Conteúdo: Pacote POST para `/login.php` destacado

**Evidência 2: Wireshark - Credenciais em Texto Claro**

- Localização: `evidencias/capturas-reais/screenshot-credenciais-expostas.png`
- Descrição: Detalhes do pacote expandido mostrando Form Data
- Conteúdo: `usuario=admin&senha=Admin@2024` visível

**Evidência 3: Wireshark - HTTP Stream**

- Localização: `evidencias/capturas-reais/screenshot-http-stream.png`
- Descrição: Follow HTTP Stream mostrando requisição e resposta completas
- Conteúdo: Requisição POST com dados do formulário e resposta HTML

**Evidência 4: Formulário de Login**

- Localização: `evidencias/capturas-reais/screenshot-formulario-login.png`
- Descrição: Interface web do sistema de login
- Conteúdo: Página acessível em http://localhost:8888

**Evidência 5: Login Bem-Sucedido**

- Localização: `evidencias/capturas-reais/screenshot-login-sucesso.png`
- Descrição: Página de confirmação após autenticação
- Conteúdo: Mensagem "Login Bem-Sucedido!" com dados do usuário

### 5.2 Arquivos de Captura

**Arquivo PCAP:**

- Nome: `captura-login.pcap`
- Tamanho: 11 KB
- Pacotes: 47 pacotes capturados
- Protocolo: HTTP sobre TCP
- Localização: `evidencias/capturas-reais/captura-login.pcap`

**Conteúdo:**

- Handshake TCP (SYN, SYN-ACK, ACK)
- Requisição HTTP POST
- Resposta HTTP 200 OK
- Encerramento da conexão (FIN, ACK)

### 5.3 Logs do Sistema

**Apache Access Log:**

- Arquivo: `evidencias/capturas-reais/apache-access.log`
- Entradas: 20 últimas requisições
- Formato: Combined Log Format
- Exemplo:

```
192.168.65.1 - - [21/Nov/2025:22:38:15 +0000] "POST /login.php HTTP/1.1" 200 3675 "-" "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36"
```

**Login Attempts Log:**

- Arquivo: `evidencias/capturas-reais/login-attempts.log`
- Conteúdo: Todas as tentativas de login com credenciais em texto claro
- Exemplo:

```
[2025-11-21 22:38:15] IP: 192.168.65.1 | Usuario: admin | Senha: Admin@2024 | User-Agent: Mozilla/5.0
```

### 5.4 Análise Estatística (Wireshark)

**Protocol Hierarchy:**

- Ethernet: 100%
  - IPv6: 100%
    - TCP: 100%
      - HTTP: 23.4%

**Conversations:**

- TCP: localhost:8888 ↔ localhost:dynamic_port
- Pacotes: 47
- Bytes: 11,264

**HTTP Statistics:**

- Requests: 1 POST
- Response Codes: 1x 200 OK
- Content-Type: text/html; charset=utf-8

---

## 6. Análise Crítica

### 6.1 Vulnerabilidades Identificadas

**6.1.1 Transmissão em Texto Claro (CWE-319)**

- **Severidade:** CRÍTICA (CVSS 9.8)
- **Descrição:** Credenciais de autenticação transmitidas via HTTP sem criptografia
- **Impacto:** Qualquer pessoa com acesso à rede pode interceptar e ler as credenciais
- **Exploração:** Ferramentas de sniffing (Wireshark, tcpdump) capturam dados facilmente

**6.1.2 Ausência de Criptografia de Transporte (CWE-311)**

- **Severidade:** ALTA (CVSS 7.5)
- **Descrição:** Não há implementação de TLS/SSL no servidor
- **Impacto:** Todo o tráfego HTTP é visível, incluindo sessões e dados sensíveis
- **Exploração:** Man-in-the-Middle (MITM) attacks são triviais

**6.1.3 Armazenamento Inseguro de Credenciais (CWE-312)**

- **Severidade:** ALTA (CVSS 7.5)
- **Descrição:** Senhas armazenadas em log em texto claro (`/tmp/login_attempts.log`)
- **Impacto:** Comprometimento do servidor expõe todas as credenciais
- **Exploração:** Acesso ao sistema de arquivos revela senhas

**6.1.4 Autenticação Hardcoded (CWE-798)**

- **Severidade:** MÉDIA (CVSS 6.5)
- **Descrição:** Credenciais embutidas no código-fonte (array PHP)
- **Impacto:** Não há integração com banco de dados ou gerenciamento adequado
- **Exploração:** Análise de código-fonte revela todas as contas

**6.1.5 Ausência de Rate Limiting (CWE-307)**

- **Severidade:** MÉDIA (CVSS 5.3)
- **Descrição:** Sem proteção contra tentativas de força bruta
- **Impacto:** Atacante pode tentar ilimitadas combinações de senha
- **Exploração:** Scripts automatizados podem testar milhares de senhas

**6.1.6 Falta de HTTPS Strict Transport Security (HSTS)**

- **Severidade:** MÉDIA (CVSS 5.9)
- **Descrição:** Não há cabeçalho HSTS forçando HTTPS
- **Impacto:** Usuários podem ser redirecionados para versão HTTP insegura
- **Exploração:** SSL Stripping attacks

### 6.2 Impactos Potenciais

**Confidencialidade:**

- Exposição total de credenciais de usuários
- Vazamento de dados de sessão
- Interceptação de informações pessoais

**Integridade:**

- Possibilidade de modificação de dados em trânsito (MITM)
- Injeção de conteúdo malicioso
- Alteração de parâmetros de autenticação

**Disponibilidade:**

- Sequestro de contas (account takeover)
- Negação de serviço através de tentativas de login
- Bloqueio de usuários legítimos

**Conformidade:**

- Violação da LGPD (Lei Geral de Proteção de Dados)
- Não conformidade com PCI DSS (para dados de pagamento)
- Descumprimento de ISO 27001

### 6.3 Vetores de Ataque

**1. Passive Sniffing (Realizado neste experimento)**

- Atacante na mesma rede captura tráfego passivamente
- Não deixa rastros nos sistemas-alvo
- Difícil de detectar sem IDS/IPS

**2. Active Man-in-the-Middle**

- ARP Spoofing para interceptar tráfego
- DNS Spoofing para redirecionar usuários
- SSL Stripping para forçar downgrade para HTTP

**3. Session Hijacking**

- Captura de cookies de sessão não criptografados
- Reutilização de sessões válidas
- Impersonação de usuários autenticados

**4. Credential Harvesting**

- Coleta massiva de credenciais em ambientes corporativos
- Uso de credenciais em outros sistemas (credential stuffing)
- Venda de credenciais na dark web

### 6.4 Análise Forense

**Indicadores de Comprometimento (IoCs):**

- Presença de processos de captura de rede (tcpdump, tshark)
- Tráfego HTTP suspeito em horários incomuns
- Múltiplas tentativas de login de IPs diferentes
- Arquivos .pcap em diretórios temporários

**Timeline do Ataque:**

```
22:30:00 - Início da captura de tráfego (tshark)
22:38:15 - Tentativa de login via navegador
22:38:15 - POST /login.php enviado com credenciais
22:38:15 - Resposta 200 OK (login bem-sucedido)
22:38:15 - Credenciais registradas em log
22:40:30 - Captura finalizada
```

**Cadeia de Custódia:**

1. Captura realizada em ambiente controlado (localhost)
2. Arquivo PCAP armazenado com hash SHA-256
3. Logs exportados dos containers Docker
4. Screenshots timestamped

---

## 7. Medidas de Mitigação

### 7.1 Implementação de HTTPS/TLS

**Prioridade:** CRÍTICA

**Ação:**
Configurar certificado SSL/TLS no Apache e forçar uso de HTTPS.

**Implementação:**

**Passo 1: Gerar Certificado (Produção com Let's Encrypt)**

```bash
sudo apt install certbot python3-certbot-apache
sudo certbot --apache -d seudominio.com
```

**Passo 2: Gerar Certificado (Teste/Desenvolvimento)**

```bash
docker exec victim-server openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout /etc/ssl/private/apache-selfsigned.key \
  -out /etc/ssl/certs/apache-selfsigned.crt \
  -subj "/C=BR/ST=PR/L=Curitiba/O=UTFPR/CN=localhost"
```

**Passo 3: Configurar Apache SSL**

```bash
docker exec victim-server a2enmod ssl
docker exec victim-server a2ensite default-ssl
```

**Arquivo de Configuração (`/etc/apache2/sites-available/default-ssl.conf`):**

```apache
<VirtualHost *:443>
    ServerName localhost
    DocumentRoot /var/www/html

    SSLEngine on
    SSLCertificateFile /etc/ssl/certs/apache-selfsigned.crt
    SSLCertificateKeyFile /etc/ssl/private/apache-selfsigned.key

    SSLProtocol -all +TLSv1.2 +TLSv1.3
    SSLCipherSuite HIGH:!aNULL:!MD5
    SSLHonorCipherOrder on
</VirtualHost>
```

**Passo 4: Redirecionar HTTP para HTTPS**

```apache
<VirtualHost *:80>
    ServerName localhost
    Redirect permanent / https://localhost/
</VirtualHost>
```

**Passo 5: Reiniciar Apache**

```bash
docker exec victim-server systemctl restart apache2
```

**Resultado:** Credenciais agora são transmitidas criptografadas. Wireshark mostrará apenas dados binários, não será possível ler as credenciais.

### 7.2 Implementação de HSTS

**Prioridade:** ALTA

**Adicionar ao Apache:**

```apache
Header always set Strict-Transport-Security "max-age=31536000; includeSubDomains"
```

**Ativar módulo:**

```bash
a2enmod headers
systemctl restart apache2
```

**Benefício:** Navegadores só aceitarão HTTPS, prevenindo ataques de SSL stripping.

### 7.3 Autenticação Segura

**Prioridade:** CRÍTICA

**Hash de Senhas (PHP):**

```php
// Armazenamento
$hash = password_hash($senha, PASSWORD_ARGON2ID);

// Verificação
if (password_verify($senha_digitada, $hash_banco)) {
    // Login bem-sucedido
}
```

**Integração com Banco de Dados:**

- Remover credenciais hardcoded
- Usar MySQL/PostgreSQL com prepared statements
- Implementar salting e peppering

### 7.4 Autenticação Multifator (MFA)

**Prioridade:** ALTA

**Implementar 2FA com Google Authenticator:**

```php
require 'vendor/autoload.php';
use PragmaRX\Google2FA\Google2FA;

$google2fa = new Google2FA();
$secret = $google2fa->generateSecretKey();
$qrCodeUrl = $google2fa->getQRCodeUrl('App', 'usuario@example.com', $secret);

// Validação
$valid = $google2fa->verifyKey($secret, $codigo_usuario);
```

### 7.5 Rate Limiting e Proteção contra Brute Force

**Prioridade:** MÉDIA

**Implementar Fail2ban:**

```bash
apt install fail2ban

# /etc/fail2ban/jail.local
[apache-login]
enabled = true
filter = apache-login
logpath = /var/log/apache2/access.log
maxretry = 3
bantime = 3600
findtime = 600
```

**Filtro Fail2ban (`/etc/fail2ban/filter.d/apache-login.conf`):**

```
[Definition]
failregex = ^<HOST> .* "POST /login.php.*" 200
ignoreregex =
```

### 7.6 Segmentação de Rede

**Prioridade:** MÉDIA

**Implementar VLANs:**

- VLAN 10: Servidores Web (DMZ)
- VLAN 20: Banco de Dados (Interna)
- VLAN 30: Usuários (Separada)

**Regras de Firewall (iptables):**

```bash
# Bloquear acesso direto ao servidor web de outras VLANs
iptables -A INPUT -i eth0 -p tcp --dport 80 -j DROP
iptables -A INPUT -i eth0 -p tcp --dport 443 -j ACCEPT

# Permitir apenas conexões estabelecidas
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
```

### 7.7 Sistema de Detecção de Intrusão (IDS)

**Prioridade:** MÉDIA

**Implementar Snort:**

```bash
apt install snort

# Regra para detectar sniffing
alert tcp any any -> any 80 (msg:"Possível captura de credenciais HTTP"; \
  content:"POST"; http_method; content:"login"; http_uri; \
  content:"senha"; http_client_body; sid:1000001;)
```

**Implementar Suricata:**

```yaml
# /etc/suricata/suricata.yaml
rule-files:
  - local.rules

# /etc/suricata/rules/local.rules
alert http any any -> any any (msg:"Credenciais em HTTP detectadas"; \
  http.method; content:"POST"; http.uri; content:"login"; \
  content:"senha"; sid:2000001;)
```

### 7.8 Monitoramento e SIEM

**Prioridade:** MÉDIA

**Implementar ELK Stack (Elasticsearch, Logstash, Kibana):**

**Logstash Configuration:**

```ruby
input {
  file {
    path => "/var/log/apache2/access.log"
    type => "apache"
  }
}

filter {
  grok {
    match => { "message" => "%{COMBINEDAPACHELOG}" }
  }
}

output {
  elasticsearch {
    hosts => ["localhost:9200"]
    index => "apache-%{+YYYY.MM.dd}"
  }
}
```

**Alertas:**

- Múltiplas tentativas de login em curto período
- Requisições POST para /login.php fora do horário comercial
- Tráfego HTTP em ambiente que deveria ser HTTPS-only

### 7.9 Hardening do Servidor

**Prioridade:** MÉDIA

**Desabilitar Listagem de Diretórios:**

```apache
<Directory /var/www/html>
    Options -Indexes
</Directory>
```

**Ocultar Versão do Apache:**

```apache
ServerTokens Prod
ServerSignature Off
```

**Atualização de Segurança:**

```bash
apt update && apt upgrade -y
apt install unattended-upgrades
dpkg-reconfigure -plow unattended-upgrades
```

### 7.10 Políticas e Conscientização

**Prioridade:** ALTA

**Política de Senhas:**

- Mínimo 12 caracteres
- Mistura de maiúsculas, minúsculas, números e símbolos
- Rotação a cada 90 dias
- Não reutilizar últimas 5 senhas

**Treinamento de Usuários:**

- Conscientização sobre phishing
- Identificação de sites HTTPS (cadeado verde)
- Uso de gerenciadores de senha
- Não compartilhar credenciais

**Matriz de Priorização:**

| Medida         | Prioridade | Complexidade | Tempo    | Custo |
| -------------- | ---------- | ------------ | -------- | ----- |
| HTTPS/TLS      | CRÍTICA    | Média        | 2-4h     | Baixo |
| Hash de Senhas | CRÍTICA    | Baixa        | 1-2h     | Baixo |
| HSTS           | ALTA       | Baixa        | 30min    | Baixo |
| MFA            | ALTA       | Média        | 4-8h     | Médio |
| Rate Limiting  | MÉDIA      | Média        | 2-4h     | Baixo |
| IDS/IPS        | MÉDIA      | Alta         | 8-16h    | Médio |
| Segmentação    | MÉDIA      | Alta         | 16-24h   | Alto  |
| SIEM           | MÉDIA      | Alta         | 16-32h   | Alto  |
| Hardening      | MÉDIA      | Baixa        | 2-4h     | Baixo |
| Treinamento    | ALTA       | Média        | Contínuo | Médio |

---

## 8. Conclusão

Este experimento demonstrou de forma clara e objetiva a vulnerabilidade crítica associada à transmissão de credenciais através do protocolo HTTP sem criptografia. Utilizando ferramentas amplamente disponíveis como Wireshark e tshark, foi possível capturar e visualizar credenciais de autenticação em texto claro, evidenciando um dos riscos mais graves em segurança da informação.

### Principais Aprendizados:

1. **Facilidade de Captura:** A captura de tráfego HTTP é trivialmente simples, exigindo apenas ferramentas gratuitas e conhecimento básico de rede.

2. **Exposição Total:** Sem criptografia, todas as informações transmitidas ficam completamente visíveis, incluindo credenciais, dados pessoais, tokens de sessão e cookies.

3. **Impacto Crítico:** A exposição de credenciais pode levar ao comprometimento completo de sistemas, roubo de identidade, violações de conformidade e danos financeiros significativos.

4. **Mitigação Efetiva:** A implementação de HTTPS/TLS é uma medida relativamente simples mas extremamente eficaz, tornando o conteúdo capturado ilegível.

5. **Defesa em Profundidade:** Segurança não depende de uma única medida. A combinação de criptografia, autenticação forte, monitoramento e conscientização cria camadas de proteção.

### Relevância Prática:

Este tipo de vulnerabilidade ainda é encontrado em ambientes reais:

- Sistemas legados não migrados para HTTPS
- Redes internas consideradas "seguras" erroneamente
- Aplicações IoT com segurança inadequada
- Ambientes de desenvolvimento expostos

### Conformidade e Regulamentação:

A transmissão de dados sensíveis sem criptografia viola:

- **LGPD (Brasil):** Art. 46 - Medidas de segurança técnicas adequadas
- **GDPR (Europa):** Art. 32 - Segurança do tratamento de dados
- **PCI DSS:** Requisito 4 - Criptografar transmissão de dados

### Contribuição Acadêmica:

Este trabalho contribui para:

- Compreensão prática de vulnerabilidades de rede
- Desenvolvimento de habilidades em análise forense
- Conscientização sobre importância da criptografia
- Aplicação de conhecimentos teóricos em cenário controlado

### Trabalhos Futuros:

- Implementação de HTTPS e comparação das capturas
- Análise de ataques Man-in-the-Middle com ARP Spoofing
- Estudo de técnicas de evasão de IDS/IPS
- Avaliação de ferramentas automatizadas de pentest

### Considerações Éticas:

Todo o experimento foi realizado em ambiente isolado e controlado, utilizando infraestrutura própria (containers Docker), sem impacto em sistemas de terceiros. O conhecimento adquirido deve ser utilizado exclusivamente para fins legítimos de segurança defensiva e educacional.

---

**Trabalho desenvolvido em ambiente acadêmico para fins exclusivamente educacionais.**
