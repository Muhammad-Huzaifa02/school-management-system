# Audit Logging and Security Monitoring

**File:** `docs/security-and-compliance/AUDIT-LOGGING-AND-SECURITY-MONITORING.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Audit Principles

- All state-mutating requests (POST, PUT, PATCH, DELETE) and sensitive data exports generate an immutable record in `audit_logs`.
- Records store actor UID, role, action, entity type, entity ID, client IP, timestamp, and payload diffs.
- Audit history is append-only and protected against deletion.
