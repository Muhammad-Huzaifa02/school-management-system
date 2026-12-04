# Architecture and Module Boundaries (WFC-ARCH-001)

**File:** `docs/school-workforce-cost-management-and-financial-analytics/01-architecture-and-module-boundaries.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** WFC-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the Workforce Cost Management and Financial Analytics System (`WorkforceCostModule`).

---

## 2. Workforce Cost Architecture Diagram

```mermaid
flowchart TD
    A[Accountant & Budget Officer UI] --> B[NestJS Workforce Cost REST APIs /api/v1/workforce-cost/]
    B --> C[Central Identity & Scoped RBAC Authorization]
    C --> D[Workforce Cost & Analytics Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Budget & Forecast Schema]
    D --> F[Private S3 Storage - Financial Reports & Budget Evidence]
    D --> G[Forecasting & Variance Engine]
    D --> H[Transactional Outbox - Workforce Cost Domain Events]
    H --> I[Finance Ledger & Payroll Summary Read-Only Integrations]
```

---

## 3. Core Architecture Rules

1. **Analytical & Planning Ownership:** Batch 54 owns budget records, cost allocation rules, forecasts, scenarios, and variance analytics; it does NOT calculate net salaries, execute payments, or modify general ledger entries.
2. **Read-Only Source Integrations:** Consumes summaries from Payroll (`Batch 44`), Finance (`Batch 20`), Benefits (`Batch 45`), Time Tracking (`Batch 52`), and Recruitment (`Batch 41`) without modifying source records.
3. **No Autonomous AI Financial Approvals:** AI tools summarize cost variance trends and draft budget narratives; AI is strictly prohibited from approving budgets, changing salary structures, or executing payments.
