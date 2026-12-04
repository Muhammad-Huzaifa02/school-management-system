# Payroll Architecture and Module Boundaries (PAY-ARCH-001)

**File:** `docs/school-staff-payroll-and-compensation/architecture/01-payroll-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** PAY-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, data ownership boundaries, and module integrations for the School Staff Payroll and Compensation Management System (`PayrollModule`).

---

## 2. Payroll Architecture Diagram

```mermaid
flowchart TD
    A[HR Payroll Officer & Employee Self-Service UI] --> B[NestJS Payroll REST APIs /api/v1/payroll/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Payroll & Compensation Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Payroll Ledger]
    D --> F[Private S3 Storage - Restricted Payslips & Bank Batches]
    D --> G[Deterministic Payroll Calculation Engine]
    D --> H[Transactional Outbox - Payroll Domain Events]
    H --> I[Finance Ledger Posting & Bank Settlement Services]
```

---

## 3. Core Architecture Rules

1. **Finance Ownership of Ledger & Payments:** Payroll calculates gross/net pay and component breakdowns; Finance owns journal postings, bank payment execution, and accounting reconciliation.
2. **Immutable Finalized Runs:** Finalized payroll runs and published payslips are immutable; corrections execute via authorized adjustment or reversal workflows.
3. **No Autonomous AI Financial Execution:** AI tools extract input fields and format summaries; AI is strictly prohibited from approving payroll, releasing payments, or modifying bank details.
