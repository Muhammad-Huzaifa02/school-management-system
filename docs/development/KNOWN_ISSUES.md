# Known Issues & Technical Debt Register

**Last Updated:** 2026-12-04 (Post-Phase 2)

---

## 1. Critical Security & Integrity Issues Remaining (Scheduled for Phase 3+)

1. **`RolesGuard` Unconditional `OWNER` Bypass (`backend/src/common/guards/roles.guard.ts`):** `OWNER` bypasses `@Roles(...)` checks, violating segregation-of-duties rules (`AGENTS.md` §8–9: Owner does not directly edit ordinary operational records). *(Phase 3)*
2. **Offline Demo Auth Fallback (`lib/features/auth/presentation/auth_provider.dart`):** When the backend is unreachable, `AuthNotifier.login` silently authenticates a mock account (`isLiveBackend: false`), and `loginAsRole` embeds `r'Admin@123'`. *(Phase 3)*
3. **Self-Approval Not Blocked (`backend/src/modules/approvals/approvals.service.ts`):** `decide()` does not verify `request.requestedById !== user.id`. *(Phase 3)*
4. **Password Hashing Uses `bcrypt` Instead of `Argon2id` (`backend/src/modules/auth/auth.service.ts`):** Conflicts with security specifications (`ADR-004`). *(Phase 3)*
5. **No Refresh Tokens / Session Revocation / Password Recovery:** `AuthService` issues a single 24h JWT access token only; `TenancyController` uses `UserRole.OWNER` until `PlatformUser` auth is wired. *(Phase 3)*
6. **Role Coverage Gap:** `UserRole` enum in Prisma has duplicate `EXAM_CONTROLLER`/`EXAMINATION_CONTROLLER` and lacks `STUDENT`, `PARENT`, and Batch 55 HR/Workforce roles; `PortalShell` does not filter navigation items by role. *(Phase 3–5)*

## 2. Functional, Infrastructure & Verification Gaps

7. **Local Docker / PostgreSQL / Redis Not Running:** Baseline SQL migrations and multi-tenant seed scripts are created, but live `prisma migrate deploy`, `prisma db seed`, and live PostgreSQL/Redis readiness tests remain blocked until Docker Desktop or local PostgreSQL 16 + Redis 7 are started.
8. **Frontend Feature Mock Repositories:** `studentsProvider`, `staffProvider`, and other feature providers still use hardcoded `*MockRepository` classes instead of `ApiClient`. *(Phases 5–13)*
9. **Hardcoded Dashboard / AI / Exam Data:**
   - `ReportsService.getInstitutionalOverview()` returns a hardcoded `monthlySeries` array. *(Phase 5 / 15)*
   - `ExaminationsService.getGazetteReportCard()` returns hardcoded `positionInClass: 2` and hardcoded grade boundaries. *(Phase 10)*
   - `AiSentinelService` returns hardcoded March 2026 fee & teacher substitution demo strings. *(Phase 16)*
10. **Remaining Hardcoded Campus References in Feature Mocks/Dialogs:** Phase 2 converted `main.dart`, `login_screen.dart`, `portal_shell.dart`, `settings_screen.dart`, `app_settings_provider.dart`, `ReportsService`, `SchoolConfigService`, `AiSentinelService`, and `seed.ts` to dynamic tenant branding; remaining mock repositories and PDF dialog templates will be migrated as each feature module moves from mock to live API in Phases 5–12.
11. **Outbox Worker Consumer:** `outbox_events` schema table is in place; BullMQ outbox publisher & retry workers will be implemented in Phase 14.

## 3. Resolved in Phase 2

- **Fixed:** Floating-point money & marks (`Float` -> `@db.Decimal(14, 2)` / `@db.Decimal(6, 2)` in `schema.prisma`, `ADR-005`).
- **Fixed:** `FinanceService` hardcoded `EXPENSE_OWNER_THRESHOLD_PKR = 50000` now reads tenant `SchoolConfig.expenseOwnerThresholdPkr`.
- **Fixed:** Permissive CORS (`origin: '*'`) & missing security middleware -> added `helmet`, explicit `CORS_ORIGINS` allowlist, `@nestjs/throttler`, `CorrelationIdMiddleware`, and `GlobalExceptionFilter`.
- **Fixed:** Hardcoded JWT secret fallback removed from `auth.module.ts` and `jwt.strategy.ts` (moved to `env.validation.ts`).
- **Fixed:** Missing Prisma migrations directory -> baseline SQL migrations generated for both tenant and platform schemas.
- **Fixed:** Zero backend tests -> added Jest + Supertest harness with 6 test suites (20 tests).
- **Fixed:** `main.dart` vs `login_screen.dart` / `test/widget_test.dart` branding mismatch resolved via dynamic `SchoolConfigNotifier` defaulting to `Swiss Science School` (`ADR-006`).
