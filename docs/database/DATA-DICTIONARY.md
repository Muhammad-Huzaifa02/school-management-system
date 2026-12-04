# Complete Master Data Dictionary

**File:** `docs/database/DATA-DICTIONARY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Module Table & Column Summary

### Identity & Security Module
- **`users`**: `id` (UUID, PK), `username` (VARCHAR 100, Unique), `email` (VARCHAR 255), `phone_number` (VARCHAR 30), `password_hash` (TEXT), `display_name` (VARCHAR 200), `status` (Enum), `created_at` (TIMESTAMPTZ).
- **`roles`**: `id` (UUID, PK), `code` (VARCHAR 80, Unique), `name` (VARCHAR 150), `is_system_role` (BOOLEAN).
- **`permissions`**: `id` (UUID, PK), `code` (VARCHAR 150, Unique), `module` (VARCHAR 100), `action` (VARCHAR 80).
- **`user_roles`**: `id` (UUID, PK), `user_id` (FK -> users), `role_id` (FK -> roles), `assigned_at` (TIMESTAMPTZ).
- **`user_sessions`**: `id` (UUID, PK), `user_id` (FK -> users), `refresh_token_hash` (TEXT), `expires_at` (TIMESTAMPTZ), `revoked_at` (TIMESTAMPTZ).

### School Configuration Module
- **`school_profiles`**: `id` (UUID, PK), `school_code` (VARCHAR 50), `name` (VARCHAR 200), `currency_code` (CHAR 3, default 'PKR'), `timezone` (VARCHAR 80, default 'Asia/Karachi').
- **`academic_sessions`**: `id` (UUID, PK), `name` (VARCHAR 100), `start_date` (DATE), `end_date` (DATE), `is_current` (BOOLEAN).
- **`classes`**: `id` (UUID, PK), `code` (VARCHAR 50), `name` (VARCHAR 100), `sort_order` (INT).
- **`sections`**: `id` (UUID, PK), `class_id` (FK -> classes), `academic_session_id` (FK -> academic_sessions), `code` (VARCHAR 50), `capacity` (INT).
- **`subjects`**: `id` (UUID, PK), `code` (VARCHAR 50, Unique), `name` (VARCHAR 150).

### Students & Admissions Module
- **`applicants`**: `id` (UUID, PK), `application_number` (VARCHAR 60, Unique), `full_name` (VARCHAR 200), `requested_class_id` (FK -> classes), `application_status` (Enum).
- **`students`**: `id` (UUID, PK), `user_id` (FK -> users, Nullable), `admission_number` (VARCHAR 60, Unique), `full_name` (VARCHAR 200), `date_of_birth` (DATE), `student_status` (Enum).
- **`guardians`**: `id` (UUID, PK), `user_id` (FK -> users, Nullable), `full_name` (VARCHAR 200), `phone_number` (VARCHAR 30).
- **`student_guardians`**: `id` (UUID, PK), `student_id` (FK -> students), `guardian_id` (FK -> guardians), `relationship` (VARCHAR 50), `is_primary_contact` (BOOLEAN).
- **`student_enrollments`**: `id` (UUID, PK), `student_id` (FK -> students), `academic_session_id` (FK -> academic_sessions), `class_id` (FK -> classes), `section_id` (FK -> sections), `roll_number` (VARCHAR 50).

### Staff, HR & Attendance Module
- **`staff_members`**: `id` (UUID, PK), `user_id` (FK -> users, Nullable), `employee_number` (VARCHAR 60, Unique), `full_name` (VARCHAR 200), `department_id` (FK), `designation_id` (FK), `employment_status` (Enum).
- **`attendance_sessions`**: `id` (UUID, PK), `attendance_type` (Enum), `academic_session_id` (FK), `attendance_date` (DATE), `session_status` (Enum).
- **`attendance_records`**: `id` (UUID, PK), `attendance_session_id` (FK), `student_id` (FK, Nullable), `staff_member_id` (FK, Nullable), `attendance_status` (Enum).

### Academics, Timetable & Examinations Module
- **`timetables`**: `id` (UUID, PK), `academic_session_id` (FK), `status` (Enum), `published_at` (TIMESTAMPTZ).
- **`timetable_entries`**: `id` (UUID, PK), `timetable_id` (FK), `class_id` (FK), `section_id` (FK), `subject_id` (FK), `staff_member_id` (FK), `room_id` (FK), `period_id` (FK), `day_of_week` (INT).
- **`examinations`**: `id` (UUID, PK), `academic_session_id` (FK), `name` (VARCHAR 150), `start_date` (DATE), `end_date` (DATE), `status` (Enum).
- **`examination_marks`**: `id` (UUID, PK), `examination_subject_id` (FK), `student_id` (FK), `obtained_marks` (NUMERIC 5, 2), `marks_status` (Enum).
- **`examination_results`**: `id` (UUID, PK), `examination_id` (FK), `student_id` (FK), `total_marks` (NUMERIC), `obtained_marks` (NUMERIC), `percentage` (NUMERIC 5,2), `grade_code` (VARCHAR 10), `result_status` (Enum).

### Finance, Fee & Payroll Module
- **`fee_challans`**: `id` (UUID, PK), `challan_number` (VARCHAR 80, Unique), `student_id` (FK), `academic_session_id` (FK), `due_date` (DATE), `total_amount` (NUMERIC 14,2), `paid_amount` (NUMERIC 14,2), `outstanding_amount` (NUMERIC 14,2), `status` (Enum).
- **`fee_payments`**: `id` (UUID, PK), `payment_reference` (VARCHAR 100, Unique), `student_id` (FK), `fee_challan_id` (FK), `amount` (NUMERIC 14,2), `payment_method` (VARCHAR 50), `payment_date` (TIMESTAMPTZ).
- **`financial_transactions`**: `id` (UUID, PK), `transaction_number` (VARCHAR 100, Unique), `transaction_date` (DATE), `transaction_type` (Enum), `status` (Enum).
- **`financial_transaction_lines`**: `id` (UUID, PK), `financial_transaction_id` (FK), `financial_account_id` (FK), `debit_amount` (NUMERIC 14,2), `credit_amount` (NUMERIC 14,2).
- **`salary_structures`**: `id` (UUID, PK), `staff_member_id` (FK), `basic_salary` (NUMERIC 14,2), `status` (Enum).
- **`payroll_runs`**: `id` (UUID, PK), `payroll_period_id` (FK), `status` (Enum), `finalized_at` (TIMESTAMPTZ).
- **`payroll_items`**: `id` (UUID, PK), `payroll_run_id` (FK), `staff_member_id` (FK), `gross_amount` (NUMERIC 14,2), `deduction_amount` (NUMERIC 14,2), `net_amount` (NUMERIC 14,2).

### Library, Transport & Approvals Module
- **`books`**: `id` (UUID, PK), `isbn` (VARCHAR 50), `title` (VARCHAR 255), `category_id` (FK).
- **`book_copies`**: `id` (UUID, PK), `book_id` (FK), `copy_code` (VARCHAR 80, Unique), `barcode` (VARCHAR 100), `availability_status` (Enum).
- **`library_loans`**: `id` (UUID, PK), `book_copy_id` (FK), `library_member_id` (FK), `issued_at` (TIMESTAMPTZ), `due_at` (TIMESTAMPTZ), `returned_at` (TIMESTAMPTZ).
- **`vehicles`**: `id` (UUID, PK), `registration_number` (VARCHAR 50, Unique), `capacity` (INT), `vehicle_status` (Enum).
- **`student_transport_allocations`**: `id` (UUID, PK), `student_id` (FK), `transport_route_id` (FK), `transport_stop_id` (FK), `allocation_status` (Enum).
- **`approval_requests`**: `id` (UUID, PK), `request_number` (VARCHAR 80, Unique), `module` (VARCHAR 100), `entity_type` (VARCHAR 100), `entity_id` (UUID), `submitted_by_user_id` (FK), `request_status` (Enum).
- **`approval_decisions`**: `id` (UUID, PK), `approval_request_id` (FK), `decision` (Enum), `decision_reason` (TEXT), `decided_by_user_id` (FK), `decided_at` (TIMESTAMPTZ).
- **`audit_logs`**: `id` (UUID, PK), `actor_user_id` (FK, Nullable), `action` (VARCHAR 100), `module` (VARCHAR 100), `entity_type` (VARCHAR 100), `entity_id` (UUID), `occurred_at` (TIMESTAMPTZ), `change_summary` (JSONB).
