# Atlas API

Backend API for **Atlas** — a project management tool inspired by Trello, Notion, and GitHub Projects. Built as a portfolio project demonstrating a full-featured Rails API with real-time capabilities.

## Tech Stack

- **Ruby** 3.4.8
- **Rails** 8.x (API-only)
- **PostgreSQL** — Primary database
- **Redis** — Caching, ActionCable, Sidekiq
- **Sidekiq** — Background job processing
- **Devise** — Authentication (with email confirmation)
- **JWT** — Stateless access tokens (15 min) + database-backed refresh tokens (30 days)
- **ActionCable** — WebSocket for real-time updates and user presence
- **ActiveStorage + MinIO/S3** — File uploads
- **Jbuilder** — JSON views
- **RSpec** — Test suite (198 specs)

## Features

- User registration with email confirmation and Google OAuth
- Personal and team boards with invite codes
- Board favorites with custom ordering
- Columns with drag-and-drop ordering
- Cards with priority, labels, assignees, dates, and attachments
- Comments on cards (any board member)
- Activity log tracking all card changes
- Real-time updates via WebSockets (card CRUD, presence, notifications)
- User presence detection (online/away/offline via tab visibility)
- Rate limiting and security headers

## Entity Relationship Diagram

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

### Tables (12)

| Table | Description |
|-------|-------------|
| `users` | Authentication, profile, online status |
| `refresh_tokens` | Multi-session refresh tokens per device |
| `boards` | Personal and team boards with invite codes |
| `board_members` | User-board join table with roles (member/admin) |
| `board_favorites` | User favorites with custom position ordering |
| `columns` | Board columns with name, color, and position |
| `cards` | Cards with title, description, priority, dates, position |
| `labels` | Board-scoped labels with name and color |
| `card_labels` | Card-label join table |
| `comments` | Card comments from any board member |
| `activities` | Immutable activity log with JSONB metadata |
| `notifications` | User notifications with read/unread status |

## API Endpoints

### Authentication
```
POST   /api/v1/auth/register        Register new user
POST   /api/v1/auth/login           Login (returns JWT + refresh token)
DELETE /api/v1/auth/logout           Logout (revoke refresh token)
DELETE /api/v1/auth/logout_all       Revoke all sessions
POST   /api/v1/auth/refresh          Refresh access token
POST   /api/v1/auth/google           Login/register with Google
POST   /api/v1/auth/password/forgot  Request password reset
PATCH  /api/v1/auth/password/reset   Reset password with token
GET    /api/v1/auth/confirm          Confirm email
POST   /api/v1/auth/confirm/resend   Resend confirmation
```

### Profile
```
GET    /api/v1/profile               Get current user profile
PATCH  /api/v1/profile               Update profile
PATCH  /api/v1/profile/avatar        Upload avatar
PATCH  /api/v1/profile/password      Change password
POST   /api/v1/profile/google/connect     Connect Google account
DELETE /api/v1/profile/google/disconnect  Disconnect Google account
```

### Boards
```
GET    /api/v1/boards                List accessible boards
POST   /api/v1/boards                Create board
GET    /api/v1/boards/:id            Show board
PATCH  /api/v1/boards/:id            Update board
DELETE /api/v1/boards/:id            Delete board
POST   /api/v1/boards/join           Join team board via invite code
POST   /api/v1/boards/:id/regenerate_invite_code
```

### Board Members & Favorites
```
GET    /api/v1/boards/:id/members    List members
PATCH  /api/v1/boards/:id/members/:id  Change member role
DELETE /api/v1/boards/:id/members/:id  Remove member
POST   /api/v1/boards/:id/favorite   Favorite a board
DELETE /api/v1/boards/:id/favorite   Unfavorite a board
```

### Columns
```
GET    /api/v1/boards/:id/columns    List columns with cards
POST   /api/v1/boards/:id/columns    Create column
PATCH  /api/v1/columns/:id           Update column
DELETE /api/v1/columns/:id           Delete column
PATCH  /api/v1/columns/reorder       Reorder columns
```

### Cards
```
GET    /api/v1/columns/:id/cards     List cards in column
POST   /api/v1/columns/:id/cards     Create card
GET    /api/v1/cards/:id             Show card (with labels, assignee, etc.)
PATCH  /api/v1/cards/:id             Update card
DELETE /api/v1/cards/:id             Delete card
PATCH  /api/v1/cards/:id/move        Move card (column + position)
```

### Labels, Comments, Activities, Notifications
```
GET/POST   /api/v1/boards/:id/labels
PATCH/DEL  /api/v1/labels/:id
POST       /api/v1/cards/:id/labels     Add label to card
DELETE     /api/v1/card_labels/:id       Remove label from card
GET/POST   /api/v1/cards/:id/comments
PATCH/DEL  /api/v1/comments/:id
GET        /api/v1/cards/:id/activities
GET        /api/v1/notifications
PATCH      /api/v1/notifications/:id/read
PATCH      /api/v1/notifications/read_all
```

### WebSocket Channels
```
BoardChannel         board_#{id}              Card/column/label CRUD, members
CardChannel          card_#{id}               Comments, activities
PresenceChannel      presence_board_#{id}     Online/away/offline status
NotificationChannel  notifications_#{user_id} Real-time notifications
```

## Setup

### Prerequisites
- Ruby 3.4.8
- PostgreSQL 16+
- Redis 7+
- MinIO or S3-compatible storage

### Installation

```bash
git clone <repo-url>
cd atlas_api
cp .env.example .env    # Edit with your credentials
bundle install
rails db:create db:migrate db:seed
```

### Running

```bash
# Start Rails server
bin/rails server

# Start Sidekiq (separate terminal)
bundle exec sidekiq

# Start Redis (if not running)
redis-server
```

### Running Tests

```bash
bundle exec rspec
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `REDIS_URL` | Redis connection URL | `redis://localhost:6379/0` |
| `JWT_SECRET_KEY` | Secret for JWT signing | `secret_key_base` fallback |
| `GOOGLE_CLIENT_ID` | Google OAuth client ID | — |
| `MINIO_ENDPOINT` | MinIO/S3 endpoint | — |
| `MINIO_ACCESS_KEY_ID` | MinIO access key | — |
| `MINIO_SECRET_ACCESS_KEY` | MinIO secret key | — |
| `MINIO_BUCKET` | Storage bucket name | `atlas-uploads` |
| `FRONTEND_URL` | Next.js frontend URL (CORS) | `http://localhost:3001` |
| `DB_HOST` | PostgreSQL host | `localhost` |
| `DB_PORT` | PostgreSQL port | `5432` |
| `DB_USERNAME` | PostgreSQL username | `postgres` |
| `DB_PASSWORD` | PostgreSQL password | `postgres` |

## Seed Data

Run `rails db:seed` to populate the database with:
- 10 users (login: `admin@atlas.dev` / `password123`)
- 15 boards (personal + team)
- 72 columns, 499 cards, 84 labels
- 966 comments, 1235 activities, 54 notifications

## Architecture

```
app/
├── channels/          ActionCable channels (Board, Card, Presence, Notification)
├── controllers/
│   └── api/v1/        Versioned API controllers
│       ├── auth/      Authentication (register, login, tokens, google, passwords)
│       └── ...        Resource controllers
├── errors/            Custom error classes
├── jobs/              Background jobs (token cleanup, notification cleanup)
├── models/            ActiveRecord models with validations and associations
├── services/          Business logic (TokenService, GoogleAuthService, FileService, ActivityTracker)
└── views/api/v1/      Jbuilder JSON views
```

## License

This project is for portfolio and educational purposes.
