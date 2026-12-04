# Student Clubs and Extracurricular Management Architecture (CLUB-ARCH-001)

**File:** `docs/student-clubs-and-extracurricular-activities/architecture/01-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** CLUB-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, boundaries, and integration contracts for the Student Clubs, Societies, and Extracurricular Activities Management module (`student-clubs`).

---

## 2. Clubs & Extracurricular Architecture Diagram

```mermaid
flowchart TD
    A[Student Portal & Club Advisor Workspaces] --> B[NestJS Clubs REST APIs /api/v1/clubs/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Student Clubs & Extracurricular Services]
    D --> E[Prisma ORM & PostgreSQL Database - Club Ledger]
    D --> F[Private S3 Storage - Certificates & Proposals]
    D --> G[Membership & Committee Election Engine]
    D --> H[Transactional Outbox - Extracurricular Domain Events]
    H --> I[Facility, Transport & Finance Integration Services]
```

---

## 3. Core Architecture Rules

1. **Non-Academic Participation Ledger:** Club memberships, leadership positions, and activity participation are stored separately from academic grades and official examination transcripts.
2. **Staff Oversight Boundary:** Student committee leaders support activity execution but cannot approve budgets, grant official permissions, or access private student records.
3. **Cross-Module Handoffs:** Room reservations pass to Facility Management; trip buses pass to Transport; fee collections pass to Finance.
