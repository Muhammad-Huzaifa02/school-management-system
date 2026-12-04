# Module Dependency Map (Phase 0)

**Date:** 2026-12-04  
**Architecture:** Modular Monolith (NestJS Backend + Flutter Client)

---

## 1. Dependency Tier Hierarchy

```mermaid
flowchart TD
    T0["Tier 0: Core Foundation (Tenant/Campus, Config, Prisma, Redis/BullMQ, Outbox, Logging, Health)"]
    T1["Tier 1: Identity, Auth, RBAC, Audit, Approvals, Documents, Notifications"]
    T2["Tier 2: School Administration (Academic Years, Terms, Classes, Sections, Subjects, Org Units/Departments)"]
    T3["Tier 3: Core Master Domains (Students & Admissions, Staff & HR, Position Establishment)"]
    T4["Tier 4: Core Operations (Attendance, Time Tracking, Scheduling/Timetable, Academics/LMS, Leave)"]
    T5["Tier 5: Assessment & Financial Engines (Examinations, Fees/Finance, Payroll, Workforce Cost)"]
    T6["Tier 6: Campus Operations (Library, Transport, Inventory, Facilities, Health, Cafeteria, Events, Security/Visitors, Website)"]
    T7["Tier 7: Institutional Support & Strategy (Counselling, Discipline, Grievances, Anti-Bullying, Inclusive Ed, Clubs, Alumni, Recruitment, Performance, Training, Benefits, Rewards, Offboarding, Workforce Planning)"]
    T8["Tier 8: Cross-Cutting Intelligence & Analytics (Reports/BI, AI Assistant Orchestrator)"]

    T0 --> T1
    T1 --> T2
    T2 --> T3
    T3 --> T4
    T4 --> T5
    T3 --> T6
    T5 --> T6
    T3 --> T7
    T5 --> T7
    T5 --> T8
    T6 --> T8
    T7 --> T8
```

---

## 2. Critical Cross-Module Contracts & Ownership Boundaries

| Module | Authoritative Owner Of | Consumes (Read / Event / Interface) | Never Directly Mutates |
|---|---|---|---|
| **Tenant / Platform (SaaS)** | `Tenant`, `Campus`, `SubscriptionPlan`, tenant isolation context | — | School operational records |
| **Auth & RBAC** | `User`, `Session`, `RefreshToken`, `RolePermission`, `Delegation` | Tenant status | Student/Staff master profiles |
| **Approvals & Workflow** | `ApprovalPolicy`, `ApprovalRequest`, `ApprovalDecision` | Auth/RBAC, SchoolConfig thresholds | Target module business state directly (emits events/callbacks) |
| **Audit** | Immutable `AuditLog` | All modules (append-only service + outbox) | Any operational record |
| **Students & Admissions** | `Student`, `Guardian`, `AdmissionApplication`, `EnrollmentHistory` | SchoolConfig, Classes/Sections, Documents, Approvals | Fee ledgers, exam marks |
| **Staff & HR** | `StaffProfile`, `EmploymentRecord`, `Transfer`, `Separation` | OrgUnits, Documents, Approvals | Payroll ledgers, timetables |
| **Academics & Timetable** | `AcademicYear`, `AcademicClass`, `ClassSection`, `Subject`, `TimetableSlot` | Students, Staff (teacher eligibility) | HR employment status |
| **Examinations** | `ExamSchedule`, `ExamPaper`, `ExamResult`, `GradingPolicy` | Academics, Students, Approvals | Attendance records, fees |
| **Finance & Fees** | `FeeStructure`, `FeeChallan`, `FeePayment`, `Expense`, `LedgerEntry` | Students, Approvals, SchoolConfig | Exam results, HR profiles |
| **Payroll & Workforce Cost** | `SalaryStructure`, `PayrollRun`, `PayrollRecord`, `WorkforceBudget` | Staff, Attendance, Leave, TimeTracking, Approvals | Student fees, HR profiles |
| **Workforce Planning (Batch 55)** | `OrganizationalUnit`, `StaffPosition`, `StaffEstablishment`, `WorkforceVacancy`, `WorkforceForecast` | Staff (read), Academics (read), Students (read), Workforce Cost (read), Approvals | `StaffProfile`, `PayrollRecord`, `TimetableSlot`, Recruitment hires |
| **AI Assistant** | `AiConversation`, `AiToolExecutionLog` | Permission-filtered read tools + confirmed action tokens across modules | Direct DB tables, unconfirmed mutations, approvals |
