# Library Management System Architecture and Module Boundaries (LIB-ARCH-001)

**File:** `docs/library-management-system/architecture/LIBRARY-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** LIB-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, responsibilities, boundaries, and integration requirements of the school's Library Management System.

---

## 2. Library Architecture Diagram

```mermaid
flowchart TD
    A[Librarian & Self-Service Portals] --> B[NestJS Library Module REST APIs /api/v1/library/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Library Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Barcode & Copy Inventory Engine]
    D --> G[Circulation & Reservation Engine]
    D --> H[Transactional Outbox - Library Domain Events]
    H --> I[Finance & Communication Integration Services]
```

---

## 3. Core Architecture Rules

1. **Title vs Physical Copy Separation:** Bibliographic titles (`LibraryCatalogueRecord`) remain separate from physical book copy inventory (`LibraryCopy`).
2. **Accession & Barcode Integrity:** Every physical copy receives a permanent accession number and unique barcode identifier.
3. **Finance Module Synchronization:** Library records fine charges, but payments and receipts are strictly owned by the Finance module.
