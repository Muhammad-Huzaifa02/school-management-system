# School Cafeteria and Food Services Management Package (Batch 30)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & food services governance baseline  

---

## 1. Purpose

This directory defines the complete school cafeteria and food services management system: service locations, menu planning, food item catalogue, allergen & nutrition transparency, food suppliers, procurement handoffs, food receiving inspection, batch/expiry tracking, meal subscriptions, pre-ordering, serving distribution, hygiene checklists, food safety incident recalls, food waste management, and Finance/Inventory module integrations for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [cafeteria-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/architecture/cafeteria-architecture.md) — Cafeteria Management Architecture & Boundaries (CAF-ARCH-001)
2. [cafeteria-governance-and-rbac.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/governance/cafeteria-governance-and-rbac.md) — Governance, Roles & Segregation of Duties (CAF-GOV-002)
3. [cafeteria-locations-and-schedules.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/cafeteria-configuration/cafeteria-locations-and-schedules.md) — Cafeteria Setup, Locations & Serving Schedules (CAF-CFG-003)
4. [food-item-catalogue.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/food-catalogue/food-item-catalogue.md) — Food Item Catalogue & Classification (CAF-CAT-004)
5. [menu-planning-and-approval.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/menu-management/menu-planning-and-approval.md) — Menu Planning, Meal Scheduling & Approval Lifecycle (CAF-MENU-005)
6. [nutrition-information-transparency.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/nutrition-and-allergens/nutrition-information-transparency.md) — Nutrition Information Transparency (CAF-NUTR-006)
7. [allergen-and-dietary-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/nutrition-and-allergens/allergen-and-dietary-governance.md) — Allergen Information & Dietary Accommodations (CAF-ALG-007)
8. [food-supplier-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/suppliers/food-supplier-management.md) — Food Supplier Management & Verification (CAF-SUPP-008)
9. [procurement-requisitions-and-orders.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/procurement/procurement-requisitions-and-orders.md) — Procurement Requisitions & PO Handoffs (CAF-PROC-009)
10. [food-receiving-and-inspection.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/receiving-and-deliveries/food-receiving-and-inspection.md) — Food Delivery Receiving & Quality Checks (CAF-RECV-010)
11. [food-inventory-and-storage.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/inventory-and-batches/food-inventory-and-storage.md) — Food Inventory & Central Stock Contract (CAF-INV-011)
12. [batch-tracking-and-expiry.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/inventory-and-batches/batch-tracking-and-expiry.md) — Batch Tracking, Expiry Monitoring & Quarantine (CAF-BATCH-012)
13. [recipe-management-and-preparation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/food-preparation/recipe-management-and-preparation.md) — Recipe Management & Ingredient Allocations (CAF-REC-013)
14. [meal-plans-and-subscriptions.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/meal-subscriptions/meal-plans-and-subscriptions.md) — Meal Subscriptions & Student Enrollment (CAF-SUB-014)
15. [pre-ordering-and-availability.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/meal-orders/pre-ordering-and-availability.md) — Meal Selection & Pre-Ordering (CAF-ORD-015)
16. [meal-distribution-and-serving.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/meal-distribution/meal-distribution-and-serving.md) — Meal Distribution, Serving & Collection (CAF-DIST-016)
17. [cafeteria-sales-and-finance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/finance-integration/cafeteria-sales-and-finance.md) — Sales, Receipts & Finance Module Integration (CAF-FIN-017)
18. [cafeteria-equipment-and-supplies.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/equipment-and-supplies/cafeteria-equipment-and-supplies.md) — Utensils, Equipment & Non-Food Supplies (CAF-EQP-018)
19. [food-safety-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/food-safety/food-safety-governance.md) — Food Safety Governance & Operational Controls (CAF-SAFE-019)
20. [hygiene-inspections-and-cleaning.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/hygiene-and-inspections/hygiene-inspections-and-cleaning.md) — Hygiene Inspections & Housekeeping Checklists (CAF-HYG-020)
21. [food-complaints-and-recalls.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/complaints-and-recalls/food-complaints-and-recalls.md) — Food Complaints, Incidents & Batch Recalls (CAF-RECALL-021)
22. [food-waste-and-disposal.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/waste-management/food-waste-and-disposal.md) — Food Waste Tracking & Leftover Disposal (CAF-WASTE-022)
23. [food-service-analytics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/analytics/food-service-analytics.md) — Food Service Dashboards, Reports & Analytics (CAF-ANL-023)
24. [supplier-deliveries-and-logistics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/integrations/supplier-deliveries-and-logistics.md) — Supplier Deliveries & Logistics Coordination (CAF-LOG-024)
25. [cafeteria-security-and-safeguarding.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/security-and-privacy/cafeteria-security-and-safeguarding.md) — Student Privacy & Safeguarding Controls (CAF-SEC-025)
26. [cafeteria-apis-events-and-database.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/api/cafeteria-apis-events-and-database.md) — REST APIs (`/api/v1/cafeteria/`) & Domain Events (CAF-INT-026)
27. [cafeteria-qa-and-registers.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/testing/cafeteria-qa-and-registers.md) — Master Registers, QA Scenarios & UAT (CAF-QA-027)
28. [antigravity-cafeteria-implementation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-cafeteria-and-food-services/prompts/antigravity-cafeteria-implementation.md) — Antigravity Master Execution Prompt
