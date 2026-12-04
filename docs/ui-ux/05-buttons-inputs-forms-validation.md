# 05 — Buttons, Inputs, Forms and Validation

**File:** `docs/ui-ux/05-buttons-inputs-forms-validation.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Standardize form interactions and data entry across every module.

---

## 2. Button Types

- **Primary:** Save, Submit, Create, Confirm.
- **Secondary:** Cancel, Back, View Details.
- **Tertiary:** Clear, Reset Filters, View More.
- **Destructive:** Deactivate, Revoke, Reject, Delete (requires formal confirmation dialog).

---

## 3. Input Components

Provide reusable controls for:
- Text & Multiline text.
- Number, Email, Phone, Password.
- Date, Time, Date Range.
- Dropdown & Searchable Dropdown.
- Multi-select, Checkbox, Radio group, Switch.
- File upload & Search field.

---

## 4. Form Layout & Validation

Form Layout:
1. Form title & description.
2. Clearly labeled fields with required indicators (*).
3. Inline validation error messages.
4. Primary & Secondary action buttons.

Validation Rules:
- Both client-side and backend validation.
- Display errors near the relevant field.
- Preserve entered valid data on error.
- Prevent duplicate form submissions (disable button & show loading indicator).

---

## 5. Sensitive Forms & Confirmation

Require explicit confirmation and authorization for:
- Salary changes.
- Financial adjustments.
- Student withdrawal.
- Final examination results.
- Role and permission changes.
- Approval decisions.

---

## 6. Acceptance Criteria

- Forms use consistent shared input components.
- Invalid data is caught by backend validation.
- Users receive clear inline validation messages.
- Duplicate submissions are prevented.
