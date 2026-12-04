# Transport Management System Architecture and Module Boundaries (TRN-ARCH-001)

**File:** `docs/transport-management-system/architecture/TRANSPORT-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** TRN-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, scope, responsibilities, and integration boundaries of the school's Transport Management System (TMS).

---

## 2. TMS Architecture Diagram

```mermaid
flowchart TD
    A[Transport Manager & Driver/Parent Mobile Interfaces] --> B[NestJS Transport Module REST APIs /api/v1/transport/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Transport Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Provider-Neutral GPS / Telematics Adapter]
    D --> G[Vehicle Capacity & Route Engine]
    D --> H[Transactional Outbox - Transport Events]
    H --> I[Finance & Communication Integration Services]
```

---

## 3. Core Architectural Rules

1. **Modular Monolith Integration:** Reuses authoritative `StudentInformation` and `StaffManagement` entities without duplicating student/driver identities.
2. **Attendance Separation:** Trip-specific boarding/drop-off attendance remains in Transport; official school attendance is owned by Attendance Management.
3. **Optional GPS & Location Privacy:** GPS live tracking is an optional provider-neutral adapter layer with strict child safeguarding access filters.
