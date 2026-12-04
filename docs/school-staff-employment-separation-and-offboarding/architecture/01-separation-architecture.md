# Employment Separation Architecture and Module Boundaries (SEP-ARCH-001)

**File:** `docs/school-staff-employment-separation-and-offboarding/architecture/01-separation-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** SEP-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the School Staff Employment Separation and Offboarding Management System (`EmploymentSeparationModule`).

---

## 2. Separation Architecture Diagram

```mermaid
flowchart TD
    A[Employee Portal & HR Offboarding Workspace] --> B[NestJS Separation REST APIs /api/v1/employment-separation/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Employment Separation & Offboarding Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Separation Cases]
    D --> F[Private S3 Storage - Clearance Evidence & Exit Interviews]
    D --> G[Departmental Clearance & Asset Return Tracker]
    D --> H[Transactional Outbox - Separation Domain Events]
    H --> I[HR Employee Status, Payroll Settlement & IT Access Revocation Services]
```

---

## 3. Core Architecture Rules

1. **HR Ownership of Employment Status:** HR owns official employee identity and employment status changes; Employment Separation coordinates offboarding cases and hands off verified departure status to HR.
2. **No Automated Termination Decisions:** AI tools format checklists and summarize tasks; AI is strictly prohibited from making termination decisions, approving resignations, or calculating final legal entitlements autonomously.
3. **No Unlawful Financial Withholding:** Clearance task tracking provides administrative verification; it cannot be used to unlawfully withhold earned wages or statutory entitlements.
