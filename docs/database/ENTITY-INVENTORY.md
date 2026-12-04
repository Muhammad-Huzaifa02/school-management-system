# Complete Entity Inventory

**File:** `docs/database/ENTITY-INVENTORY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Summary of System Entities (68 Core Tables)

### Module 01: Identity & Security (8 Entities)
`users`, `roles`, `permissions`, `user_roles`, `role_permissions`, `user_sessions`, `password_reset_tokens`, `mfa_methods`, `login_events`.

### Module 02: School Configuration (8 Entities)
`school_profiles`, `school_settings`, `academic_sessions`, `education_levels`, `classes`, `sections`, `subjects`, `class_subjects`, `school_calendar_events`, `configuration_change_logs`.

### Module 03: Students & Admissions (10 Entities)
`applicants`, `admission_applications`, `admission_status_history`, `students`, `guardians`, `student_guardians`, `student_enrollments`, `student_lifecycle_events`, `student_documents`, `student_transfers`, `student_withdrawals`.

### Module 04: Staff & HR (6 Entities)
`departments`, `designations`, `staff_members`, `staff_employment_history`, `teacher_assignments`, `leave_types`, `leave_requests`, `leave_request_history`.

### Module 05: Attendance (4 Entities)
`attendance_sessions`, `attendance_records`, `attendance_correction_requests`.

### Module 06: Academics & Homework (4 Entities)
`syllabus_units`, `lesson_plans`, `homework_assignments`, `academic_resources`.

### Module 07: Timetable (5 Entities)
`timetable_periods`, `rooms`, `timetables`, `timetable_entries`, `timetable_change_history`.

### Module 08: Examination (10 Entities)
`examinations`, `examination_subjects`, `examination_registrations`, `examination_marks`, `examination_results`, `examination_result_corrections`, `grading_scales`, `grading_scale_ranges`.

### Module 09: Finance & Fees (10 Entities)
`fee_categories`, `fee_structures`, `fee_structure_items`, `student_fee_assignments`, `fee_challans`, `fee_challan_items`, `fee_payments`, `fee_payment_allocations`, `fee_adjustments`, `expense_categories`, `expense_records`, `payment_reversals`.

### Module 10: General Ledger Accounting (3 Entities)
`financial_accounts`, `financial_transactions`, `financial_transaction_lines`.

### Module 11: Payroll (7 Entities)
`salary_structures`, `salary_components`, `payroll_periods`, `payroll_runs`, `payroll_items`, `payroll_item_components`, `payroll_payments`.

### Module 12: Library (8 Entities)
`book_categories`, `books`, `book_authors`, `book_copies`, `library_members`, `library_loans`, `library_reservations`, `library_incidents`, `library_charges`.

### Module 13: Transport (10 Entities)
`vehicles`, `drivers`, `transport_routes`, `transport_stops`, `route_stops`, `vehicle_assignments`, `student_transport_allocations`, `vehicle_maintenance_records`, `transport_incidents`, `transport_documents`.

### Module 14: Approvals & Governance (7 Entities)
`approval_workflows`, `approval_workflow_versions`, `approval_steps`, `approval_requests`, `approval_decisions`, `approval_delegations`, `approval_comments`, `approval_request_history`.

### Module 15: Notifications & Documents (8 Entities)
`notification_templates`, `notifications`, `notification_deliveries`, `notification_preferences`, `communication_logs`, `stored_files`, `document_records`, `document_links`, `document_access_logs`.

### Module 16: Audit, History & System Operations (5 Entities)
`audit_logs`, `record_versions`, `security_events`, `background_jobs`, `integration_events`, `outbox_events`.
