# Database Architecture and Design Principles

**File:** `docs/database/DATABASE-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the database architecture and design principles for the Autonomous AI-Powered School Management System.

---

## 2. Database Architecture

Use PostgreSQL 16+ as the central relational database.

The application follows a modular monolith architecture. Each business module owns its data and business rules while sharing common infrastructure.

### Logical Domain Modules
1. Identity & Access Management (`users`, `roles`, `permissions`, `sessions`)
2. School Configuration (`school_profiles`, `academic_sessions`, `classes`, `sections`)
3. Student Information (`students`, `guardians`, `enrollments`)
4. Admissions (`applicants`, `admission_applications`)
5. Staff & HR (`staff_members`, `departments`, `designations`)
6. Attendance (`attendance_sessions`, `attendance_records`)
7. Academic Management (`syllabus_units`, `lesson_plans`, `homework`)
8. Timetable (`timetables`, `timetable_entries`, `rooms`)
9. Examination (`examinations`, `examination_marks`, `examination_results`)
10. Finance & Fees (`fee_challans`, `fee_payments`, `expenses`)
11. Payroll (`salary_structures`, `payroll_runs`, `payroll_items`)
12. Library (`books`, `book_copies`, `library_loans`)
13. Transport (`vehicles`, `drivers`, `transport_routes`, `student_allocations`)
14. Approval Workflows (`approval_requests`, `approval_decisions`, `delegations`)
15. Notifications (`notifications`, `notification_deliveries`)
16. Document Management (`stored_files`, `document_records`)
17. Audit & Security (`audit_logs`, `security_events`, `outbox_events`)

---

## 3. Core Database Design Principles

### 3.1 Relational Integrity
- Enforce explicit foreign keys, unique constraints, check constraints, and NOT NULL rules.
- Do not rely exclusively on application code for data integrity.

### 3.2 Normalization & Data Ownership
- Operational data is normalized (3NF).
- Each module owns its entities; cross-module references use UUID foreign keys without duplicate authoritative columns.

### 3.3 Historical & Transactional Integrity
- Use PostgreSQL transactions for multi-step atomic operations (e.g. fee payment + ledger posting + challan update).
- Preserve historical records (enrollments, result snapshots, employment history, attendance corrections) rather than overwriting.

### 3.4 Identifiers & Types
- Primary keys: UUID (`@default(uuid()) @db.Uuid`).
- Currency amounts: `NUMERIC(14, 2)` (Pakistani Rupees, never floating point).
- Timestamps: `TIMESTAMPTZ` (stored in UTC).
- Dates: `DATE` (calendar dates without timezone).
