# Discipline and Behaviour Management Architecture (BEH-ARCH-001)

**File:** `docs/school-discipline-and-behaviour-management/architecture/01-discipline-and-behaviour-management-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** BEH-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Establish a centralized, constructive, and auditable Discipline, Student Behaviour, Conduct, and Positive Behaviour Management module for Govt. Central Model School, Lahore.

---

## 2. Behaviour Module Architecture Diagram

```mermaid
flowchart TD
    A[Discipline Coordinator & Teacher Workspaces] --> B[NestJS Behaviour REST APIs /api/v1/behaviour/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Discipline & Behaviour Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Positive Recognition & Support Plan Engine]
    D --> G[Conflict-of-Interest & Impartial Review Tracker]
    D --> H[Transactional Outbox - Behaviour Domain Events]
    H --> I[Central Communication & Safeguarding Referral Services]
```

---

## 3. Core Architecture Rules

1. **Student Dignity & Non-Stigmatization:** Behaviour records focus on positive recognition, constructive support, and restorative resolution. Automated risk scoring and public student ranking are strictly prohibited.
2. **Allegation vs Finding Separation:** Reported incidents represent allegations or observations; formal findings require impartial human review and student response records.
3. **Module Ownership Boundaries:** Conduct cases belong to this module; official academic attendance belongs to Attendance; counseling notes belong to Counselling; child safety belongs to Safeguarding.
