# 03 — Color System, Typography, Spacing and Layout

**File:** `docs/ui-ux/03-color-typography-spacing-layout.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Define the global color palette, typography, spacing and layout rules.

---

## 2. Brand Direction

Use a professional school-management visual identity:
- **Primary:** Deep blue (`#244B78`).
- **Secondary:** Teal (`#168C8C`).
- **Accent:** Restrained cyan (`#48A9C5`).
- **Background:** Cool neutral (`#EEF3F8`).
- **Surfaces:** Translucent white (`#FFFFFF`) or dark neutral.
- **Text:** High-contrast neutral shades (`#172435`).

---

## 3. Initial Color Tokens

| Token | Light Theme Value | Dark Theme Value |
| :--- | :--- | :--- |
| **Primary** | `#244B78` | `#4C82C1` |
| **Primary Light** | `#DCEBFA` | `#1A2F48` |
| **Secondary** | `#168C8C` | `#22B3B3` |
| **Accent** | `#48A9C5` | `#58C7E7` |
| **Background** | `#EEF3F8` | `#0E1724` |
| **Surface** | `#FFFFFF` | `#172233` |
| **Text Primary** | `#172435` | `#F0F4F8` |
| **Text Secondary** | `#617184` | `#9CB0C7` |
| **Border** | `#D8E1EB` | `#293B52` |
| **Success** | `#21845A` | `#2EAD77` |
| **Warning** | `#B7791F` | `#E09C35` |
| **Error** | `#C33D48` | `#E55964` |
| **Info** | `#2674B8` | `#4CA2EB` |

---

## 4. Typography Scale

| Style | Size | Usage |
| :--- | :--- | :--- |
| **Display** | 32 px | Hero headlines |
| **Page Title** | 26 px | Portal section titles |
| **Section Title** | 21 px | Panel subheaders |
| **Card Title** | 17 px | Card headings |
| **Body** | 14–16 px | Standard content text |
| **Supporting Text**| 13 px | Form captions, subtitles |
| **Small Metadata** | 12 px | Timestamps, tags |
| **Large KPI** | 28–36 px | Dashboard metric numbers |

Support for English and Urdu with clean fallback rendering.

---

## 5. Spacing System

4 px base spacing:
- **4 px:** Very small separation.
- **8 px:** Compact spacing.
- **12 px:** Control spacing.
- **16 px:** Normal spacing.
- **20 px:** Card spacing.
- **24 px:** Section spacing.
- **32 px:** Major separation.
- **40 px:** Large section separation.

---

## 6. Responsive Layout Grids

- **Desktop:** Persistent sidebar, top navigation, main content area, optional contextual panel.
- **Tablet:** Collapsible navigation, adaptive grid, simplified card layout.
- **Mobile:** Compact topbar, bottom navigation or drawer, single-column content, scrollable tables.

Grid column arrangements:
- Wide Desktop: 3–4 columns.
- Medium Screens: 2 columns.
- Mobile: 1 column.

---

## 7. Acceptance Criteria

- All text styles use centralized typography definitions.
- Colors use semantic tokens.
- Light and dark themes remain readable.
- Layout adapts without horizontal overflow.
- Urdu and English text render correctly.
