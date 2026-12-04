# 01 — Identity and Access Management

**File:** `docs/module-specifications/01-identity-and-access-management.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Provide centralized authentication, identity management, session control and authorization for all system users.

---

## 2. User Groups

Administrative:
- Owner
- Principal
- Vice Principal
- Teachers
- Accountant
- Admissions Officer
- Examination Controller
- Librarian
- Transport Manager

Supporting:
- Students
- Parents and Guardians

---

## 3. Core Functionality

- Secure login and logout.
- User account creation and activation.
- Password reset and recovery.
- Password change.
- Session management.
- Access and refresh token management.
- Role assignment.
- Permission assignment.
- Account suspension and reactivation.
- Multi-factor authentication capability.
- Device and session tracking.
- Login history.
- Failed-login monitoring.
- Account security notifications.

---

## 4. Authentication Requirements

Use secure password hashing such as Argon2id.

The backend must:
- Validate credentials.
- Issue short-lived access tokens.
- Manage refresh-token rotation.
- Detect revoked or expired sessions.
- Support secure logout.
- Apply rate limiting to authentication endpoints.
- Avoid revealing whether a username or email exists during recovery.
- Record security-related events.

---

## 5. Authorization Requirements

Implement centralized RBAC.

Authorization must consider:
- User identity.
- Assigned roles.
- Permissions.
- Record ownership.
- Department or class scope.
- Assigned subjects.
- Delegated authority.
- Record status.
- Approval requirements.

A hidden frontend button is not sufficient authorization. Every protected backend operation must validate permissions.

---

## 6. Account Lifecycle

1. Authorized administrator creates an account.
2. System validates required information.
3. System assigns the appropriate role.
4. User receives an account activation notification.
5. User establishes credentials.
6. Account becomes active.
7. Permissions are applied.
8. Account changes and deactivation are audited.

---

## 7. Security Rules

- Never store plaintext passwords.
- Never expose refresh tokens in logs.
- Use secure cookie or platform-appropriate token storage.
- Apply session expiry and revocation.
- Protect sensitive account changes with reauthentication.
- Prevent unauthorized privilege escalation.
- Require additional verification for sensitive actions where configured.

---

## 8. Audit Events

Record:
- Login success and failure.
- Logout.
- Password changes.
- Password recovery.
- Role changes.
- Permission changes.
- Account activation and suspension.
- Session revocation.
- MFA enrollment and recovery events.

---

## 9. UI Screens

- Login.
- Account activation.
- Forgot password.
- Reset password.
- Change password.
- Session management.
- User management.
- Role management.
- Permission management.
- Security activity history.

---

## 10. Acceptance Criteria

- Users can access only authorized functionality.
- Backend authorization works independently of frontend visibility.
- Suspended users cannot start new sessions.
- Revoked sessions cannot continue accessing protected endpoints.
- Security events are auditable.
- Passwords and tokens are handled securely.
