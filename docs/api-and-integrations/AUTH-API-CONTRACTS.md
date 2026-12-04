# Authentication, Sessions and Authorization Contracts

**File:** `docs/api-and-integrations/AUTH-API-CONTRACTS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Authentication Endpoints

| Method | Endpoint | Purpose |
| :--- | :--- | :--- |
| **POST** | `/api/v1/auth/login` | Authenticate user & issue tokens |
| **POST** | `/api/v1/auth/refresh` | Renew session via refresh token |
| **POST** | `/api/v1/auth/logout` | Revoke current session |
| **POST** | `/api/v1/auth/logout-all` | Revoke all active sessions for user |
| **GET** | `/api/v1/auth/me` | Retrieve authenticated identity profile |
| **GET** | `/api/v1/auth/permissions` | Retrieve effective user permissions |
| **POST** | `/api/v1/auth/password/forgot` | Start password recovery |
| **POST** | `/api/v1/auth/password/reset` | Complete password recovery |
| **POST** | `/api/v1/auth/password/change` | Change password for active user |

---

## 2. Token & Session Rules

- Short-lived JWT access tokens (15 mins lifetime).
- Rotating refresh tokens stored securely on server as token hashes.
- Refresh-token reuse detection automatically revokes affected session family.
- Step-up reauthentication required for sensitive actions (salary changes, exam publication, fee discount approvals).
