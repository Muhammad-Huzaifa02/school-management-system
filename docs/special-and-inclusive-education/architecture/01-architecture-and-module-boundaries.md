# Special and Inclusive Education Architecture and Module Boundaries (INC-ARCH-001)

**File:** `docs/special-and-inclusive-education/architecture/01-architecture-and-module-boundaries.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** INC-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, privacy boundaries, and integration contracts for the Special and Inclusive Education Management System (`special-and-inclusive-education`).

---

## 2. Inclusive Education Architecture Diagram

```mermaid
flowchart TD
    A[Inclusive Education Coordinator & Staff UI] --> B[NestJS Inclusive Ed REST APIs /api/v1/inclusive-education/]
    B --> C[Central Identity & Record-Level RBAC]
    C --> D[Inclusive Education Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - IEP Ledger]
    D --> F[Private S3 Storage - Restricted Supporting Evidence]
    D --> G[Accommodation & Progress Tracker]
    D --> H[Transactional Outbox - Inclusive Ed Domain Events]
    H --> I[Examination & Academic Integration Services]
```

---

## 3. Core Architecture Rules

1. **Non-Diagnostic Educational Scope:** The module tracks learning barriers, reasonable accommodations, and educational goals. It strictly prohibits automated disability diagnosis or mental health scoring.
2. **Examination Accommodation Boundary:** Inclusive Education formulates assessment accommodation recommendations; Examination Management retains sole decision authority for formal board/school exam adjustments.
3. **Record-Level Privacy:** IEP goals and accommodation notes enforce strict student-level access scoping.
