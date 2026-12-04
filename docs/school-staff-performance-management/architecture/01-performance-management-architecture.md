# Staff Performance Management Architecture and Module Boundaries (PRF-ARCH-001)

**File:** `docs/school-staff-performance-management/architecture/01-performance-management-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** PRF-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Establish the architecture, privacy boundaries, and integration contracts for the Staff Performance Management System (`StaffPerformanceModule`).

---

## 2. Performance Module Architecture Diagram

```mermaid
flowchart TD
    A[Employee Self-Service & Supervisor Workspaces] --> B[NestJS Performance REST APIs /api/v1/performance/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Staff Performance Management Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Appraisal Schema]
    D --> F[Private S3 Storage - Appraisal Evidence Attachments]
    D --> G[Review Cycle & KPI Calibration Engine]
    D --> H[Transactional Outbox - Performance Domain Events]
    H --> I[HR Management & Finance Payroll Handoff Services]
```

---

## 3. Core Architecture Boundaries

1. **Pre-Finalization vs HR/Payroll Isolation:** Performance Management owns appraisal cycles, objectives, self-assessments, scorecards, and ratings. Salary adjustments or promotion decisions execute in HR/Payroll only after explicit approval sign-off.
2. **Confidential Record Access:** Individual performance ratings and evaluation notes are restricted to the employee, direct supervisor, HR Manager, and Principal.
3. **No AI Decision Making:** AI tools assist with drafting objectives and formatting summaries; AI is strictly prohibited from finalizing employee ratings, recommending promotions, or authorizing terminations.
