# 04 — Glass Components and Reusable Widget Library

**File:** `docs/ui-ux/04-glass-components-widget-library.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Create a shared Flutter component library used throughout the application.

---

## 2. Core Reusable Widgets

- `GlassSurface` — Base translucent surface with configurable blur, border, and elevation.
- `GlassCard` — Content container widget.
- `GlassPanel` — Large grouped content panel.
- `GlassDialog` — Modal overlay with readable content backdrop.
- `GlassNavigation` — Navigation container widget.
- `GlassStatCard` — KPI statistic card displaying value, label, icon, and trend indicator.
- `GlassSectionHeader` — Section header with title, subtitle, and action toolbar.
- `GlassBadge` — Semantic status indicator badge.
- `GlassAvatar` — User profile image container with fallback initials.

---

## 3. Component Behavior & States

Every reusable widget must support:
- Light and dark themes.
- Centralized design tokens.
- Accessibility semantics.
- Responsive constraints.
- States: Default, Hover, Focus, Selected, Pressed, Disabled, Loading, Error.

---

## 4. Reusability Rules

1. Do not create separate copies of the same button in different modules.
2. Do not hardcode colors inside individual pages.
3. Do not hardcode border radius repeatedly.
4. Keep module-specific logic outside the global design-system package.

---

## 5. Acceptance Criteria

- Shared components are reusable across all 11 portals.
- Theme changes apply consistently.
- Components have documented APIs and widget tests.
- Modules do not duplicate global UI functionality.
