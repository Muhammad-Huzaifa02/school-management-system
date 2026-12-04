# Database Security and Data Protection

**File:** `docs/database/DATABASE-SECURITY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Access Control & Least Privilege

- Database credentials must be environment-restricted via managed secrets.
- Flutter clients communicate exclusively via backend REST endpoints and never hold database credentials.
- Application DB user holds `SELECT`, `INSERT`, `UPDATE` permissions on operational tables and no `DROP` / `TRUNCATE` rights.

---

## 2. Encryption & Secret Storage

- **Data in Transit:** TLS 1.3 encrypted PostgreSQL connections (`sslmode=require`).
- **Passwords:** Hashed with Argon2id or bcrypt (cost factor 12). Plaintext passwords are strictly forbidden.
- **Sensitive Keys:** Stored files & export links signed with short-lived HMAC tokens.
