# Database Indexing Strategy and Query Optimization

**File:** `docs/database/DATABASE-INDEXING-STRATEGY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Indexing Rules

- Create B-Tree indexes for all foreign key columns involved in joins.
- Create composite indexes for high-frequency multi-column filtering query patterns.
- Avoid over-indexing tables with high write frequency.

---

## 2. Key Index Specifications

### Students & Admissions
- `INDEX idx_students_admission_no ON students(admission_number)`
- `INDEX idx_students_status ON students(student_status)`
- `INDEX idx_enrollments_lookup ON student_enrollments(academic_session_id, class_id, section_id)`

### Attendance
- `INDEX idx_attendance_session_lookup ON attendance_sessions(attendance_date, attendance_type)`
- `INDEX idx_attendance_records_student ON attendance_records(student_id)`

### Finance & Payroll
- `INDEX idx_challans_lookup ON fee_challans(student_id, status, due_date)`
- `INDEX idx_payments_date ON fee_payments(payment_date)`
- `INDEX idx_payroll_items_run ON payroll_items(payroll_run_id, staff_member_id)`

### Examinations
- `INDEX idx_marks_student ON examination_marks(student_id)`
- `INDEX idx_results_lookup ON examination_results(examination_id, student_id)`

### Approvals & Audit
- `INDEX idx_approval_requests_user ON approval_requests(assigned_to_user_id, request_status)`
- `INDEX idx_audit_logs_actor ON audit_logs(actor_user_id, occurred_at)`
