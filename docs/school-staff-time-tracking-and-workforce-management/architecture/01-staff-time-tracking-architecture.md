# Staff Time Tracking and Workforce Management Architecture (TIME-ARCH-001)

**File:** `docs/school-staff-time-tracking-and-workforce-management/architecture/01-staff-time-tracking-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** TIME-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the Staff Time Tracking, Clock-In/Clock-Out, and Device Attendance System (`StaffTimeTrackingModule`).

---

## 2. Time Tracking Architecture Diagram

```mermaid
flowchart TD
    A[Attendance Devices / Mobile Clock / Portal UI] --> B[Device Integration Adapter & REST APIs /api/v1/staff-time-tracking/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Staff Time Tracking & Event Processing Services]
    D --> E[Prisma ORM & PostgreSQL Database - Append-Only Event Ledger]
    D --> F[Private S3 Storage - Attachment Evidence for Corrections]
    D --> G[Working Hours Calculation & Schedule Reconciliation Engine]
    D --> H[Transactional Outbox - Attendance Domain Events]
    H --> I[Attendance Reconciliation & Payroll Overtime Handoff Services]
```

---

## 3. Core Architecture Rules

1. **Actual Working Time Ownership:** Staff Time Tracking owns actual clock events, duration calculations, timesheets, and attendance corrections. Staff Scheduling (`Batch 51`) owns planned schedules; Payroll (`Batch 44`) owns payable overtime calculations.
2. **Device-Side Biometric Privacy:** Biometric attendance requires explicit institutional sign-off; device-side matching and signed event tokens are preferred over central raw template storage.
3. **No Autonomous Overtime or Exception Authorization:** AI tools assist with exception summaries and duplicate alerts; AI is strictly prohibited from approving overtime, authorizing corrections, or making disciplinary findings.
