# Frontend Architecture

**File:** `docs/architecture/02-frontend-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define the architecture of the Flutter frontend across web, Windows, Android and iOS.

---

## 2. Technology

- Flutter
- Dart
- Provider
- REST API client
- WebSocket client
- Secure platform storage
- Shared design system

Use stable compatible package versions after validating them.

---

## 3. Frontend Principles

1. Feature-based organization.
2. Reusable components.
3. Centralized theme management.
4. Consistent state management.
5. Responsive layouts.
6. Accessible interactions.
7. Separation of UI and business logic.
8. Secure handling of authentication tokens.
9. Consistent error and loading states.
10. Liquid Glass visual design.

---

## 4. Recommended Project Structure

```
frontend/
└── school_management/
    ├── lib/
    │   ├── main.dart
    │   ├── app/
    │   │   ├── app.dart
    │   │   ├── router/
    │   │   └── bootstrap/
    │   ├── core/
    │   │   ├── config/
    │   │   ├── constants/
    │   │   ├── errors/
    │   │   ├── network/
    │   │   ├── security/
    │   │   ├── storage/
    │   │   ├── theme/
    │   │   ├── widgets/
    │   │   └── utilities/
    │   ├── shared/
    │   │   ├── models/
    │   │   ├── providers/
    │   │   └── components/
    │   └── features/
    │       ├── authentication/
    │       ├── dashboard/
    │       ├── administration/
    │       ├── students/
    │       ├── admissions/
    │       ├── staff/
    │       ├── attendance/
    │       ├── academics/
    │       ├── timetable/
    │       ├── examinations/
    │       ├── finance/
    │       ├── library/
    │       ├── transport/
    │       ├── notifications/
    │       ├── approvals/
    │       ├── reports/
    │       └── ai_assistant/
    ├── test/
    └── pubspec.yaml
```

---

## 5. Feature Structure

Each feature should follow a consistent internal structure.

Example:
```
students/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── pages/
    ├── widgets/
    └── providers/
```

Do not create unnecessary abstractions for simple features. Keep the structure consistent and maintainable.

---

## 6. State Management

Provider is the baseline state-management solution.

Use:
- Authentication provider.
- User session provider.
- Permission provider.
- Theme provider.
- Notification provider.
- Feature-specific providers.

Avoid putting all application state into one global provider.

---

## 7. Navigation

Implement centralized routing.

Navigation must consider:
- Authentication state.
- Assigned role.
- Effective permissions.
- Active account status.
- Feature availability.

Hiding a route from navigation does not replace backend authorization.

---

## 8. Liquid Glass Design System

The entire application must use the approved Liquid Glass aesthetic.

Design elements:
- Frosted glass surfaces.
- Controlled transparency.
- Background blur.
- Floating navigation.
- Layered cards.
- Soft shadows.
- Subtle borders.
- Refined gradients.
- Smooth transitions.
- Rounded corners.
- Consistent typography.

Maintain readable contrast and accessible text sizes.

Do not apply excessive blur to data-heavy tables, forms, financial records or examination results.

---

## 9. Responsive Design

Provide layouts for:
- Desktop and wide screens.
- Laptop screens.
- Tablets.
- Mobile phones.

Avoid simply shrinking desktop layouts for mobile.

Use adaptive navigation and responsive data presentation.

---

## 10. Portal Shells

The application must support dedicated experiences for:
- Owner.
- Principal.
- Vice Principal.
- Teacher.
- Accountant.
- Admissions Officer.
- Examination Controller.
- Librarian.
- Transport Manager.
- Student.
- Parent/Guardian.

Shared components should be reused, but each portal must expose only authorized functionality.

---

## 11. API Communication

Use a centralized API client responsible for:
- Base URL configuration.
- Request headers.
- Authentication.
- Response parsing.
- Error mapping.
- Timeouts.
- Retry rules where safe.

Do not automatically retry non-idempotent financial operations.

---

## 12. UI States

Every data-driven page must handle:
- Initial loading.
- Empty results.
- Successful results.
- Validation errors.
- Permission errors.
- Network errors.
- Server errors.
- Expired sessions.

---

## 13. Security

- Never hardcode secrets.
- Use secure platform storage for sensitive tokens.
- Do not store passwords locally.
- Clear protected data on logout.
- Do not trust client-supplied role or permission claims.
- Avoid exposing sensitive student or staff data in logs.

---

## 14. Testing

Use Flutter testing tools for:
- Unit tests.
- Widget tests.
- Provider tests.
- Navigation tests.
- Authentication tests.
- Responsive layout tests.
- Accessibility checks.

---

## 15. Acceptance Criteria

The frontend architecture is accepted when:
- Project structure is established.
- Feature boundaries are clear.
- Provider conventions are documented.
- Navigation is centralized.
- Theme tokens are centralized.
- Liquid Glass components are reusable.
- Responsive behavior is defined.
- API communication is centralized.
- Security requirements are documented.
