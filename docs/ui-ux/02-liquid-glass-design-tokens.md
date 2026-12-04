# 02 — Liquid Glass Design Tokens and Visual Language

**File:** `docs/ui-ux/02-liquid-glass-design-tokens.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Define reusable visual tokens and surface styles for the complete application.

---

## 2. Glass Surface Hierarchy

### Level 0 — Application Background
Used as the backdrop behind all application content.
- Soft neutral or subtle gradient background.
- Optional abstract ambient shapes.
- No distracting imagery.
- Sufficient contrast behind translucent components.

### Level 1 — Primary Glass Surface
Used for:
- Main content panels.
- Dashboard cards.
- Navigation containers.
- Large sections.
- Medium translucency with controlled background blur, thin border, and soft shadow.

### Level 2 — Elevated Glass Surface
Used for:
- Dialogs.
- Popovers.
- Floating menus.
- Important summary cards.
- Higher visual elevation and more opaque surface than Level 1.

### Level 3 — Critical Content Surface
Used for:
- Financial tables.
- Examination marks.
- Student records.
- Sensitive forms.
- High readability, opaque background, minimal transparency, clear borders and separators.

---

## 3. Design Tokens

Centralized tokens include:

### Surface Tokens
- `surface.background`
- `surface.glass.primary`
- `surface.glass.secondary`
- `surface.glass.elevated`
- `surface.glass.critical`

### Border Tokens
- `border.subtle`
- `border.default`
- `border.focus`
- `border.strong`

### Shadow Tokens
- `shadow.card`
- `shadow.floating`
- `shadow.dialog`

### Blur Tokens
- `blur.subtle`
- `blur.standard`
- `blur.strong`

### Radius Tokens
- `radius.small`
- `radius.medium`
- `radius.large`
- `radius.extraLarge`
- `radius.pill`

### Spacing Tokens
- `spacing.1` through `spacing.12`

---

## 4. Suggested Initial Values

| Token | Initial Value |
| :--- | :--- |
| Small radius | 8 px |
| Medium radius | 12 px |
| Large radius | 18 px |
| Extra-large radius | 24 px |
| Pill radius | 999 px |
| Base spacing | 4 px |
| Card padding | 20 px |
| Large panel padding | 24 px |
| Small control height | 36 px |
| Standard control height | 44 px |
| Large control height | 52 px |

---

## 5. Glass Interaction States

- **Default:** Normal translucent appearance.
- **Hover:** Slight increase in surface brightness and border visibility.
- **Focus:** Clearly visible focus outline.
- **Pressed:** Small visual response without excessive scaling.
- **Disabled:** Reduced emphasis, with readable text and clear disabled state.
- **Loading:** Progress indicator shown while preventing duplicate submission.

---

## 6. Performance Rules

- Avoid stacking multiple expensive blur effects.
- Prefer reusable surface styles.
- Use simpler surfaces on low-performance devices.
- Do not blur large full-screen regions unnecessarily.
- Respect reduced-motion preferences.
- Avoid rebuilding the entire application for minor theme changes.

---

## 7. Acceptance Criteria

- All visual effects use centralized tokens.
- Glass surfaces have consistent elevation.
- Important data uses readable surfaces.
- Design remains usable if blur is disabled.
- Theme changes do not break component contrast.
