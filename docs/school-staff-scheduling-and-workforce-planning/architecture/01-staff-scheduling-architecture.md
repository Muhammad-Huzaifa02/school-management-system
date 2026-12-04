# Staff Scheduling and Workforce Planning Architecture (SCHED-ARCH-001)

**File:** `docs/school-staff-scheduling-and-workforce-planning/architecture/01-staff-scheduling-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** SCHED-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the Staff Scheduling, Duty Roster, Shift Management, and Workforce Planning System (`StaffSchedulingModule`).

---

## 2. Staff Scheduling Architecture Diagram

```mermaid
flowchart TD
    A[Employee Self-Service & Department Scheduler UI] --> B[NestJS Scheduling REST APIs /api/v1/staff-scheduling/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Staff Scheduling & Roster Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Schedule Schema]
    D --> F[Conflict Check & Workload Limit Engine]
    D --> G[Timetable & Leave Availability Synchronizer]
    D --> H[Transactional Outbox - Scheduling Domain Events]
    H --> I[Attendance Verification & Payroll Overtime Handoff Services]
```

---

## 3. Core Architecture Rules

1. **Workforce Allocation Ownership:** Staff Scheduling owns published schedule plans, departmental rosters, duty assignments, and shift patterns.
2. **Authoritative Module Dependencies:** HR owns employee identity; Staff Leave owns approved leave; Academic Management owns official timetables; Attendance owns actual attendance records; Payroll owns overtime compensation.
3. **No Autonomous Overtime or Schedule Authorization:** AI tools assist with draft roster proposals and conflict summaries; AI is strictly prohibited from approving overtime, releasing schedules, or overriding workload constraints.
