# 03 — Dashboard and Navigation Management

**File:** `docs/module-specifications/03-dashboard-and-navigation.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Provide a centralized, role-aware interface for accessing the school's modules and monitoring operational activities.

---

## 2. Dashboard Architecture

Each user receives a dashboard based on assigned permissions and responsibilities.

Dashboard components may include:
- Summary cards.
- Statistics.
- Charts.
- Pending approvals.
- Recent activities.
- Notifications.
- Upcoming events.
- Tasks.
- Quick actions.
- Reports.

---

## 3. Role Dashboards

### Owner
- Total students.
- Student attendance overview.
- Fee collection and outstanding amounts.
- Income and expense summaries.
- Payroll overview.
- Staff attendance.
- Admissions overview.
- Academic performance.
- Pending approvals.
- Institutional alerts.

### Principal
- Academic performance.
- Teacher attendance.
- Student attendance.
- Class performance.
- Pending administrative tasks.
- Staff requests.
- Complaints.
- Operational reports.

### Vice Principal
- Assigned academic and operational activities.
- Class attendance.
- Teacher workload.
- Pending delegated tasks.
- Assigned approvals.

### Teacher
- Assigned classes.
- Assigned subjects.
- Daily timetable.
- Attendance tasks.
- Homework and lesson planning.
- Assessment tasks.
- Student performance information within assigned scope.

### Accountant
- Fee collection.
- Outstanding fees.
- Daily transactions.
- Expenses.
- Payroll preparation.
- Cash and bank summaries.
- Pending financial approvals.

### Admissions Officer
- New inquiries.
- Pending applications.
- Missing documents.
- Scheduled interviews.
- Admission decisions awaiting action.
- Enrollment statistics.

### Examination Controller
- Upcoming examinations.
- Examination registrations.
- Marks submission progress.
- Verification tasks.
- Result preparation.
- Publication status.

### Librarian
- Books and inventory.
- Active issues.
- Overdue items.
- Reservations.
- Damaged or missing items.

### Transport Manager
- Vehicles.
- Drivers.
- Routes.
- Allocated students.
- Maintenance alerts.
- Transport incidents.

---

## 4. Navigation Requirements

- Role-aware sidebar.
- Responsive navigation.
- Search.
- Breadcrumbs.
- Recent modules.
- Favorites.
- Notifications.
- Quick actions.
- Permission-based menu visibility.

---

## 5. Design Requirements

Use the global Liquid Glass design system:
- Frosted-glass cards.
- Subtle translucency.
- Floating navigation.
- Rounded corners.
- Soft shadows.
- Consistent spacing.
- Smooth transitions.
- Light and dark themes.
- Accessible text contrast.

---

## 6. Performance

- Load dashboard data through optimized endpoints.
- Avoid unnecessary repeated API calls.
- Support pagination for large datasets.
- Cache suitable summary information.
- Apply role-based data filtering.

---

## 7. Acceptance Criteria

- Each role sees only authorized dashboard information.
- Dashboard statistics match source records.
- Navigation works across supported platforms.
- Dashboard loading and error states are clear.
- Layout adapts to web, desktop and mobile screens.
