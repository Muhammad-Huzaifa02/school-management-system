# Pending Decisions Register (Development & Institutional)

**Date:** 2026-12-04  
**Baseline Reference:** Extends [`docs/requirements/pending-decisions.md`](../requirements/pending-decisions.md) with decisions tracked during Phase 0/1.

---

## 1. Phase 0 Blocking Conflicts — Resolved

| ID | Topic | Resolution | ADR | Status |
|---|---|---|---|---|
| **PD-DEV-001** | **SaaS Multi-Tenancy vs. Single-Campus** | Approved **Separate PostgreSQL schema per tenant school** (`public` control plane + `tenant_<slug>` schema isolation). | ADR-002 | **Approved** |
| **PD-DEV-002** | **Institution Branding / Seed Identity** | Approved **Dynamic per-tenant SaaS branding**, with `Swiss Science School` as flagship default tenant and `Govt. Central Model School, Lahore` as reference tenant. | ADR-006 | **Approved** |
| **PD-DEV-003** | **Flutter State Management (`Provider` vs. `Riverpod`)** | Approved **`flutter_riverpod`** (`^2.6.1`) across the Flutter app, plus **Argon2id** (`ADR-004`) and **Decimal** (`ADR-005`). | ADR-003/004/005 | **Approved** |

---

## 2. Open Technical & Institutional Decisions (Non-Blocking for Phase 1)

| ID | Topic | Options / Notes | Target Phase | Status |
|---|---|---|---|---|
| **PD-DEV-004** | **Batch 55 & Extended Role Expansion** | Map `HR_MANAGER`, `DEPARTMENT_HEAD`, `ACADEMIC_COORDINATOR`, `RECRUITMENT_OFFICER`, `STAFF_DEVELOPMENT_OFFICER`, `AUDITOR`, `SYSTEM_ADMINISTRATOR` (plus `STUDENT`, `PARENT`, `PLATFORM_ADMIN`) via scoped permissions vs. `UserRole` enum expansion. | Phase 3 / Phase 7 | **Pending Review** |
| **PD-DEV-005** | **Batch 55 Institutional Policies (14 Items)** | Org hierarchy, department structure, authorized staff establishment baseline, job grades, teacher FTE hours basis, student-to-teacher ratios, support staffing baselines, enrollment forecasting parameters, approval authorities, planning horizon, succession confidentiality, budget thresholds, and Punjab/Pakistan regulatory rules. | Phase 4 / Phase 7 / Phase 13 | **Requires Institutional Decision** |
