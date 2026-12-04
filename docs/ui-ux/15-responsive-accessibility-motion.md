# 15 — Responsive Design, Accessibility, Motion and UI Quality Standards

**File:** `docs/ui-ux/15-responsive-accessibility-motion.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Ensure the complete system is usable across desktop, tablet and mobile devices.

---

## 2. Supported Platforms & Breakpoints

- Web browser (CanvasKit/Wasm).
- Windows desktop (x64).
- Android (API 24+).
- iOS (iOS 14+).

Breakpoints:
- **Small Mobile:** $< 480\text{px}$
- **Large Mobile:** $480\text{px}\text{--}767\text{px}$
- **Tablet:** $768\text{px}\text{--}1023\text{px}$
- **Desktop:** $1024\text{px}\text{--}1439\text{px}$
- **Large Desktop:** $\ge 1440\text{px}$

---

## 3. Accessibility Standards (WCAG 2.2 AA)

- **Text Contrast:** Minimum contrast ratio of 4.5:1 for body text, 3.0:1 for large titles.
- **Keyboard Navigation:** Logical focus traversal (`Tab` / `Shift+Tab`) across all forms and data grids.
- **Screen Reader Support:** Accessible labels on custom glass buttons and stat cards.
- **Status Indicators:** Never rely solely on color; combine text, badges, and icons.

---

## 4. Motion & Reduced Motion

Interaction Durations:
- Hover response: $100\text{--}150\text{ms}$
- Button click: $100\text{--}180\text{ms}$
- Card expansion: $150\text{--}220\text{ms}$
- Modal dialog transition: $180\text{--}250\text{ms}$
- Page transition: $180\text{--}300\text{ms}$

When system reduced-motion is enabled, replace animated blurs and transitions with instant static state swaps.

---

## 5. Acceptance Criteria

- UI compiles with zero warnings under Flutter Lints 6.0+.
- All screens adapt cleanly without horizontal overflow.
- Glass effects do not degrade frame rate below 60 FPS on target devices.
