# Relationship Inventory & Foreign Keys

**File:** `docs/database/RELATIONSHIP-INVENTORY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Key Cross-Module Foreign Key Mappings

| Source Table | Foreign Key Column | Target Table | Deletion Rule | Cardinality |
| :--- | :--- | :--- | :--- | :--- |
| `user_roles` | `user_id` | `users.id` | `CASCADE` | N : 1 |
| `user_roles` | `role_id` | `roles.id` | `RESTRICT` | N : 1 |
| `sections` | `class_id` | `classes.id` | `RESTRICT` | N : 1 |
| `sections` | `academic_session_id` | `academic_sessions.id` | `RESTRICT` | N : 1 |
| `student_enrollments` | `student_id` | `students.id` | `RESTRICT` | N : 1 |
| `student_enrollments` | `class_id` | `classes.id` | `RESTRICT` | N : 1 |
| `student_enrollments` | `section_id` | `sections.id` | `RESTRICT` | N : 1 |
| `staff_members` | `department_id` | `departments.id` | `RESTRICT` | N : 1 |
| `staff_members` | `designation_id` | `designations.id` | `RESTRICT` | N : 1 |
| `attendance_records` | `attendance_session_id`| `attendance_sessions.id`| `RESTRICT` | N : 1 |
| `attendance_records` | `student_id` | `students.id` | `RESTRICT` | N : 1 |
| `timetable_entries` | `timetable_id` | `timetables.id` | `CASCADE` | N : 1 |
| `timetable_entries` | `staff_member_id` | `staff_members.id` | `RESTRICT` | N : 1 |
| `examination_marks` | `examination_subject_id`| `examination_subjects.id`| `RESTRICT` | N : 1 |
| `examination_marks` | `student_id` | `students.id` | `RESTRICT` | N : 1 |
| `fee_challans` | `student_id` | `students.id` | `RESTRICT` | N : 1 |
| `fee_payments` | `fee_challan_id` | `fee_challans.id` | `RESTRICT` | N : 1 |
| `financial_transaction_lines` | `financial_transaction_id`| `financial_transactions.id`| `CASCADE` | N : 1 |
| `payroll_items` | `payroll_run_id` | `payroll_runs.id` | `CASCADE` | N : 1 |
| `library_loans` | `book_copy_id` | `book_copies.id` | `RESTRICT` | N : 1 |
| `student_transport_allocations`| `student_id` | `students.id` | `RESTRICT` | N : 1 |
| `approval_decisions` | `approval_request_id` | `approval_requests.id` | `CASCADE` | N : 1 |
