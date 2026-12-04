# Development Changelog

All notable architecture, code, database, API, security, and verification changes are recorded here.

## [Unreleased]

### 2026-12-04 — Phase 0 Repository & Documentation Audit
- **Documentation Added:** Created `docs/development/` tracking suite (`REPOSITORY_AUDIT.md`, `DOCUMENTATION_COVERAGE.md`, `MODULE_DEPENDENCY_MAP.md`, `DEVELOPMENT_MASTER_PLAN.md`, `IMPLEMENTATION_STATUS.md`, `REQUIREMENTS_TRACEABILITY.md`, `ARCHITECTURE_DECISIONS.md`, `PENDING_DECISIONS.md`, `CHANGELOG.md`, `KNOWN_ISSUES.md`).
- **Audit Scope:** Inspected `backend/`, `lib/`, `test/`, `docs/` (Batches 1–54), Batch 55 prompt specification, `C:\Users\seith\Desktop\sms.docx`, and `C:\Users\seith\Desktop\sms1.docx`.
- **Implementation Status:** No application source files modified during Phase 0 audit.

### 2026-12-04 — Phase 1 Development Environment & Project Initialization
- **Governance Decisions Recorded:** Approved `ADR-002` (Separate PostgreSQL schema per tenant school), `ADR-003` (`flutter_riverpod`), `ADR-004` (`Argon2id` migration target), `ADR-005` (`Decimal` migration target), `ADR-006` (Dynamic per-tenant branding defaulting to `Swiss Science School`).
- **Environment & CI:** Initialized Git repository, updated `.gitignore` to exclude `.env` / `backend/.env` / `backend/node_modules/` / `backend/dist/`, created `docs/devops/development-environment.md` and `.github/workflows/ci.yml`.
- **Fixed:** Resolved `ChallanStatus.displayName` missing extension import in `lib/core/responsive/global_search_dialog.dart` and removed unused imports in `login_screen.dart` and `notifications_dialog.dart`.
- **Verification:** `flutter analyze --no-pub` (0 issues), `flutter test` (1/1 passed), `npm run build` in `backend/` (passed).

### 2026-12-04 — Phase 2 Core System Foundation
- **Multi-Tenant SaaS Foundation (`ADR-002`, `ADR-006`):** Added `backend/prisma/platform.schema.prisma` (`public` SaaS control plane), `TenancyModule` (`TenantContext` via `AsyncLocalStorage`, `TenantPrismaService` schema client pooling, `TenantResolutionMiddleware`, `/api/v1/tenants/resolve/:slug`, and authenticated schema provisioning `POST /api/v1/tenants`), plus transparent tenant-aware `PrismaService` proxy.
- **Database Schema & Migrations (`ADR-005`):** Converted monetary columns to `@db.Decimal(14, 2)` and exam marks to `@db.Decimal(6, 2)`, added `OutboxEvent` (`outbox_events`), updated `SchoolConfig` for dynamic tenant branding (`Swiss Science School` default), generated baseline SQL migrations (`backend/prisma/migrations/202612040001_tenant_baseline/` and `backend/prisma/platform-migrations/202612040001_platform_baseline/`), and updated `backend/prisma/seed.ts` with synthetic multi-tenant seeding (`swiss-science` and `gcms-lahore`).
- **Backend Core Hardening & Diagnostics:** Added `env.validation.ts`, `helmet`, explicit `CORS_ORIGINS` allowlist, `@nestjs/throttler`, `CorrelationIdMiddleware`, `GlobalExceptionFilter`, `PaginationQueryDto`, and `HealthModule` (`/api/v1/health` and `/api/v1/health/ready`). Updated `FinanceService`, `ReportsService`, `ExaminationsService`, `ApprovalsService`, `SchoolConfigService`, `AiSentinelService`, `AuthModule`, and `JwtStrategy`.
- **Flutter Core Foundation:** Added `lib/core/config/app_config.dart`, upgraded `ApiClient` (`X-Tenant-Slug`, `X-Correlation-Id`, `put`/`delete`, structured error parsing), created `lib/core/theme/liquid_glass_states.dart` (`LiquidGlassLoadingState`, `LiquidGlassEmptyState`, `LiquidGlassErrorState`, `LiquidGlassButton`), updated `SchoolConfigNotifier` and wired dynamic tenant branding into `main.dart`, `login_screen.dart`, `portal_shell.dart`, and `settings_screen.dart`.
- **Verification:** `npm run prisma:generate` (exit `0`), `npm run build` (exit `0`), `npm test` (6 suites, 20/20 passed), `flutter analyze --no-pub` (0 issues), `flutter test` (8/8 passed). Live PostgreSQL migration/seed execution remains unverified until Docker/PostgreSQL is started.
