# Secrets and Configuration Management

**File:** `docs/devops/SECRETS-AND-CONFIGURATION-MANAGEMENT.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Secrets Management Policy

- Production secrets stored in cloud secret manager.
- Injected into Docker containers at startup via environment variables.
- Plaintext secrets in source code or `.env` commits are strictly prohibited.
