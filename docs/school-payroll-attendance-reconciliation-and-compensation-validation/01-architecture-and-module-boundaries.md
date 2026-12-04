# Architecture and Module Boundaries (REC-ARCH-001)

**File:** `docs/school-payroll-attendance-reconciliation-and-compensation-validation/01-architecture-and-module-boundaries.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** REC-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the Payroll Attendance Reconciliation and Compensation Validation System (`PayrollReconciliationModule`).

---

## 2. Reconciliation Architecture Diagram

```mermaid
flowchart TD
    A[Accountant & Payroll Reconciliation UI] --> B[NestJS Reconciliation REST APIs /api/v1/reconciliation/]
    B --> C[Central Identity & Scoped RBAC Authorization]
    C --> D[Payroll Attendance Reconciliation Services]
    D --> E[Prisma ORM & PostgreSQL Database - Reconciliation Ledger]
    D --> F[Private S3 Storage - Reconciliation Evidence & Dispute Docs]
    D --> G[Variance & Overtime Verification Engine]
    D --> H[Transactional Outbox - Reconciliation Domain Events]
    H --> I[Validated Payroll Input Package -> Payroll Module (Batch 44)]
```

---

## 3. Core Architecture Rules

1. **Reconciliation Handoff Ownership:** Batch 53 validates operational time evidence and produces approved payroll input packages; Payroll (`Batch 44`) owns salary calculations, payslip generation, and final payroll runs.
2. **No Automatic Financial Penalties:** Recorded time variances or missing clock events generate review exceptions; no salary deduction is created without policy validation and human authorization.
3. **No Autonomous AI Adjustments:** AI tools summarize variance themes and highlight missing inputs; AI is strictly prohibited from approving deductions, determining overtime rates, or altering source records.
