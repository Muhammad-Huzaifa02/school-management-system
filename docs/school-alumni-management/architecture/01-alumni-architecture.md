# Alumni Management Architecture and Module Boundaries (ALM-ARCH-001)

**File:** `docs/school-alumni-management/architecture/01-alumni-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** ALM-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, privacy boundaries, and integration contracts for the School Alumni Management System (`school-alumni`).

---

## 2. Alumni Architecture Diagram

```mermaid
flowchart TD
    A[Alumni Member Portal & Alumni Coordinator UI] --> B[NestJS Alumni REST APIs /api/v1/alumni/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Alumni Management Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Alumni Schema]
    D --> F[Private S3 Storage - Certificates & Evidence]
    D --> G[Mentorship & Association Chapter Engine]
    D --> H[Transactional Outbox - Alumni Domain Events]
    H --> I[Finance Ledger & Central Communication Integration Services]
```

---

## 3. Core Architecture Rules

1. **Finance Ownership of Financial Records:** Alumni Management handles campaign proposals and pledges; all actual donation processing, official receipt issuance, and financial ledgers belong exclusively to Finance.
2. **Historical Student Ledger Protection:** Alumni profiles reference historical student records (`StudentInformation`); alumni profile edits never overwrite historical student enrolment files.
3. **Opt-In Privacy Default:** Alumni profiles and contact information remain private by default unless explicitly marked public by the verified alumnus.
