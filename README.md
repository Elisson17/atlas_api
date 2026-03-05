# Atlas API

API backend do **Atlas** — uma ferramenta de gerenciamento de projetos inspirada no Trello, Notion e GitHub Projects. Construído como projeto de portfólio demonstrando uma API Rails completa com capacidades em tempo real.

## Stack Tecnológica

- **Ruby** 3.4.8
- **Rails** 8.x (apenas API)
- **PostgreSQL** — Banco de dados principal
- **Redis** — Cache, ActionCable, Sidekiq
- **Sidekiq** — Processamento de tarefas em segundo plano
- **Devise** — Autenticação (com confirmação por email)
- **JWT** — Tokens de acesso stateless (15 min) + tokens de atualização com banco de dados (30 dias)
- **ActionCable** — WebSocket para atualizações em tempo real e presença de usuários
- **ActiveStorage + MinIO/S3** — Upload de arquivos
- **Jbuilder** — Views JSON
- **RSpec** — Suite de testes (198 specs)

## Funcionalidades

- Cadastro de usuário com confirmação por email e Google OAuth
- Boards pessoais e de equipe com códigos de convite
- Boards favoritos com ordenação personalizada
- Colunas com ordenação por arrastar e soltar
- Cartões com prioridade, etiquetas, responsáveis, datas e anexos
- Comentários em cartões (qualquer membro do board)
- Log de atividades rastreando todas as alterações nos cartões
- Atualizações em tempo real via WebSockets (CRUD de cartões, presença, notificações)
- Detecção de presença do usuário (online/ausente/offline via visibilidade da aba)
- Limitação de requisições e cabeçalhos de segurança

## Diagrama de Relacionamento de Entidades

```
┌──────────┐       ┌─────────────────┐
│  users   │1─────*│ refresh_tokens  │
│          │       └─────────────────┘
│          │1─────*┌─────────────────┐
│          │       │  notifications  │
│          │       └─────────────────┘
│          │
│          │1─(owner)──*┌──────────┐
│          │            │  boards  │
│          │            │          │
│          │*───────────│          │*──1┌──────────┐
│          │ board_     │          │    │  labels  │
│          │ members    │          │    └──────────┘
│          │            │          │         │*
│          │*───────────│          │    ┌────┴──────┐
│          │ board_     └────┬─────┘    │card_labels│
│          │ favorites       │1         └────┬──────┘
│          │                 │               │*
│          │           ┌─────┴─────┐   ┌─────┴─────┐
│          │           │  columns  │   │           │
│          │           └─────┬─────┘   │           │
│          │                 │1        │           │
│          │           ┌─────┴─────┐   │           │
│          │*─(creator)│   cards   │*──┘           │
│          │*─(assign) │           │               │
│          │           │           │1─────*┌───────┴──┐
│          │*──────────│           │       │ comments  │
│          │ comments  │           │       └──────────┘
│          │           │           │1─────*┌──────────┐
│          │*──────────│           │       │activities │
│          │ activities└───────────┘       └──────────┘
└──────────┘
```

### Tabelas (12)

| Tabela | Descrição |
|--------|-----------|
| `users` | Autenticação, perfil, status online |
| `refresh_tokens` | Tokens de atualização multi-sessão por dispositivo |
| `boards` | Boards pessoais e de equipe com códigos de convite |
| `board_members` | Tabela de junção usuário-board com papéis (membro/admin) |
| `board_favorites` | Favoritos do usuário com ordenação personalizada |
| `columns` | Colunas do board com nome, cor e posição |
| `cards` | Cartões com título, descrição, prioridade, datas, posição |
| `labels` | Etiquetas com escopo no board com nome e cor |
| `card_labels` | Tabela de junção cartão-etiqueta |
| `comments` | Comentários nos cartões de qualquer membro do board |
| `activities` | Log de atividades imutável com metadados JSONB |
| `notifications` | Notificações do usuário com status lido/não lido |

## Endpoints da API

### Autenticação
```
POST   /api/v1/auth/register        Registrar novo usuário
POST   /api/v1/auth/login           Login (retorna JWT + token de atualização)
DELETE /api/v1/auth/logout           Logout (revogar token de atualização)
DELETE /api/v1/auth/logout_all       Revogar todas as sessões
POST   /api/v1/auth/refresh          Atualizar token de acesso
POST   /api/v1/auth/google           Login/registro com Google
POST   /api/v1/auth/password/forgot  Solicitar redefinição de senha
PATCH  /api/v1/auth/password/reset   Redefinir senha com token
GET    /api/v1/auth/confirm          Confirmar email
POST   /api/v1/auth/confirm/resend   Reenviar confirmação
```

### Perfil
```
GET    /api/v1/profile               Obter perfil do usuário atual
PATCH  /api/v1/profile               Atualizar perfil
PATCH  /api/v1/profile/avatar        Enviar avatar
PATCH  /api/v1/profile/password      Alterar senha
POST   /api/v1/profile/google/connect     Conectar conta Google
DELETE /api/v1/profile/google/disconnect  Desconectar conta Google
```

### Boards
```
GET    /api/v1/boards                Listar boards acessíveis
POST   /api/v1/boards                Criar board
GET    /api/v1/boards/:id            Exibir board
PATCH  /api/v1/boards/:id            Atualizar board
DELETE /api/v1/boards/:id            Excluir board
POST   /api/v1/boards/join           Entrar em board de equipe via código de convite
POST   /api/v1/boards/:id/regenerate_invite_code
```

### Membros do Board e Favoritos
```
GET    /api/v1/boards/:id/members    Listar membros
PATCH  /api/v1/boards/:id/members/:id  Alterar papel do membro
DELETE /api/v1/boards/:id/members/:id  Remover membro
POST   /api/v1/boards/:id/favorite   Favoritar um board
DELETE /api/v1/boards/:id/favorite   Desfavoritar um board
```

### Colunas
```
GET    /api/v1/boards/:id/columns    Listar colunas com cartões
POST   /api/v1/boards/:id/columns    Criar coluna
PATCH  /api/v1/columns/:id           Atualizar coluna
DELETE /api/v1/columns/:id           Excluir coluna
PATCH  /api/v1/columns/reorder       Reordenar colunas
```

### Cartões
```
GET    /api/v1/columns/:id/cards     Listar cartões na coluna
POST   /api/v1/columns/:id/cards     Criar cartão
GET    /api/v1/cards/:id             Exibir cartão (com etiquetas, responsável, etc.)
PATCH  /api/v1/cards/:id             Atualizar cartão
DELETE /api/v1/cards/:id             Excluir cartão
PATCH  /api/v1/cards/:id/move        Mover cartão (coluna + posição)
```

### Etiquetas, Comentários, Atividades, Notificações
```
GET/POST   /api/v1/boards/:id/labels
PATCH/DEL  /api/v1/labels/:id
POST       /api/v1/cards/:id/labels     Adicionar etiqueta ao cartão
DELETE     /api/v1/card_labels/:id       Remover etiqueta do cartão
GET/POST   /api/v1/cards/:id/comments
PATCH/DEL  /api/v1/comments/:id
GET        /api/v1/cards/:id/activities
GET        /api/v1/notifications
PATCH      /api/v1/notifications/:id/read
PATCH      /api/v1/notifications/read_all
```

### Canais WebSocket
```
BoardChannel         board_#{id}              CRUD de cartões/colunas/etiquetas, membros
CardChannel          card_#{id}               Comentários, atividades
PresenceChannel      presence_board_#{id}     Status online/ausente/offline
NotificationChannel  notifications_#{user_id} Notificações em tempo real
```

## Configuração

### Pré-requisitos
- Ruby 3.4.8
- PostgreSQL 16+
- Redis 7+
- MinIO ou armazenamento compatível com S3

### Instalação

```bash
git clone <url-do-repositorio>
cd atlas_api
cp .env.example .env    # Edite com suas credenciais
bundle install
rails db:create db:migrate db:seed
```

### Executando

```bash
# Iniciar servidor Rails
bin/rails server

# Iniciar Sidekiq (terminal separado)
bundle exec sidekiq

# Iniciar Redis (se não estiver rodando)
redis-server
```

### Executando Testes

```bash
bundle exec rspec
```

## Variáveis de Ambiente

| Variável | Descrição | Padrão |
|----------|-----------|--------|
| `REDIS_URL` | URL de conexão do Redis | `redis://localhost:6379/0` |
| `JWT_SECRET_KEY` | Segredo para assinatura JWT | fallback `secret_key_base` |
| `GOOGLE_CLIENT_ID` | ID do cliente Google OAuth | — |
| `MINIO_ENDPOINT` | Endpoint MinIO/S3 | — |
| `MINIO_ACCESS_KEY_ID` | Chave de acesso MinIO | — |
| `MINIO_SECRET_ACCESS_KEY` | Chave secreta MinIO | — |
| `MINIO_BUCKET` | Nome do bucket de armazenamento | `atlas-uploads` |
| `FRONTEND_URL` | URL do frontend Next.js (CORS) | `http://localhost:3001` |
| `DB_HOST` | Host do PostgreSQL | `localhost` |
| `DB_PORT` | Porta do PostgreSQL | `5432` |
| `DB_USERNAME` | Usuário do PostgreSQL | `postgres` |
| `DB_PASSWORD` | Senha do PostgreSQL | `postgres` |

## Dados de Teste (Seed)

Execute `rails db:seed` para popular o banco de dados com:
- 10 usuários (login: `admin@atlas.dev` / `password123`)
- 15 boards (pessoais + equipe)
- 72 colunas, 499 cartões, 84 etiquetas
- 966 comentários, 1235 atividades, 54 notificações

## Arquitetura

```
app/
├── channels/          Canais ActionCable (Board, Card, Presence, Notification)
├── controllers/
│   └── api/v1/        Controllers da API versionada
│       ├── auth/      Autenticação (registro, login, tokens, google, senhas)
│       └── ...        Controllers de recursos
├── errors/            Classes de erro customizadas
├── jobs/              Tarefas em segundo plano (limpeza de tokens, limpeza de notificações)
├── models/            Models ActiveRecord com validações e associações
├── services/          Lógica de negócio (TokenService, GoogleAuthService, FileService, ActivityTracker)
└── views/api/v1/      Views JSON com Jbuilder
```

## Licença

Este projeto é para fins de portfólio e educacionais.
