# Database Architecture and Schema Package (Batch 6)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Database:** PostgreSQL 16+  
**ORM:** Prisma  
**Architecture:** Modular Monolith  
**Version:** 1.0  

---

## 1. Purpose

This directory defines the database architecture, schema definitions, ERD specifications, data dictionary, indexing strategies, Prisma migration plans, and database security controls for the Govt. Central Model School ERP.

---

## 2. Directory Index

### Core Architecture & Standards
- [DATABASE-ARCHITECTURE.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATABASE-ARCHITECTURE.md) — Architecture principles, layers, and transactional integrity
- [DATABASE-NAMING-STANDARDS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATABASE-NAMING-STANDARDS.md) — Naming conventions, timestamps, status enums, and data types
- [DATABASE-DECISIONS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATABASE-DECISIONS.md) — Key database architecture decisions (ADRs)
- [PRISMA-IMPLEMENTATION.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/PRISMA-IMPLEMENTATION.md) — Prisma ORM schema patterns, seed scripts, and migration workflows
- [DATABASE-INDEXING-STRATEGY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATABASE-INDEXING-STRATEGY.md) — Index optimization, B-Tree & composite index rules
- [DATABASE-SECURITY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATABASE-SECURITY.md) — Encryption, role security, and PII protection
- [DATABASE-MIGRATION-STRATEGY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATABASE-MIGRATION-STRATEGY.md) — Zero-downtime expand-and-contract migration strategy
- [DATABASE-TEST-PLAN.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATABASE-TEST-PLAN.md) — Integration testing and constraint verification plan
- [PENDING-DATABASE-DECISIONS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/PENDING-DATABASE-DECISIONS.md) — Unresolved schema policy register

### Data Dictionary & Inventories
- [DATA-DICTIONARY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/DATA-DICTIONARY.md) — Complete table and field specifications
- [ENTITY-INVENTORY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/ENTITY-INVENTORY.md) — Entity classification across 17 modules
- [RELATIONSHIP-INVENTORY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/RELATIONSHIP-INVENTORY.md) — Foreign key mappings and cardinalities
- [CONSTRAINT-INVENTORY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/database/CONSTRAINT-INVENTORY.md) — Primary, unique, and check constraints

### Entity Relationship Diagrams (`docs/database/erd/`)
- `conceptual-erd.mmd`
- `identity-erd.mmd`
- `student-erd.mmd`
- `staff-attendance-erd.mmd`
- `academic-examination-erd.mmd`
- `finance-payroll-erd.mmd`
- `library-transport-erd.mmd`
- `approval-audit-erd.mmd`
- `cross-module-erd.mmd`
