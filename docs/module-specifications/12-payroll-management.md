# 12 — Payroll Management

**File:** `docs/module-specifications/12-payroll-management.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Manage staff salary configuration, payroll preparation, deductions, approved adjustments, payment records and payroll reporting.

---

## 2. Payroll Data

- Employee reference.
- Salary structure.
- Basic salary.
- Approved allowances.
- Approved deductions.
- Attendance inputs.
- Leave inputs.
- Overtime inputs, if policy supports them.
- Payroll period.
- Net payable amount.
- Payment status.

---

## 3. Core Functionality

- Salary structure management.
- Payroll period creation.
- Payroll calculation.
- Attendance integration.
- Leave integration.
- Allowance and deduction management.
- Payroll review.
- Approval workflow.
- Payment recording.
- Payslip generation.
- Payroll history.

---

## 4. Payroll Workflow

1. Payroll period is opened.
2. Eligible staff are identified.
3. Salary configuration is loaded.
4. Attendance and leave data are retrieved.
5. Authorized adjustments are included.
6. Payroll is calculated.
7. Validation checks run.
8. Accountant reviews payroll.
9. Required approvals are obtained.
10. Payment is recorded.
11. Payslips are generated.
12. Payroll period is finalized.

---

## 5. Security and Financial Controls

- Restrict salary visibility.
- Require authorization for salary changes.
- Prevent unauthorized self-approval.
- Preserve historical salary structures.
- Record payroll recalculations.
- Protect finalized payroll.
- Use reversal or adjustment procedures for corrections.

---

## 6. Reports

- Monthly payroll.
- Employee payslips.
- Department payroll.
- Allowance summaries.
- Deduction summaries.
- Payroll payment status.
- Payroll history.

---

## 7. Acceptance Criteria

- Payroll calculations use approved rules.
- Salary changes are auditable.
- Unauthorized users cannot access salary details.
- Payroll cannot be finalized without required checks and approvals.
