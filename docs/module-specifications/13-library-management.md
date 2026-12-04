# 13 — Library Management

**File:** `docs/module-specifications/13-library-management.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Manage the school library's catalogue, physical inventory, membership, circulation and reports.

---

## 2. Catalogue Management

- Book title.
- Author.
- Publisher.
- ISBN, where available.
- Subject/category.
- Edition.
- Publication year.
- Language.
- Shelf location.
- Total copies.
- Available copies.

---

## 3. Inventory Management

- Individual copy records.
- Unique copy identifiers.
- Barcode or QR support.
- Acquisition information.
- Condition.
- Availability status.
- Lost or damaged status.
- Stock verification.

---

## 4. Circulation

- Issue books.
- Return books.
- Renew books.
- Reserve books.
- Track overdue items.
- Record damaged or lost books.
- Maintain issue history.

---

## 5. Library Workflow

### Book Issue
1. Identify student or staff member.
2. Validate library membership.
3. Check borrowing eligibility.
4. Check book availability.
5. Validate configured borrowing limits.
6. Record issue.
7. Set due date.
8. Update inventory.
9. Generate confirmation.

### Book Return
1. Locate active issue.
2. Record return.
3. Inspect book condition.
4. Calculate overdue charges if policy applies.
5. Update copy availability.
6. Notify the member if necessary.

---

## 6. Business Rules

- A physical copy cannot be issued to multiple users simultaneously.
- Borrowing limits are configurable.
- Due dates follow library policy.
- Overdue charges follow approved policy.
- Library financial charges do not automatically restrict unrelated educational services.
- Payment recording remains under Accountant authority.
- Lost and damaged copy history is retained.

---

## 7. Reports

- Catalogue.
- Inventory.
- Available books.
- Issued books.
- Overdue books.
- Lost or damaged books.
- Member borrowing history.
- Acquisition report.

---

## 8. Acceptance Criteria

- Copy-level inventory is accurate.
- Issue and return history is preserved.
- Duplicate active issues are prevented.
- Permissions are enforced.
- Reports reflect current inventory.
