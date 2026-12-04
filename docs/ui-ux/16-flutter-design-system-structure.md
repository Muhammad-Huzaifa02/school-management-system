# 16 — Recommended Flutter Design System Folder Structure

**File:** `docs/ui-ux/16-flutter-design-system-structure.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Directory Structure Blueprint

```
lib/
├── core/
│   ├── design_system/
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   ├── light_theme.dart
│   │   │   ├── dark_theme.dart
│   │   │   ├── app_colors.dart
│   │   │   ├── app_typography.dart
│   │   │   ├── app_spacing.dart
│   │   │   ├── app_radius.dart
│   │   │   ├── app_shadows.dart
│   │   │   └── app_blur.dart
│   │   ├── surfaces/
│   │   │   ├── glass_surface.dart
│   │   │   ├── glass_card.dart
│   │   │   ├── glass_panel.dart
│   │   │   └── glass_dialog.dart
│   │   ├── buttons/
│   │   │   ├── app_button.dart
│   │   │   ├── primary_button.dart
│   │   │   ├── secondary_button.dart
│   │   │   └── destructive_button.dart
│   │   ├── inputs/
│   │   │   ├── app_text_field.dart
│   │   │   ├── app_dropdown.dart
│   │   │   ├── app_date_picker.dart
│   │   │   └── app_search_field.dart
│   │   ├── data_display/
│   │   │   ├── app_data_table.dart
│   │   │   ├── app_badge.dart
│   │   │   ├── app_avatar.dart
│   │   │   └── app_stat_card.dart
│   │   ├── feedback/
│   │   │   ├── app_loader.dart
│   │   │   ├── app_empty_state.dart
│   │   │   ├── app_error_state.dart
│   │   │   └── app_snackbar.dart
│   │   └── navigation/
│   │       ├── app_sidebar.dart
│   │       ├── app_topbar.dart
│   │       └── app_navigation.dart
│   └── application_shell/
│       ├── app_shell.dart
│       ├── responsive_layout.dart
│       └── portal_layout.dart
│
└── features/
    ├── owner/
    ├── principal/
    ├── vice_principal/
    ├── teacher/
    ├── accountant/
    ├── admissions/
    ├── examination/
    ├── library/
    └── transport/
```

---

## 2. Implementation Rules

1. Global UI components belong in `core/design_system/`.
2. Shared shell layouts belong in `core/application_shell/`.
3. Portal-specific screens belong in `features/<portal_name>/`.
4. Do not duplicate shared components inside portal directories.
5. Use Riverpod (`flutter_riverpod`) for theme and UI state providers.
6. Write Flutter widget tests for all reusable design system controls.
