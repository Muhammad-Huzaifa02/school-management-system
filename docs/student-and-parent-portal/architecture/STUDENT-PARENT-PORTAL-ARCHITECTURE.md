# Student and Parent Portal Architecture (SPP-ARCH-001)

**File:** `docs/student-and-parent-portal/architecture/STUDENT-PARENT-PORTAL-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** SPP-ARCH-001  
**Version:** 1.0  
**Status:** Proposed Technical Specification  

---

## 1. Purpose

Define the architecture of the external-facing Student Portal and Parent/Guardian Portal across Flutter Web, Android, iOS, and Windows desktop.

---

## 2. Portal Architecture Diagram

```mermaid
flowchart TD
    A[Flutter App - Student & Parent Portals] --> B[NestJS REST API Gateway /api/v1/portal/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Guardian Relationship Validation Service]
    D --> E[Authoritative Core Modules]
    E --> F1[Student Information & Academic Modules]
    E --> F2[Attendance & Examination Modules]
    E --> F3[Finance & Fee Collection Modules]
    E --> F4[Communication & Document Storage]
```

---

## 3. Core Architectural Rules

1. **Shared Services, Separated Authorization:** Student and Parent portals share Flutter UI widgets and NestJS APIs, but their permission scopes remain strictly separate.
2. **Backend Relationship Validation:** On every request for a student record, the backend verifies that the requesting `userId` has an active, verified guardian relationship with that `studentId`.
3. **No Unrestricted Access:** Portal users cannot access internal administrative dashboards or unverified records.
