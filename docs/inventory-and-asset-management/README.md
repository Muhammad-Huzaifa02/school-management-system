# Inventory and Asset Management Package (Batch 27)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & inventory governance baseline  

---

## 1. Purpose

This directory defines the centralized Inventory, Stock Control, Procurement, Supplier Management, Fixed Asset Tracking, Barcode/QR Tagging, Equipment Maintenance, Stocktaking Reconciliation, and Finance Integration for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [01-inventory-asset-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/architecture/01-inventory-asset-architecture.md) — Inventory & Asset Architecture (INV-ARCH-001)
2. [02-inventory-governance-and-rbac.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/governance/02-inventory-governance-and-rbac.md) — Governance, Roles, Responsibilities & Permissions (INV-GOV-002)
3. [03-item-catalogue-and-classification.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/catalogue/03-item-catalogue-and-classification.md) — Item Catalogue, Categories & Units of Measure (INV-CAT-003)
4. [04-stores-and-stock-locations.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/catalogue/04-stores-and-stock-locations.md) — Stores, Storage Locations & Department Hierarchy (INV-STORE-004)
5. [05-vendor-supplier-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/suppliers/05-vendor-supplier-management.md) — Vendor & Supplier Management (INV-SUPP-005)
6. [06-procurement-requisitions-and-approvals.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/procurement/06-procurement-requisitions-and-approvals.md) — Requisitions & Approval Routing (INV-REQ-006)
7. [07-quotations-and-vendor-comparison.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/procurement/07-quotations-and-vendor-comparison.md) — Bids, Quotations & Vendor Comparison (INV-QUOTE-007)
8. [08-purchase-orders.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/procurement/08-purchase-orders.md) — Purchase Orders & Order Management (INV-PO-008)
9. [09-goods-receiving-and-inspection.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/stock-management/09-goods-receiving-and-inspection.md) — Goods Receiving & Quality Inspection (INV-RECV-009)
10. [10-stock-receiving-and-putaway.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/stock-management/10-stock-receiving-and-putaway.md) — Stock Put-Away & Opening Balances (INV-PUT-010)
11. [11-stock-issue-and-allocation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/stock-management/11-stock-issue-and-allocation.md) — Stock Issue & Departmental Allocations (INV-ISSUE-011)
12. [12-stock-transfers-and-returns.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/stock-management/12-stock-transfers-and-returns.md) — Stock Transfers, Returns & Adjustments (INV-XFER-012)
13. [13-consumables-and-reorder-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/stock-management/13-consumables-and-reorder-management.md) — Consumable Reorder Points & Stock Planning (INV-REORD-013)
14. [14-fixed-assets-and-asset-register.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/asset-management/14-fixed-assets-and-asset-register.md) — Fixed Asset Register & Asset Metadata (INV-AST-014)
15. [15-asset-tagging-and-identification.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/asset-management/15-asset-tagging-and-identification.md) — Asset Barcode/QR Tagging & Identification (INV-TAG-015)
16. [16-asset-assignment-and-custody.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/asset-management/16-asset-assignment-and-custody.md) — Asset Custody, Assignments & Movement (INV-CUST-016)
17. [17-equipment-maintenance-and-repairs.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/asset-management/17-equipment-maintenance-and-repairs.md) — Equipment Maintenance, Work Orders & Servicing (INV-MAINT-017)
18. [18-asset-valuation-and-accounting.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/asset-management/18-asset-valuation-and-accounting.md) — Asset Valuation, Depreciation & Finance Boundary (INV-VAL-018)
19. [19-stocktaking-and-reconciliation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/stocktaking/19-stocktaking-and-reconciliation.md) — Physical Stocktaking Audits & Variance Reconciliation (INV-AUDIT-019)
20. [20-damaged-lost-and-disposal.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/asset-management/20-damaged-lost-and-disposal.md) — Damaged, Missing, Obsolete Items & Disposal (INV-DISP-020)
21. [21-inventory-budgeting-and-planning.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/finance/21-inventory-budgeting-and-planning.md) — Inventory Budgeting & Demand Forecasting (INV-BUD-021)
22. [22-inventory-finance-integration.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/finance/22-inventory-finance-integration.md) — Finance Integration, 3-Way Matching & Ledgers (INV-FIN-022)
23. [23-inventory-reports-and-analytics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/analytics/23-inventory-reports-and-analytics.md) — Inventory Reports, Stock Analytics & Dashboards (INV-ANL-023)
24. [24-ai-inventory-assistance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/ai/24-ai-inventory-assistance.md) — AI-Assisted Inventory Planning & Reorder Recommendations (INV-AI-024)
25. [25-inventory-security-and-audit.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/security/25-inventory-security-and-audit.md) — Inventory Security, RBAC & Immutable Audit Logs (INV-SEC-025)
26. [26-inventory-apis-events-and-data.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/integration/26-inventory-apis-events-and-data.md) — REST APIs (`/api/v1/inventory/`), Events & Data Contracts (INV-INT-026)
27. [27-inventory-registers-and-acceptance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/registers/27-inventory-registers-and-acceptance.md) — Master Registers, Templates & Acceptance Tests (INV-QA-027)
28. [28-antigravity-inventory-implementation-prompt.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/inventory-and-asset-management/prompts/28-antigravity-inventory-implementation-prompt.md) — Antigravity Master Execution Prompt
