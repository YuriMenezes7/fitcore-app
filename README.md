# FitCore — Aplicativo Flutter + API Flask + MySQL (AV2)

Este é o projeto **integrado**. Ele conserva as telas de Login/Cadastro/Recuperação e
identidade visual do FitCore, com navbar aberta à esquerda no desktop e menu inferior
no celular. **Não há Firebase nem banco local substituindo o MySQL**.

## 1. Como o sistema está ligado

```
Flutter (Views) → Provider (ViewModels) → Repository → ApiClient (HTTP/JSON)
                                                   ↓
                                            Flask (rotas + regras)
                                                   ↓
                                           MySQL (`fitcore_db`)
```

- **Autenticação:** `/api/auth/register`, `/login`, `/logout`, `/forgot-password`,
  `/verify-code`, `/reset-password`; `/api/users/me` (perfil).
- **Exercícios:** GET/POST/PUT/DELETE `/api/exercicios`.
- **Treinos:** GET/POST/PUT/DELETE `/api/treinos`.
- **Ficha:** POST/PUT/DELETE `/api/treinos/{id}/exercicios`.
- **Conclusão:** POST `/api/treinos/{id}/concluir`.
- **Dashboard e histórico:** GET `/api/dashboard`, GET `/api/historico`.
- **Login:** Flask devolve token revogável salvo em `sessoes`; a senha fica
  apenas como hash no banco. O Flutter envia `Authorization: Bearer <token>`.
- **Estado:** `MultiProvider`, `AuthViewModel` e `FitcoreStore` (`ChangeNotifier`).
- **Persistência do Flutter:** somente o token de sessão é mantido localmente
  via `shared_preferences` para facilitar testes acadêmicos; os dados de treino
  permanecem exclusivamente no MySQL, e são recuperados pela API. Para uso real,
  utilize armazenamento seguro de credenciais, HTTPS e políticas de segurança adicionais.

## 2. Preparar MySQL Workbench

1. Ligue o MySQL Server e abra sua conexão no Workbench.
2. Certifique-se de que existe o banco `fitcore_db`.
3. Execute `backend/sql/01_estrutura_inicial.sql` se ainda não tiver as **5 tabelas
   principais**: usuarios, treinos, exercicios, treino_exercicios, historico_treinos.
4. Execute `backend/sql/02_tabelas_autenticacao.sql` (se ainda não fez). Isso cria
   as tabelas `sessoes` e `recuperacoes_senha` sem apagar dados.
5. Use `SHOW TABLES;` e confira as **7 tabelas**.

**Importante:** os scripts utilizam `CREATE TABLE IF NOT EXISTS`; se a estrutura
que você já criou for diferente, esse comando não fará migrações automáticas.

## 3. Iniciar backend Flask (Windows / PowerShell)

Abra a pasta `backend` em um terminal do VS Code:

```powershell
cd backend
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
```

Abra `backend/.env` e configure `DB_USER`, `DB_PASSWORD`, `DB_NAME=fitcore_db`.
Gere um segredo aleatório e copie para `APP_SECRET`:

```powershell
.\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_hex(32))"
```

Inicie:

```powershell
.\.venv\Scripts\python.exe run.py
```

Teste `http://127.0.0.1:5000/api/health` no navegador. Esperado:

```json
{"status":"ok","aplicacao":"FitCore","banco":"conectado"}
```

Com o Flask ligado, **outro terminal** pode executar:

```powershell
cd backend
.\.venv\Scripts\python.exe testar_api.py
```

Esse teste cria uma conta descartável, testa os endpoints principais e exclui
os dados de teste. **Se falhar, confira o `.env` e as tabelas primeiro.**

## 4. Iniciar Flutter (outro terminal, na raiz do projeto)

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5000/api
```

No Chrome executado no **mesmo computador** do Flask, `localhost` funciona.
O Flask precisa permanecer ligado enquanto usar o aplicativo.

Para **emulador Android** (`flutter devices`):

```powershell
flutter run -d emulator-5554 --dart-define=API_BASE_URL=http://10.0.2.2:5000/api
```

O `AndroidManifest` de debug permite HTTP **somente para desenvolvimento**.
Para **celular físico** na mesma rede Wi-Fi, coloque `HOST=0.0.0.0` no
`backend/.env` e use `http://IP_DO_COMPUTADOR:5000/api` no `--dart-define`.
Configure o firewall do Windows para permitir a porta 5000 na rede privada.
Não exponha o servidor de desenvolvimento Flask à internet. Acesso real
em produção deve utilizar hospedagem adequada, HTTPS e CORS restrito.

## 5. Testar as ligações ponta a ponta

1. Crie sua própria conta na tela **Cadastrar**. Conta de teste fixa
   `teste@fitcore.com` / `123456` **não existe mais**.
2. Faça **Login** com seu e-mail e senha (mínimo 8 caracteres).
3. Em **Treinos → Catálogo de Exercícios**, consulte os padrões e crie um
   exercício personalizado. Edite e exclua o exercício criado por você.
   Exercícios-padrão não podem ser editados por usuários.
4. Em **Treinos → Novo treino**, crie sua ficha; abra-a e adicione exercícios,
   séries, repetições, ordem, carga e descanso. Edite, remova e reorganize.
5. Clique em **Concluir treino**. O Dashboard e Histórico usarão os dados
   persistidos no banco, inclusive ao reiniciar o aplicativo.
6. Em **Perfil**, altere nome/e-mail, faça logout e login novamente.
7. Em **Esqueceu a senha**, informe o e-mail cadastrado. Se o backend estiver
   em `EMAIL_MODE=console`, **o código gerado aparece somente no terminal
   do Flask** (não é um e-mail real). Verifique-o no app e crie outra senha.

## 6. Envio real de e-mail para a AV2

No `.env` configure `EMAIL_MODE=brevo`, `BREVO_API_KEY` e
`BREVO_FROM_EMAIL` com um remetente verificado. O Flask envia via API do
Brevo (`app/email_sender.py`). Sem as credenciais, deixe `console` para testes;
**não afirme que o e-mail é enviado de verdade no modo console**.

## 7. Estrutura principal

```text
backend/
  app/routes/                    # API, autenticação, perfil, CRUD, histórico
  app/db.py                      # MySQL PyMySQL
  app/security.py                # tokens / proteção de rotas
  app/email_sender.py            # envio de código por API HTTP
  sql/01_estrutura_inicial.sql
  sql/02_tabelas_autenticacao.sql
  run.py, testar_api.py, requirements.txt, .env.example
lib/
  core/api_client.dart           # HTTP + Bearer + tratamento de erros
  app.dart                       # Provider / rotas
  features/auth/                 # telas de cadastro, login, recuperação
  features/treinos/models/      # Models (JSON → Dart)
  features/treinos/data/        # Repository (endpoints)
  features/treinos/logic/       # FitcoreStore / Provider
  features/treinos/presentation/# telas de CRUD, ficha e catálogo
  features/home/presentation/   # Dashboard, histórico, perfil, navbar
  shared/widgets/               # componentes visuais comuns
```

## 8. Entrega do professor

- **Frontend Flutter** no GitHub (sem `.env`, tokens, senhas ou pastas de build).
- **Backend Flask** em ZIP separado (não apenas link do GitHub).
- **Backup MySQL em `.sql`** exportado de Server → Data Export do Workbench,
  contendo tabelas, relacionamentos e dados de demonstração.
- **Relatório técnico**: problema, funcionalidades, modelo ER, endpoints,
  MVVM + Provider, estrutura do projeto, testes e resultados.
- **Apresentação** com Flask e MySQL ligados, demonstrando operações reais.

## 9. Limitações e segurança

Desenvolvimento acadêmico: o armazenamento do token em SharedPreferences e
CORS aberto são **somente para ambiente local**. O código de recuperação no
terminal não equivale a envio real de e-mail. Não exponha senhas, chaves nem
arquivos `.env`, e não utilize as credenciais root para implantação pública.
