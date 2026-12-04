# Facility Management Architecture and Module Boundaries (FAC-ARCH-001)

**File:** `docs/school-facility-management/architecture/01-facility-management-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** FAC-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, responsibilities, integrations, and boundaries for managing the school's physical campus and facilities.

---

## 2. Facility Architecture Diagram

```mermaid
flowchart TD
    A[Facility Manager & Technicians Interfaces] --> B[NestJS Facility REST APIs /api/v1/facilities/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Facility Management Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Space Reservation & Conflict Engine]
    D --> G[Work Order & Maintenance Tracker]
    D --> H[Transactional Outbox - Facility Domain Events]
    H --> I[Academic Timetable & Finance Integration Services]
```

---

## 3. Core Architecture Rules

1. **Physical Facility Ownership:** Facility Management owns buildings, rooms, room capacity, space reservations, safety inspections, cleaning tasks, and maintenance work orders.
2. **Academic & Inventory Boundaries:** Official timetables remain owned by Academic Management; tracked equipment and stock balances remain owned by Inventory.
3. **Transaction Safety:** Space reservations and room restrictions execute within database transactions to prevent double-booking.
