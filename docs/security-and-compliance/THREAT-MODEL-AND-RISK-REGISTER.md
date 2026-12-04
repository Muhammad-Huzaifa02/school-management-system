# Threat Modeling and Risk Register

**File:** `docs/security-and-compliance/THREAT-MODEL-AND-RISK-REGISTER.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. STRIDE Threat Model Summary

- **Spoofing:** Mitigated via JWT token rotation & bcrypt/Argon2id hashing.
- **Tampering:** Mitigated via Prisma ORM, outbox events, and immutable audit logs.
- **Repudiation:** Mitigated via strict actor logging.
- **Information Disclosure:** Mitigated via backend RBAC, IDOR scope checks, TLS 1.3.
- **Denial of Service:** Mitigated via rate-limiting and BullMQ background queue processing.
- **Elevation of Privilege:** Mitigated via server-side permission checks.
