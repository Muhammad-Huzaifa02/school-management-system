# UI/UX Design System

**Project:** Autonomous AI-Powered School Management System  
**Version:** 1.0  
**Design Direction:** Liquid Glass / Glassmorphism  
**Status:** Approved visual direction; detailed tokens and components proposed  

---

## 1. Design Vision

The entire system must use a premium, modern Liquid Glass design language.

The interface should feel polished, clear, lightweight and consistent across web, Windows, Android and iOS.

The design must not sacrifice readability, accessibility or performance for visual effects.

---

## 2. Core Design Principles

1. Liquid Glass visual identity.
2. Clear information hierarchy.
3. Consistent navigation.
4. Role-specific experiences.
5. Responsive layouts.
6. Accessible contrast.
7. Reusable components.
8. Meaningful motion.
9. Clear feedback.
10. Performance-conscious rendering.

---

## 3. Liquid Glass Visual Language

### 3.1 Surfaces
Use:
- Translucent cards.
- Frosted-glass panels.
- Subtle background blur.
- Soft borders.
- Light reflections.
- Floating navigation.
- Layered surfaces.
- Controlled shadows.
- Rounded corners.

Glass effects should be subtle enough that text and data remain easy to read.

### 3.2 Backgrounds
Use restrained gradients and soft color transitions.

Backgrounds should support the content rather than compete with it.

Avoid overly busy patterns behind financial tables, examination records or forms.

### 3.3 Borders and Shadows
Use thin translucent borders and soft depth shadows.

Avoid heavy outlines, excessive glow and unnecessary visual noise.

### 3.4 Corner Radius
Proposed starting tokens:

| Component | Radius |
| :--- | :--- |
| Small controls | 10 px |
| Buttons | 12 px |
| Input fields | 12 px |
| Cards | 18 px |
| Dialogs | 22 px |
| Large panels | 24 px |

---

## 4. Color System

The system should support light, dark and system themes.

### 4.1 Proposed Semantic Colors
| Token | Purpose |
| :--- | :--- |
| **Primary** | Main actions and active navigation |
| **Secondary** | Supporting actions |
| **Accent** | Highlights |
| **Background** | Main application background |
| **Surface** | Standard content surface |
| **Glass Surface** | Translucent panels |
| **Text Primary** | Main readable text |
| **Text Secondary** | Supporting information |
| **Success** | Successful operations |
| **Warning** | Caution and pending states |
| **Error** | Errors and failed operations |
| **Info** | Informational messages |
| **Border** | Subtle separation |

### 4.2 Semantic Color Rules
- Do not use color alone to communicate status.
- Pair status colors with labels or icons.
- Keep text contrast accessible.
- Use consistent status meanings across modules.

---

## 5. Typography

Use a clean, readable typography system (e.g. Inter / Roboto).

Proposed hierarchy:
- **Display:** Major dashboard or page title.
- **H1:** Primary page title.
- **H2:** Section heading.
- **H3:** Card or panel heading.
- **Body:** Standard content.
- **Label:** Form labels.
- **Caption:** Metadata and helper text.

Tables and financial values must remain readable at normal viewing distances.

---

## 6. Layout System

- **Desktop:** Floating/translucent sidebar, top app bar, main content region, contextual side panels, dashboard grid, responsive data tables.
- **Tablet:** Collapsible navigation, adaptive card grid, scrollable tables, touch-friendly controls.
- **Mobile:** Bottom navigation or compact navigation drawer, stacked cards, full-width forms, simplified tables.

---

## 7. Application Shell

The shared application shell contains:
- School identity.
- Current portal and user role.
- Navigation.
- Global search.
- Notification center.
- User profile and account actions.
- Theme selection.
- Main page content.

Navigation items must be permission-aware.

---

## 8. Dashboard Design

Each role receives a dedicated dashboard showing only authorized data:
- **Owner:** Institutional overview, financial KPIs, admissions summary, pending approvals.
- **Principal:** School operations, attendance summaries, academic activity, staff overview.
- **Vice Principal:** Delegated operational indicators, class attendance, teacher workload.
- **Teacher:** Today's timetable, assigned classes, attendance tasks, homework activity.
- **Accountant:** Fee collection, outstanding balances, payments, expenses, payroll status.
- **Admissions Officer:** Inquiries, applications, pending documents, interview schedules.
- **Exam Controller:** Exam calendar, mark entry progress, verification, report cards.
- **Librarian:** Book inventory, active issues, overdue items, reservations.
- **Transport Manager:** Fleet overview, route assignments, vehicle capacity, safety alerts.
- **Student:** Timetable, homework, attendance, exam results.
- **Parent/Guardian:** Linked student overview, attendance, fee challans, announcements.

---

## 9. Shared Component Library

Build reusable components for: Glass cards, panels, buttons, icon buttons, text inputs, dropdowns, date pickers, search fields, data tables, status badges, dialogs, drawers, tabs, tooltips, notifications, charts, empty states, loading states, error states, and confirmation panels.

---

## 10. Motion and Interaction

Use subtle motion for navigation transitions ($180\text{--}300\text{ms}$), card appearance ($150\text{--}220\text{ms}$), dialog opening ($180\text{--}250\text{ms}$), and button clicks ($100\text{--}180\text{ms}$).

Respect system reduced-motion preferences.

---

## 11. Design Acceptance Criteria

1. All portals follow the same visual language.
2. Light and dark themes work seamlessly.
3. Responsive layouts adapt to desktop, tablet, and mobile.
4. Forms and tables remain legible.
5. Accessibility contrast meets WCAG 2.2 AA.
6. Reduced-motion settings are respected.
7. Liquid Glass effects do not degrade frame rate below 60 FPS.
