<?php
/**
 * Script de Processamento de Login - VULNERÁVEL
 * Trabalho Acadêmico - Demonstração de Sniffing
 * 
 * ATENÇÃO: Este código é propositalmente inseguro para fins educacionais
 * Não utilizar em ambiente de produção
 */

// Configurações
header('Content-Type: text/html; charset=utf-8');

// Capturar dados do formulário
$usuario = isset($_POST['usuario']) ? $_POST['usuario'] : '';
$senha = isset($_POST['senha']) ? $_POST['senha'] : '';

// Obter informações da requisição
$ip_origem = $_SERVER['REMOTE_ADDR'];
$user_agent = $_SERVER['HTTP_USER_AGENT'];
$metodo = $_SERVER['REQUEST_METHOD'];
$timestamp = date('Y-m-d H:i:s');

// Registrar tentativa de login em arquivo (simulando banco de dados)
$log_file = '/tmp/login_attempts.log';
$log_entry = sprintf(
    "[%s] IP: %s | Usuario: %s | Senha: %s | User-Agent: %s\n",
    $timestamp,
    $ip_origem,
    $usuario,
    $senha,
    $user_agent
);
file_put_contents($log_file, $log_entry, FILE_APPEND);

// Validação simples (credenciais hardcoded para demonstração)
$credenciais_validas = [
    'admin' => 'Admin@2024',
    'funcionario1' => 'senha123',
    'gerente' => 'Gerente@Corporativo',
    'usuario.teste' => 'teste@123'
];

$login_sucesso = false;
if (isset($credenciais_validas[$usuario]) && $credenciais_validas[$usuario] === $senha) {
    $login_sucesso = true;
}

?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo $login_sucesso ? 'Login Bem-Sucedido' : 'Falha no Login'; ?></title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
        }
        
        .result-container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.2);
            width: 100%;
            max-width: 500px;
            text-align: center;
        }
        
        .success {
            color: #28a745;
        }
        
        .error {
            color: #dc3545;
        }
        
        .icon {
            font-size: 64px;
            margin-bottom: 20px;
        }
        
        h1 {
            margin-bottom: 20px;
            font-size: 24px;
        }
        
        .info-box {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 5px;
            margin: 20px 0;
            text-align: left;
        }
        
        .info-box p {
            margin: 10px 0;
            font-size: 14px;
            color: #333;
        }
        
        .info-box strong {
            color: #667eea;
        }
        
        .btn {
            display: inline-block;
            padding: 12px 30px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-decoration: none;
            border-radius: 5px;
            margin-top: 20px;
            font-weight: 600;
        }
        
        .btn:hover {
            opacity: 0.9;
        }
        
        .debug-info {
            background: #fff3cd;
            border: 1px solid #ffc107;
            padding: 15px;
            border-radius: 5px;
            margin-top: 20px;
            font-size: 12px;
            text-align: left;
        }
        
        .debug-info h3 {
            margin-bottom: 10px;
            color: #856404;
        }
        
        .debug-info pre {
            background: white;
            padding: 10px;
            border-radius: 3px;
            overflow-x: auto;
        }
    </style>
</head>
<body>
    <div class="result-container">
        <?php if ($login_sucesso): ?>
            <div class="success">
                <div class="icon">✓</div>
                <h1>Login Bem-Sucedido!</h1>
                <p>Bem-vindo, <strong><?php echo htmlspecialchars($usuario); ?></strong></p>
                
                <div class="info-box">
                    <p><strong>Hora do acesso:</strong> <?php echo $timestamp; ?></p>
                    <p><strong>Seu IP:</strong> <?php echo $ip_origem; ?></p>
                    <p><strong>Sessão iniciada com sucesso</strong></p>
                </div>
            </div>
        <?php else: ?>
            <div class="error">
                <div class="icon">✗</div>
                <h1>Falha no Login</h1>
                <p>Usuário ou senha incorretos</p>
                
                <div class="info-box">
                    <p><strong>Tentativa registrada em:</strong> <?php echo $timestamp; ?></p>
                    <p><strong>IP de origem:</strong> <?php echo $ip_origem; ?></p>
                </div>
            </div>
        <?php endif; ?>
        
        <a href="index.html" class="btn">Voltar ao Login</a>
        
        <div class="debug-info">
            <h3>🔍 Informações de Debug (Apenas para Demonstração)</h3>
            <pre><?php
echo "Método HTTP: " . $metodo . "\n";
echo "Usuário recebido: " . htmlspecialchars($usuario) . "\n";
echo "Senha recebida: " . str_repeat('*', strlen($senha)) . " (tamanho: " . strlen($senha) . ")\n";
echo "User-Agent: " . htmlspecialchars($user_agent) . "\n";
echo "\nCredenciais válidas para teste:\n";
foreach ($credenciais_validas as $user => $pass) {
    echo "  - Usuário: $user | Senha: $pass\n";
}
            ?></pre>
        </div>
    </div>
</body>
</html>
