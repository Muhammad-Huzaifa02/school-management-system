# 06 — Data Tables, Lists, Cards and Data Visualization

**File:** `docs/ui-ux/06-tables-lists-cards-visualization.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Define consistent presentation for large and complex school data.

---

## 2. Table Requirements

Data tables must support:
- Column headers with sort indicators.
- Global search & multi-column filtering.
- Pagination with page size controls.
- Row selection checkboxes (where permitted).
- Numeric right-alignment and text left-alignment.
- Empty, loading, and error states.
- Export to PDF and Excel (where authorized).

---

## 3. Common Table Patterns

- **Student Table:** ID, Name, Class, Section, Guardian Contact, Status, Actions.
- **Staff Table:** Employee ID, Name, Department, Designation, Status, Actions.
- **Fee Table:** Challan No, Student, Period, Amount (PKR), Paid, Outstanding, Due Date, Status.
- **Exam Table:** Student, Class, Subject, Max Marks, Obtained Marks, Grade, Status.
- **Approval Table:** Request ID, Category, Submitted By, Date, Priority, Status, Approver.

---

## 4. Data Visualization & Charts

Supported Chart Types:
- Line charts (Attendance trends, fee collection over time).
- Bar charts (Class performance comparisons, expense categories).
- Pie/Donut charts (Admission status distribution, staff department split).

Rules:
- Provide clear labels, date filters, and accessible tabular data alternatives.
- Do not use color as the sole status indicator.

---

## 5. Acceptance Criteria

- Tables handle large datasets via server-side pagination.
- Charts accurately match underlying backend records.
- Responsive layouts adapt cleanly on desktop, tablet, and mobile.
