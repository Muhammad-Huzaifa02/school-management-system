# Development Environment Setup

**Verified Toolchain Baseline (2026-12-04):**
- **Flutter:** `3.47.5` (Dart `3.13.4`)
- **Node.js:** `v24.22.1` (`npm 11.19.1`)
- **Database & Cache:** PostgreSQL 16 + Redis 7 (`docker-compose.yml`)
- **ORM:** Prisma `5.9.0`

---

## 1. Prerequisites

1. Install Flutter SDK (`>= 3.47`) and verify `flutter doctor`.
2. Install Node.js (`>= 20 LTS` / `24.x`) and npm.
3. Install Docker Desktop (for local PostgreSQL 16 and Redis 7) or run local PostgreSQL 16 and Redis 7 services.

## 2. Infrastructure Startup

```bash
docker compose up -d
```

Services started by `docker-compose.yml`:
- PostgreSQL 16 on `localhost:5432` (`gcms_sms_db`)
- Redis 7 on `localhost:6379`

## 3. Backend Setup (`backend/`)

```bash
cd backend
cp .env.example .env   # Configure local DATABASE_URL, JWT_SECRET, REDIS_HOST
npm install
npx prisma generate
npm run build
```

Run in development mode:
```bash
npm run start:dev
```
Swagger OpenAPI docs are served at `http://localhost:3000/api/docs` (REST base: `http://localhost:3000/api/v1`).

## 4. Frontend Setup (Repository Root)

```bash
flutter pub get
flutter analyze --no-pub
flutter test
```

Run on target platforms:
```bash
flutter run -d chrome      # Web
flutter run -d windows     # Windows Desktop
```

## 5. Security Note

Never commit `.env` or `backend/.env` files. Only `.env.example` templates are tracked in Git.
