# Database and Infrastructure Security

**File:** `docs/security-and-compliance/DATABASE-INFRASTRUCTURE-SECURITY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. PostgreSQL & Infrastructure Controls

- PostgreSQL runs on a private internal virtual network.
- Application DB user restricted to `SELECT`, `INSERT`, `UPDATE` without `DROP` rights.
- Docker containers run with non-root user privileges.
