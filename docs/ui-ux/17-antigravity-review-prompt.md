# 17 — Antigravity Design Review & Planning Instructions

**File:** `docs/ui-ux/17-antigravity-review-prompt.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Antigravity Review Prompt Context

This document contains instructions for AI coding agents and reviewers evaluating the Batch 5 UI/UX design specifications.

---

## 2. Instructions for AI Coding Agents

When reviewing or implementing UI components from Batch 5:
1. Inspect all 17 documents in `docs/ui-ux/` alongside `PRD.md`, `architecture.md`, `rules.md`, and `AGENTS.md`.
2. Verify that Flutter code strictly utilizes the shared design system components in `lib/core/design_system/`.
3. Confirm that light and dark glass theme tokens are honored and contrast ratios exceed WCAG 2.2 AA standards.
4. Ensure responsive breakpoints ($< 480\text{px}$, $480\text{--}767\text{px}$, $768\text{--}1023\text{px}$, $\ge 1024\text{px}$) are handled via `ResponsiveLayout`.
5. Do not claim UI screens or widgets have been built unless widget tests or verified implementation exists in `lib/`.
