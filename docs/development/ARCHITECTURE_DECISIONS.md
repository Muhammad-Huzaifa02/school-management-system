# Architecture Decision Records (ADRs)

**Date:** 2026-12-04

---

## ADR-001: Modular Monolith Backend & Multiplatform Flutter Frontend
- **Status:** Accepted
- **Context:** System requires strong transactional consistency across academics, HR, finance, and governance across Web, Windows, Android, and iOS.
- **Decision:** Single NestJS modular monolith backed by PostgreSQL 16 + Prisma + Redis/BullMQ, consumed by one Flutter codebase over `/api/v1/` REST and WebSockets.
- **Consequences:** Clear internal module boundaries and transactional outbox are mandatory to avoid tight coupling.

## ADR-002: Multi-Tenant SaaS Isolation — Separate PostgreSQL Schema per Tenant School
- **Status:** Accepted (User Governance Decision, 2026-12-04)
- **Context:** Existing `PRD.md`, `sms.docx`, and `schema.prisma` (`SchoolConfig.id = "singleton"`) assumed a single-campus deployment. User directive requires a SaaS model.
- **Decision:** Implement a **schema-per-tenant** PostgreSQL SaaS architecture:
  - `public` schema acts as the **SaaS Control Plane** (`tenants`, `tenant_schemas`, `tenant_subscriptions`, `platform_users`, `tenant_provisioning_jobs`, `platform_audit_logs`).
  - Each onboarded school receives an isolated PostgreSQL schema (`tenant_<slug>`) containing all operational ERP/LMS/HR/Workforce tables.
  - Requests resolve tenant context (via subdomain / `X-Tenant-Slug` header / JWT `tenantId` + `schemaName` claim) and execute Prisma operations against the tenant's isolated schema.
  - S3 object keys and BullMQ job payloads include explicit `tenantId` / `schemaName` scoping.
- **Consequences:** Strong tenant data isolation; requires a dedicated tenant schema migration runner and connection/schema routing middleware in Phase 2.

## ADR-003: Frontend State Management — Adopt `flutter_riverpod`
- **Status:** Accepted (User Governance Decision, 2026-12-04)
- **Context:** Root docs (`PRD.md`, `architecture.md`, `AGENTS.md`) specified `Provider`, while `pubspec.yaml` and all `lib/features/*` modules are built on `flutter_riverpod: ^2.6.1`.
- **Decision:** Standardize on `flutter_riverpod` across the Flutter application rather than rewriting existing screens to `package:provider`.
- **Consequences:** Preserves existing routing/theme/feature structure; requires refactoring mock-backed `StateNotifier`s to consume `ApiClient` services cleanly.

## ADR-004: Password Hashing — Migrate from `bcrypt` to `Argon2id`
- **Status:** Accepted (Security Baseline + User Confirmation, 2026-12-04)
- **Context:** `backend/src/modules/auth/auth.service.ts` currently uses `bcrypt`. Security specifications mandate `Argon2id`.
- **Decision:** Replace `bcrypt` with `argon2` (`argon2id`) in Phase 3 Auth hardening, updating seeds and session management.

## ADR-005: Exact Decimal Arithmetic for Financial & FTE Fields
- **Status:** Accepted (Database Baseline + User Confirmation, 2026-12-04)
- **Context:** `backend/prisma/schema.prisma` currently uses `Float` for fees, expenses, salaries, allowances, deductions, and exam marks.
- **Decision:** Migrate monetary columns to `@db.Decimal(14, 2)` and FTE/ratio columns to `@db.Decimal(6, 2)`.

## ADR-006: Dynamic Per-Tenant SaaS Branding
- **Status:** Accepted (User Governance Decision, 2026-12-04)
- **Context:** Prompt specifies `Swiss Science School` while existing backend/docs reference `Govt. Central Model School, Lahore`.
- **Decision:** Remove hardcoded school names from UI/API defaults; render school identity, logo, currency, timezone, and thresholds dynamically from the active tenant's `SchoolConfig`, seeding **Swiss Science School** as the flagship default tenant and **Govt. Central Model School, Lahore** as an additional reference tenant.
