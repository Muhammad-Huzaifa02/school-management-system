# 07 — Navigation, Sidebar, Topbar and Application Shell

**File:** `docs/ui-ux/07-navigation-application-shell.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Create one consistent application shell for all portals.

---

## 2. Desktop Shell Layout

1. **Left Sidebar:** School logo, portal switcher, role-filtered navigation menu, collapse toggle.
2. **Topbar:** Breadcrumbs, Global Search (`Ctrl+K`), Notifications badge, Theme switcher, User Profile menu.
3. **Main Content Area:** Active screen view with responsive padding.
4. **Contextual Panel (Optional):** Quick reference or filter drawer.

---

## 3. Navigation Behavior by Device

- **Desktop ($\ge 1024\text{px}$):** Persistent expandable sidebar.
- **Tablet ($768\text{px}\text{--}1023\text{px}$):** Collapsible sidebar rail.
- **Mobile ($< 768\text{px}$):** Compact topbar with drawer or bottom navigation bar.

---

## 4. Global Search (`Ctrl+K`)

Searchable categories (strictly RBAC-filtered):
- Students & Guardians.
- Staff members.
- Classes & Subjects.
- Fee Challans.
- Exam Date Sheets.
- Approval Requests.

System must never leak restricted records through search suggestions.

---

## 5. Acceptance Criteria

- All portals share the same core application shell (`PortalShell`).
- Navigation links dynamically adapt based on active user role claims.
- Active route is visually highlighted.
- Global search respects backend authorization rules.
