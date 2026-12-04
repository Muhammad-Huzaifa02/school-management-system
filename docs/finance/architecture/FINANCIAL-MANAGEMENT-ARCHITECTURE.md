# Financial Management Architecture and Governance (FIN-ARCH-001)

**File:** `docs/finance/architecture/FINANCIAL-MANAGEMENT-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** FIN-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, data ownership, responsibilities, and operating principles for the school's financial management system.

---

## 2. Financial Architecture Diagram

```mermaid
flowchart TD
    A[School Business Events / Commands] --> B[NestJS Finance Module Services]
    B --> C[Prisma Database Transactions - PostgreSQL]
    B --> D[General Ledger Double-Entry Engine]
    D --> E[Sub-Ledgers: Fees, Payroll, Expenses, Assets]
    B --> F[Central Approval Engine - Dual Control Thresholds]
    B --> G[Transactional Outbox - Financial Domain Events]
    G --> H[Payment Gateway / Bank Integration Adapters]
```

---

## 3. Core Architectural Rules

1. **Finance Data Ownership:** Finance owns student fee obligations, challans, collections, general ledger entries, payroll calculations, and vendor payments. Other modules emit events or invoke finance services via contracts.
2. **Double-Entry General Ledger:** Posted transactions satisfy `SUM(Debits) = SUM(Credits)`. Sub-ledgers reconcile to general ledger control accounts.
3. **Immutability:** Posted financial records cannot be directly deleted or overwritten. Corrections execute via audited reversals or adjustment journals.
4. **Monetary Safety:** All monetary calculations use decimal-safe types (never floating-point arithmetic).
