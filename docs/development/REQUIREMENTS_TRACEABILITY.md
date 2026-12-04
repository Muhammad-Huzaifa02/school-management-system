# Requirements Traceability Matrix

**Date:** 2026-12-04  
**Baseline:** `docs/requirements/functional-requirements.md`, `sms.docx` (SRS Sections 1–21), Batch 55 Specification

| Req ID | Documentation Source | Responsible Module | Implementation Reference | Test Reference | Verification Status |
|---|---|---|---|---|---|
| **FR-AUTH-001..010** | `functional-requirements.md`, `sms.docx` §11 | `AuthModule` | `backend/src/modules/auth/` (partial: login only, `bcrypt`) | None | `Implemented — Not Verified` |
| **FR-CONFIG-001..010** | `functional-requirements.md`, `sms.docx` §14 | `SchoolConfigModule` | `backend/src/modules/config/` (`SchoolConfig` singleton only) | None | `Implemented — Not Verified` |
| **FR-DASH-001..008** | `functional-requirements.md`, `sms.docx` §12 | `ReportsModule`, `dashboard/` | `backend/src/modules/reports/`, `lib/features/dashboard/` | None | `Implemented — Not Verified` |
| **FR-STU-001..012** | `functional-requirements.md`, `sms1.docx` Stage 12 | `StudentsModule`, `students/` | `backend/src/modules/students/`, `lib/features/students/` (mock) | None | `Implemented — Not Verified` |
| **FR-ADM-001..010** | `functional-requirements.md`, `sms1.docx` Stage 12 | `StudentsModule`, `students/` | Partial in `StudentsService.createAdmission` | None | `Implemented — Not Verified` |
| **FR-HR-001..011** | `functional-requirements.md`, `sms1.docx` Stage 13 | `StaffModule`, `staff/` | `backend/src/modules/staff/`, `lib/features/staff/` (mock) | None | `Implemented — Not Verified` |
| **FR-ATT-001..010** | `functional-requirements.md`, `sms1.docx` Stage 14 | `AcademicsModule` (student only) | `AcademicsService.recordAttendance` | None | `Implemented — Not Verified` |
| **FR-TIME-001..** | `functional-requirements.md` | `AcademicsModule` | `AcademicsService.getTimetable`, `PeriodSubstitution` | None | `Implemented — Not Verified` |
| **FR-EXAM-001..** | `sms.docx` | `ExaminationsModule` | `backend/src/modules/examinations/` | None | `Implemented — Not Verified` |
| **FR-FIN-001..** | `sms.docx`, `docs/finance/` | `FinanceModule` | `backend/src/modules/finance/` | None | `Implemented — Not Verified` |
| **FR-LIB-001..** | `docs/library-management-system/` | `LibraryModule` | `backend/src/modules/library/` | None | `Implemented — Not Verified` |
| **FR-TRN-001..** | `docs/transport-management-system/` | `TransportModule` | `backend/src/modules/transport/` | None | `Implemented — Not Verified` |
| **FR-NOT-001..132** | `sms.docx` §13 | `NotificationsModule` | `backend/src/modules/notifications/` (DB only) | None | `Implemented — Not Verified` |
| **FR-DOC-001..133** | `sms.docx` §14 | `DocumentsModule` (Planned) | `StudentDocument` only | None | `Not Started` |
| **PLAT-TEN-001..005** | `ADR-002`, `ADR-006`, SaaS Prompt | `TenancyModule`, `platform.schema.prisma`, `AppSettingsProvider` | `backend/src/modules/tenancy/`, `lib/core/settings/app_settings_provider.dart` | `tenant-context.spec.ts`, `tenancy.controller.spec.ts`, `app_settings_provider_test.dart` | `Verified (Mocked DB)` |
| **PLAT-CORE-001..006** | `AGENTS.md` §5, §7, §12, §13; `ADR-005` | `HealthModule`, `GlobalExceptionFilter`, `env.validation`, `LiquidGlassStates` | `backend/src/main.ts`, `backend/prisma/migrations/`, `lib/core/theme/liquid_glass_states.dart` | `env.validation.spec.ts`, `global-exception.filter.spec.ts`, `pagination-query.dto.spec.ts`, `health.controller.spec.ts`, `api_client_test.dart`, `liquid_glass_states_test.dart` | `Verified (Offline Tests)` |
| **B55-WP-001..** | Batch 55 Docs 01–28 | `WorkforcePlanningModule` (Planned) | None | None | `Requires Institutional Decision` |
