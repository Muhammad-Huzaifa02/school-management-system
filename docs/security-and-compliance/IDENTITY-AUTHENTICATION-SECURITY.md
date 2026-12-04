# Identity and Authentication Security

**File:** `docs/security-and-compliance/IDENTITY-AUTHENTICATION-SECURITY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Password Hashing & Account Security

- **Password Hashing:** Argon2id (or bcrypt cost factor 12). Plaintext passwords are strictly forbidden.
- **Generic Responses:** Login/recovery endpoints return non-enumerating error messages ("Invalid credentials").
- **Rate Limiting:** IP and account throttling to mitigate brute-force attempts.

---

## 2. Session Management & Token Rotation

- **Access Tokens:** Short-lived JWTs (15 minutes).
- **Refresh Tokens:** Server-side token hashes with automatic rotation. Refresh-token reuse triggers immediate revocation of session family.
- **Step-Up Authentication:** Re-prompt for password/MFA on sensitive actions (salary edits, result publication, high-value expense approvals).
