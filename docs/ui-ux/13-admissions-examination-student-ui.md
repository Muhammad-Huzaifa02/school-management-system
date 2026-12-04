# 13 — Admissions, Examination and Student Management UI Specification

**File:** `docs/ui-ux/13-admissions-examination-student-ui.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Define consistent interfaces for student profile management, admission applications, and BISE examination operations.

---

## 2. Student Master Profile UI

Layout:
- **Profile Banner:** Photo, Name, Roll No, Class & Section, Status badge.
- **Tabbed Panels:**
  1. Overview & Guardian Info.
  2. Academic History.
  3. Attendance Record (%).
  4. Fee Challan Ledger (Permission-restricted).
  5. Uploaded Documents (Birth certificate, CNIC).
  6. Service Allocations (Transport, Library).

---

## 3. Admissions & Examination Workspaces

- **Admissions Kanban Board:** Applications grouped by status (Inquiry $\rightarrow$ Submitted $\rightarrow$ Under Verification $\rightarrow$ Test Scheduled $\rightarrow$ Approved $\rightarrow$ Enrolled).
- **Exam Date Sheet Builder:** Exam term selector, subject date/time grid, venue/invigilator mapping.
- **BISE Mark Sheets & Report Cards:** Mark entry validation table, result locking switch, vector PDF report card preview.

---

## 4. Acceptance Criteria

- Student profile tabs restrict sensitive information based on active user RBAC.
- Locked exam terms display read-only mark indicators.
- Vector PDF report cards render accurately.
