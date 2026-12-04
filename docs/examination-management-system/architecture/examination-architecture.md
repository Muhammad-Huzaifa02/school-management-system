# Examination Management System Architecture (EMS-ARCH-001)

**File:** `docs/examination-management-system/architecture/examination-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** EMS-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, responsibilities, and boundaries of the Examination Management System (EMS).

---

## 2. EMS Architecture Diagram

```mermaid
flowchart TD
    A[Examination Controller & Teacher Portals] --> B[NestJS EMS REST APIs /api/v1/examinations/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[EMS Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Private S3 Storage - Papers & Report Cards]
    D --> G[Deterministic Result Processing Engine]
    D --> H[Transactional Outbox - Examination Events]
    H --> I[Communication & Portal Integration Services]
```

---

## 3. Core Architectural Rules

1. **Examination Controller Authority:** Official examinations, grading scales, result finalization, and result publication are owned exclusively by the Examination Controller.
2. **Immutability of Finalized Results:** Finalized results and report cards cannot be edited in place. Corrections create a new version (`ResultVersion`) requiring documented reasons and approval.
3. **LMS Separation:** LMS formative quizzes remain separate from official BISE examination records.
