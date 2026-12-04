# Staff Benefits Architecture and Module Boundaries (BEN-ARCH-001)

**File:** `docs/school-staff-benefits-and-retirement/architecture/01-staff-benefits-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** BEN-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, data ownership boundaries, and integration contracts for the Staff Benefits, Insurance, Provident Fund, Pension, Gratuity, and Retirement Management System (`StaffBenefitsModule`).

---

## 2. Benefits Architecture Diagram

```mermaid
flowchart TD
    A[Employee Self-Service & Benefits Admin UI] --> B[NestJS Benefits REST APIs /api/v1/benefits/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Staff Benefits & Retirement Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Benefits Ledger]
    D --> F[Private S3 Storage - Restricted Claim Evidence & Beneficiary Docs]
    D --> G[Provident Fund & Gratuity Calculation Engine]
    D --> H[Transactional Outbox - Benefits Domain Events]
    H --> I[Payroll Deductions & Finance Disbursement Integration Services]
```

---

## 3. Core Architecture Rules

1. **Finance Ownership of Cash & Accounting:** Benefits manages scheme enrollment, entitlement assessment, and claims; Finance owns accounting ledger entries, disbursement execution, and bank reconciliation.
2. **HR Ownership of Service History:** HR remains authoritative for employee service history and employment status; Benefits references HR records for eligibility without altering HR files.
3. **No Autonomous Financial Release:** AI tools extract document data and format summaries; AI is strictly prohibited from approving claims, releasing funds, or deciding legal entitlements.
