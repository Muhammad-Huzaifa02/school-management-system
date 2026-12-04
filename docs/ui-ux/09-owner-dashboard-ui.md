# 09 — Owner Portal Dashboard UI Specification

**File:** `docs/ui-ux/09-owner-dashboard-ui.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Provide the Owner with a high-level institutional overview and access to authorized approvals and reports.

---

## 2. Dashboard Layout

### Header Toolbar
- Welcome greeting & active academic session (e.g. "2025–2026").
- Date filter picker & export quick button.

### 10 Primary Metric Cards
1. Total Enrolled Students.
2. Student Attendance Rate (%).
3. Active Staff Count.
4. Staff Attendance Rate (%).
5. Monthly Fee Collection (PKR).
6. Outstanding Fees (PKR).
7. Total Income (PKR).
8. Total Expenses (PKR).
9. Payroll Summary (PKR).
10. Pending Approvals Count.

---

## 3. Key Dashboard Widgets

- **Financial Ledger Chart:** Income vs. Expense monthly comparison line graph.
- **Fee Default Breakdown:** Outstanding fee summary by class section.
- **Executive Approval Center:** List of pending high-value expenses (> PKR 50,000) and fee waivers (> 20%) requiring Owner sign-off.
- **Academic & Attendance Summary:** High-level pass rate and attendance alerts.

---

## 4. Acceptance Criteria

- All KPI numbers match authoritative backend financial and academic ledgers.
- Approval widgets allow direct navigation to request decision screens.
- No direct editing of raw operational records from dashboard cards.
