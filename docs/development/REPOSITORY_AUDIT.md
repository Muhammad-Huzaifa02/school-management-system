# Repository Audit Report (Phase 0)

**Date:** 2026-12-04  
**Scope:** Full read-only inspection of `school_management_system` repository and attached specifications (`sms.docx`, `sms1.docx`, Batch 55 specification).

---

## 1. Executive Summary

The repository is **not purely empty**: it contains a partial NestJS + Prisma backend (`backend/`), a partial Flutter frontend (`lib/`), a `docker-compose.yml` (PostgreSQL 16 + Redis 7), and an extensive documentation tree (`docs/`, Batches 1–54). However, significant gaps and conflicts exist between the documentation baseline, the Master Prompt (`sms.docx` / `sms1.docx` + SaaS directive), and the existing code:

1. **No Git Repository Initialized:** `git status` reports `fatal: not a git repository`.
2. **Backend is Partial & Lacks Migrations:** `backend/prisma/schema.prisma` defines 23 models and `backend/src/modules/` contains 14 feature modules, but `backend/prisma/migrations/` does not exist yet.
3. **Frontend is Mock-Backed:** `lib/features/*` screens exist for core portals, but feature providers (e.g., `studentsProvider`, `staffProvider`) use local `*MockRepository` classes instead of `ApiClient`.
4. **SaaS Multi-Tenancy Missing:** Current `schema.prisma`, `AuthService`, and `SchoolConfig` (`id = "singleton"`) are strictly single-tenant.
5. **Stack Divergences:** Flutter uses `flutter_riverpod` instead of documented `Provider`; Backend uses `bcrypt` instead of documented `Argon2id`.

---

## 2. Existing Codebase Inventory

### 2.1 Backend (`backend/`)
- **Framework & Tooling:** NestJS 10.3, Prisma 5.9, TypeScript 5.3, Swagger (`@nestjs/swagger`), `class-validator`, `bcrypt` 5.1.1, `bullmq` 5.1.0, `ioredis` 5.3.2 (`backend/package.json`).
- **Implemented Modules (`backend/src/modules/`):**
  - `auth` — JWT login + `getRolePreviewUsers()` (uses `bcrypt`; no refresh tokens, no password recovery, no MFA, no logout revocation).
  - `students` — `StudentsController` / `StudentsService` (admission creation, list/detail, status update).
  - `academics` — `AcademicsController` / `AcademicsService` (timetable slots, attendance upsert, homework, period substitutions).
  - `examinations` — `ExaminationsController` / `ExaminationsService` (schedules, mark entry, gazette report card with hardcoded grading scale).
  - `finance` — `FinanceController` / `FinanceService` (fee challans, fee payments, expenses with hardcoded `EXPENSE_OWNER_THRESHOLD_PKR = 50000` despite `SchoolConfig.expenseOwnerThresholdPkr`).
  - `staff` — `StaffController` / `StaffService` (staff list, leave list/status update, payroll list).
  - `library` — `LibraryController` / `LibraryService` (books & issue records).
  - `transport` — `TransportController` / `TransportService` (vehicles, routes, subscriptions).
  - `approvals` — `ApprovalsController` / `ApprovalsService` (single-stage `ApprovalRequest` without self-approval prevention).
  - `notifications` — `NotificationsController` / `NotificationsService` (DB notifications only; no email/WhatsApp/FCM/WebSockets).
  - `config` — `SchoolConfigController` / `SchoolConfigService` (singleton institutional settings).
  - `reports` — `ReportsController` / `ReportsService` (overview KPIs with hardcoded `monthlySeries` array + CSV fee export).
  - `audit` — `AuditController` / `AuditService` (`AuditLog` persistence).
  - `ai-sentinel` — `AiSentinelController` / `AiSentinelService` (keyword-based mock responses for fees/substitutions + confirmation tokens).
- **Security & Guard Findings:**
  - `RolesGuard` (`backend/src/common/guards/roles.guard.ts`) gives `UserRole.OWNER` unconditional bypass (`if (user.role === UserRole.OWNER) return true;`).
  - `UserRole` enum has both `EXAM_CONTROLLER` and `EXAMINATION_CONTROLLER`, lacks `STUDENT` and `PARENT`, and lacks HR/Workforce Planning sub-roles (`HR_MANAGER`, `DEPARTMENT_HEAD`, etc.).
  - Monetary values in `schema.prisma` use `Float` instead of `Decimal` (`NUMERIC(14,2)`).
  - `main.ts` uses `enableCors({ origin: '*', credentials: true })` and lacks Helmet / rate limiting.

### 2.2 Frontend (`lib/`)
- **Dependencies (`pubspec.yaml`):** `flutter_riverpod: ^2.6.1`, `go_router: ^14.8.1`, `google_fonts: ^6.2.1`, `intl: ^0.20.2`, `uuid: ^4.5.1`, `pdf: ^3.11.1`, `printing: ^5.13.2`, `http: ^1.6.0`.
- **Core (`lib/core/`):**
  - `theme/` (`app_colors.dart`, `app_theme.dart`, `liquid_glass.dart`) — Liquid Glass UI components (`LiquidGlassContainer`, `LiquidGlassCard`, `LiquidGlassBadge`).
  - `responsive/` (`portal_shell.dart`, `responsive_layout.dart`, `global_search_dialog.dart`).
  - `router/app_router.dart` — GoRouter routes for `/login`, `/dashboard`, `/students`, `/academics`, `/examinations`, `/finance`, `/staff`, `/library`, `/transport`, `/ai-assistant`, `/audit`.
  - `network/api_client.dart` — HTTP wrapper (`http://localhost:3000/api/v1`) with in-memory token.
- **Security & Wiring Findings:**
  - `lib/main.dart` sets `title: 'Swiss Science School'`, conflicting with `test/widget_test.dart` (`Govt. Central Model School`) and backend docs.
  - `AuthNotifier` (`lib/features/auth/presentation/auth_provider.dart`) falls back to offline/demo login when the backend is unreachable and embeds `r'Admin@123'` in `loginAsRole`.
  - `PortalShell._getNavItemsForRole` returns the exact same 10 navigation items regardless of user role.
  - Feature screens (`dashboard`, `students`, `academics`, `examinations`, `finance`, `staff`, `library`, `transport`, `audit`, `ai_assistant`) rely largely on mock data/services rather than live APIs.

### 2.3 Infrastructure & Tests
- `docker-compose.yml` defines PostgreSQL 16 and Redis 7 containers only (no backend Dockerfile, no MinIO/S3, no monitoring stack, no `.github/workflows/`).
- `test/widget_test.dart` has 1 smoke test; `backend/` has no `test/` or `*.spec.ts` files (`package.json` has no `test` script).
