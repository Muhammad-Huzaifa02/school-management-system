# Inventory and Asset Management Architecture (INV-ARCH-001)

**File:** `docs/inventory-and-asset-management/architecture/01-inventory-asset-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** INV-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, boundaries, and integration contracts for the centralized Inventory, Procurement, and Fixed Asset Management module.

---

## 2. Inventory Architecture Diagram

```mermaid
flowchart TD
    A[Inventory Manager & Storekeeper Interfaces] --> B[NestJS Inventory REST APIs /api/v1/inventory/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Inventory Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Barcode & QR Asset Tagging Engine]
    D --> G[Stock Control & Custody Tracker]
    D --> H[Transactional Outbox - Inventory Events]
    H --> I[Finance 3-Way Matching & Budget Integration]
```

---

## 3. Core Architecture Rules

1. **Inventory vs Finance Boundary:** Inventory owns stock quantities, locations, item catalogues, and asset custody. Finance owns accounting ledgers, payments, and capitalization rules.
2. **Transactional Movement Safety:** All stock movements (receipt, issue, transfer, adjustment) execute within database transactions and write immutable audit logs.
3. **No Negative Stock:** Quantities cannot drop below zero unless an explicit, authorized exception policy is configured.
