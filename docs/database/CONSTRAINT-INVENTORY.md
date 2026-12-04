# Master Database Constraint Inventory

**File:** `docs/database/CONSTRAINT-INVENTORY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Unique Constraints Summary

- **`users`**: `UNIQUE(username)` (where username supplied)
- **`roles`**: `UNIQUE(code)`
- **`permissions`**: `UNIQUE(code)`
- **`user_roles`**: `UNIQUE(user_id, role_id)`
- **`subjects`**: `UNIQUE(code)`
- **`sections`**: `UNIQUE(class_id, academic_session_id, code)`
- **`students`**: `UNIQUE(admission_number)`
- **`staff_members`**: `UNIQUE(employee_number)`
- **`student_guardians`**: `UNIQUE(student_id, guardian_id)`
- **`examination_marks`**: `UNIQUE(examination_subject_id, student_id)`
- **`examination_results`**: `UNIQUE(examination_id, student_id)`
- **`fee_challans`**: `UNIQUE(challan_number)`
- **`fee_payments`**: `UNIQUE(payment_reference)`
- **`book_copies`**: `UNIQUE(copy_code)`
- **`vehicles`**: `UNIQUE(registration_number)`
- **`approval_requests`**: `UNIQUE(request_number)`

---

## 2. Check Constraints Summary

- **Academic Sessions:** `CHECK (end_date >= start_date)`
- **Financial Balances:** `CHECK (payable_amount >= 0)`, `CHECK (paid_amount >= 0)`
- **Ledger Lines:** `CHECK (debit_amount >= 0 AND credit_amount >= 0)`
- **Exam Marks:** `CHECK (obtained_marks >= 0 AND obtained_marks <= maximum_marks)`
- **Vehicle Capacity:** `CHECK (capacity > 0)`
