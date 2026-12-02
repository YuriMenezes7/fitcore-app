# FitCore — Backend Flask + MySQL (AV2)

Backend REST integrado ao banco `fitcore_db` criado no MySQL Workbench e consumido pelo aplicativo Flutter deste projeto.

## 1. O que ele faz

- Cadastro, login por e-mail e senha, logout e consulta/edicao/exclusao de perfil.
- Senhas armazenadas com `generate_password_hash` (Werkzeug), nunca em texto puro.
- Tokens de sessao aleatorios. O banco guarda somente o SHA-256 dos tokens. Logout revoga a sessao no MySQL.
- Recuperacao de senha em tres etapas: envio de codigo, verificacao, redefinicao por token temporario. O codigo nao fica salvo em texto puro.
- CRUD de exercicios e treinos, inclusao/edicao/remocao de exercicios nas fichas.
- Conclusao de treinos, historico e Dashboard com contagens reais.
- Validacao no servidor, consultas SQL parametrizadas, mensagens JSON e isolamento entre contas.

## 2. Passo a passo no MySQL Workbench

O script completo original tambem esta incluido em `sql/01_estrutura_inicial.sql` apenas para reproducao em uma instalacao nova. Como voce ja criou seu banco, **nao precisa executa-lo outra vez**.

Voce **ja tem** as cinco tabelas `usuarios`, `treinos`, `exercicios`, `treino_exercicios` e `historico_treinos` no banco `fitcore_db`. **Nao precisa recria-las**.

1. Abra o MySQL Workbench e conecte-se ao seu servidor local.
2. Em **File > Open SQL Script**, abra `sql/02_tabelas_autenticacao.sql`.
3. Execute o arquivo inteiro pelo raio. Ele adiciona `sessoes` e `recuperacoes_senha`, sem excluir dados existentes.
4. Execute `USE fitcore_db; SHOW TABLES;` e confira que agora sao **7 tabelas**.

> Se voce modificou manualmente os nomes das colunas ou os tipos das cinco tabelas originais, a API precisara ser adaptada. Ela foi criada para o script SQL fornecido anteriormente.

## 3. Iniciando no VS Code (Windows / PowerShell)

1. Extraia o ZIP. Abra a pasta `fitcore_backend` no VS Code (`File > Open Folder`).
2. Abra **Terminal > New Terminal** e rode, um comando por vez:

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
```

3. Abra o `.env` e edite **DB_PASSWORD** com a senha do MySQL. Ajuste DB_HOST/DB_PORT/DB_USER caso necessite.
4. Gere uma chave forte com este comando:

```powershell
.\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_hex(32))"
```

5. Copie a chave e substitua `APP_SECRET` no `.env`. Mantenha **EMAIL_MODE=console** nesta fase para testar a recuperacao pelo terminal, sem e-mail real.
6. Execute:

```powershell
.\.venv\Scripts\python.exe run.py
```

7. Abra `http://127.0.0.1:5000/api/health` no navegador. A resposta esperada, se o Flask e o MySQL estiverem conectados, e:

```json
{"status":"ok","aplicacao":"FitCore","banco":"conectado"}
```

> Se `py` nao funcionar, instale o Python 3 e habilite a opçao **Add python.exe to PATH**, ou use `python -m venv .venv`.

## 4. Primeiro teste: cadastro e login

Em **outro terminal PowerShell**, execute:

```powershell
$cadastro = @{ nome_completo="Aluno FitCore"; email="aluno@fitcore.com"; senha="Senha12345" } | ConvertTo-Json
Invoke-RestMethod -Uri "http://127.0.0.1:5000/api/auth/register" -Method Post -ContentType "application/json" -Body $cadastro

$login = @{ email="aluno@fitcore.com"; senha="Senha12345" } | ConvertTo-Json
$resposta = Invoke-RestMethod -Uri "http://127.0.0.1:5000/api/auth/login" -Method Post -ContentType "application/json" -Body $login
$token = $resposta.token
$resposta.usuario

Invoke-RestMethod -Uri "http://127.0.0.1:5000/api/users/me" -Headers @{ Authorization="Bearer $token" }
```

**Nao compartilhe o token de sessao.** `201` no cadastro significa conta criada; `409` significa e-mail ja cadastrado; `401` no login indica credenciais incorretas.

Para testar todas as principais funcoes automaticamente, mantenha o Flask rodando e execute em **outro terminal**, dentro de `fitcore_backend`:

```powershell
.\.venv\Scripts\python.exe testar_api.py
```

Esse teste cria sua propria conta temporaria `@example.com`, faz o CRUD e remove a conta ao final, sem acessar outros usuarios.

## 5. Rotas disponiveis

Todas utilizam JSON para requisicoes com dados.

| Metodo | Rota | Precisa de token? | Funcao |
|---|---|---|---|
| GET | `/api/health` | Nao | Verifica Flask e MySQL |
| POST | `/api/auth/register` | Nao | Cadastra `nome_completo`, `email`, `senha` |
| POST | `/api/auth/login` | Nao | Login; retorna `token` e `usuario` |
| POST | `/api/auth/logout` | Sim | Revoga o token atual |
| POST | `/api/auth/forgot-password` | Nao | Solicita codigo de recuperacao |
| POST | `/api/auth/verify-code` | Nao | Valida `email` e `codigo` e retorna `reset_token` |
| POST | `/api/auth/reset-password` | Nao | Recebe `email`, `reset_token`, `nova_senha` |
| GET | `/api/users/me` | Sim | Consulta proprio perfil |
| PUT | `/api/users/me` | Sim | Atualiza `nome_completo` e/ou `email` |
| DELETE | `/api/users/me` | Sim | Exclui conta (exige `senha`) |
| GET | `/api/exercicios` | Sim | Lista padroes e proprios exercicios |
| GET | `/api/exercicios/{id}` | Sim | Consulta exercicio |
| POST | `/api/exercicios` | Sim | Cria exercicio |
| PUT | `/api/exercicios/{id}` | Sim | Altera exercicio proprio |
| DELETE | `/api/exercicios/{id}` | Sim | Remove exercicio proprio nao vinculado |
| GET | `/api/treinos` | Sim | Lista fichas do usuario |
| GET | `/api/treinos/{id}` | Sim | Consulta ficha e exercicios associados |
| POST | `/api/treinos` | Sim | Cria ficha |
| PUT | `/api/treinos/{id}` | Sim | Atualiza ficha |
| DELETE | `/api/treinos/{id}` | Sim | Exclui ficha, preservando historico |
| POST | `/api/treinos/{id}/exercicios` | Sim | Associa exercicio a ficha |
| PUT | `/api/treinos/{id}/exercicios/{associacao_id}` | Sim | Atualiza series, repeticoes, ordem etc. |
| DELETE | `/api/treinos/{id}/exercicios/{associacao_id}` | Sim | Desassocia exercicio |
| POST | `/api/treinos/{id}/concluir` | Sim | Salva conclusao no historico |
| GET | `/api/historico` | Sim | Historico completo do usuario |
| GET | `/api/dashboard` | Sim | Resumo com indicadores reais |

### Exemplos JSON

Criar exercicio (`POST /api/exercicios`):

```json
{"nome":"Rosca alternada","grupo_muscular":"Bíceps","descricao":"Exercicio com halteres"}
```

Criar treino (`POST /api/treinos`):

```json
{"nome":"Costas e Bíceps","descricao":"Treino B","duracao_estimada_minutos":45,"data_planejada":"2026-12-01"}
```

Associar exercicio (`POST /api/treinos/1/exercicios`):

```json
{"exercicio_id":4,"ordem":1,"series":3,"repeticoes":"12","descanso_segundos":60,"carga_kg":15.5}
```

Concluir treino (`POST /api/treinos/1/concluir`):

```json
{"duracao_real_minutos":42,"observacoes":"Treino concluido sem intercorrencias"}
```

> Os IDs nos exemplos sao ilustrativos: use os IDs retornados pelas consultas do seu banco.

## 6. Recuperacao de senha

Inicialmente, `.env` vem com `EMAIL_MODE=console`. Neste modo o codigo de 6 digitos **aparece no terminal do Flask** e **nenhum e-mail e enviado**. Isso serve para testar o fluxo antes de contratar/configurar uma API de e-mail.

1. `POST /api/auth/forgot-password` com `{"email":"aluno@fitcore.com"}`; veja o codigo no terminal.
2. `POST /api/auth/verify-code` com `{"email":"aluno@fitcore.com","codigo":"CODIGO_EXIBIDO"}`; copie `reset_token` retornado.
3. `POST /api/auth/reset-password` com `{"email":"aluno@fitcore.com","reset_token":"TOKEN_RECEBIDO","nova_senha":"NovaSenha123"}`.

Os codigos expiram em 15 minutos; no maximo 5 tentativas erradas. Um novo codigo so pode ser solicitado apos 60 segundos. Ao redefinir a senha, as sessoes anteriores sao encerradas.

### Para e-mail real, conforme a AV2

Configure uma conta com acesso ao envio por API do **Brevo**, valide um e-mail de remetente e altere `.env`:

```dotenv
EMAIL_MODE=brevo
BREVO_API_KEY=CHAVE_DA_API
BREVO_FROM_EMAIL=remetente-verificado@seudominio.com
BREVO_FROM_NAME=FitCore
```

O Flask usara o endpoint HTTP HTTPS da API Brevo para enviar o codigo. Essa integracao so pode ser testada quando as credenciais e o remetente real estiverem configurados. Nunca inclua essas chaves em codigo Dart, prints ou repositorio.

## 7. Integracao com o Flutter

O Flutter ja utiliza `ApiAuthService`, `FitcoreRepository` e `FitcoreStore` com Provider. As telas existentes fazem requisicoes HTTP ao Flask; o Flutter nao acessa o MySQL diretamente.

- Flutter Web (Chrome no mesmo computador): `http://127.0.0.1:5000/api`
- Emulador Android: `http://10.0.2.2:5000/api`
- Celular fisico: usar IP local do computador, ajustar HOST/firewall e evitar redes publicas. Para producao, HTTPS.

Os endpoints autenticados exigem o cabecalho `Authorization: Bearer SEU_TOKEN`. A resposta de cadastro nao cria sessao automaticamente; o usuario deve fazer login, como o fluxo atual do FitCore.

O fluxo de recuperacao do Flutter solicita o codigo de 6 digitos enviado pelo backend, valida o `reset_token` retornado e envia a nova senha para a API. No modo `console`, o codigo aparece somente no terminal do Flask; isso nao equivale a envio real de e-mail.

## 8. Estrutura de pastas

```text
fitcore_backend/
├── app/
│   ├── __init__.py             # Cria e configura a API Flask
│   ├── db.py                   # Conexao e consultas MySQL
│   ├── helpers.py              # Validacoes e conversao para JSON
│   ├── security.py             # Tokens e verificacao de sessao
│   ├── email_sender.py         # Console (teste) ou API Brevo
│   └── routes/
│       ├── auth_routes.py      # Registro, login, logout e senhas
│       ├── user_routes.py      # Dados da conta
│       ├── exercicio_routes.py # CRUD de exercicios
│       ├── treino_routes.py    # CRUD de treinos e associacoes
│       └── historico_routes.py # Historico e dashboard
├── sql/
│   ├── 01_estrutura_inicial.sql
│   └── 02_tabelas_autenticacao.sql
├── .env.example
├── .gitignore
├── requirements.txt
├── run.py
└── testar_api.py
```

## 9. Problemas comuns

- **`ModuleNotFoundError: No module named 'flask'`**: execute o `pip install` com o Python da `.venv`, como indicado acima.
- **`Access denied for user`**: revise `DB_USER` e `DB_PASSWORD` no `.env`.
- **`Unknown database 'fitcore_db'`**: revise `DB_NAME` e se o banco existe no mesmo servidor/porta.
- **`Table 'fitcore_db.sessoes' doesn't exist`**: execute `sql/02_tabelas_autenticacao.sql` no Workbench.
- **`Can't connect to MySQL server`**: inicie o servico MySQL e revise porta `3306`.
- **`401`**: token ausente, expirado ou revogado; faca login novamente.
- **`404`**: recurso nao existe ou pertence a outra conta.
- **`409`**: e-mail duplicado, ordem/exercicio repetido ou dependencia impede exclusao.
- **`415`**: faltou `Content-Type: application/json`.
- **`429`**: limite de solicitacoes de codigo ou tentativas excedido.

## 10. Observacoes importantes para a avaliacao

- A entrega do backend deve ser em **pasta compactada**, nao apenas link GitHub.
- Entregue um **backup SQL** do MySQL com estrutura e dados de exemplo ao final.
- Use HTTPS e limite as origens CORS antes de hospedar o sistema; nao exponha o Flask de desenvolvimento nem use `.env` com senhas reais no GitHub.
- Este backend e uma base funcional para fins academicos, mas exige testes na sua instalacao real do MySQL, alem de configuracao do servico de e-mail.


## Integração Flutter completa
Veja o README na raiz do projeto para executar o frontend Flutter com Provider e os caminhos API_BASE_URL de Chrome / Android.
