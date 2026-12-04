# Reporting and Analytics Architecture

**File:** `docs/reporting-and-analytics/REPORTING-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification  

---

## 1. Purpose

Establish one centralized reporting and analytics architecture that provides accurate, permission-controlled information across all school modules.

---

## 2. High-Level Reporting Flow

```mermaid
flowchart TD
    A[Flutter Portals & Widgets] --> B[NestJS API Gateway]
    B --> C[Authentication & RBAC Engine]
    C --> D[Reporting & Analytics Module]
    D --> E[KPI Registry & Report Definitions]
    E --> F[Server-Side Query & Scope Validation]
    F --> G[Prisma ORM / PostgreSQL Aggregations]
    D --> H[Export Engine - PDF / Excel / CSV]
    H --> I[Private S3 Expiring Download Links]
```

---

## 3. Core Architectural Rules

1. **Backend Authorization:** Every report query and export request enforces RBAC permissions and resource scope server-side.
2. **Deterministic Calculations:** KPI formulas are centrally defined in NestJS reporting services, not hardcoded in Flutter screens.
3. **Async Processing for Large Data:** Heavy exports run asynchronously via BullMQ queues and notify users upon completion.
