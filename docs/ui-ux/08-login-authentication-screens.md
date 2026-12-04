# 08 — Login, Authentication and Account Security Screens

**File:** `docs/ui-ux/08-login-authentication-screens.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** UI/UX Specification Baseline  

---

## 1. Purpose

Provide a secure, accessible and professional authentication experience.

---

## 2. Login Screen UI

Elements:
- School logo & "Govt. Central Model School, Lahore".
- Frosted glass login container (`LiquidGlassContainer`).
- Identifier input (Username / Email / CNIC).
- Password field with show/hide toggle.
- "Forgot Password?" link.
- "Sign In" primary action button.

---

## 3. Required Authentication Screens

1. Login Screen.
2. Forgot Password.
3. Password Recovery Confirmation.
4. Reset Password.
5. Account Activation / First-Time Login.
6. Multi-Factor Authentication (MFA) Verification.
7. Session Expired Overlay.
8. Access Denied (403) Screen.
9. Account Suspended Notice.

---

## 4. States & Security

- **Submitting:** Show progress spinner and disable double submission.
- **Invalid Credentials:** Show safe generic error ("Invalid username or password").
- **Tokens:** Store tokens in secure platform storage (never in plaintext shared preferences).

---

## 5. Acceptance Criteria

- Authentication screens function cleanly on Web, Windows, Android, and iOS.
- Error messages do not leak user existence details during password recovery.
- Liquid Glass styling follows global design tokens.
