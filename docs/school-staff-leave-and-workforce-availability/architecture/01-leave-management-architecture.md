# Staff Leave Management Architecture and Module Boundaries (LEV-ARCH-001)

**File:** `docs/school-staff-leave-and-workforce-availability/architecture/01-leave-management-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** LEV-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, data ownership boundaries, and module integrations for the Staff Leave Management and Workforce Availability System (`StaffLeaveModule`).

---

## 2. Leave Architecture Diagram

```mermaid
flowchart TD
    A[Employee Self-Service & HR Leave Workspaces] --> B[NestJS Leave REST APIs /api/v1/leave/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Staff Leave & Workforce Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Leave Ledger]
    D --> F[Private S3 Storage - Restricted Medical Certificates]
    D --> G[Substitute Matching & Timetable Conflict Checker]
    D --> H[Transactional Outbox - Leave Domain Events]
    H --> I[Attendance Reconciliation & Payroll Deduction Services]
```

---

## 3. Core Architecture Rules

1. **Separation of Leave & Attendance:** Approved leave applications create verified leave transactions; Attendance Management handles official daily presence/absence records.
2. **Transaction-Safe Balance Ledger:** Leave entitlements, accruals, and deductions write immutable transaction ledger entries (`LeaveBalanceTransaction`) to prevent double-deduction or balance drift.
3. **Non-Autonomous Substitute Allocation:** The system checks timetable conflicts and workload limits to generate eligible substitute options; human coordinators approve allocations.
