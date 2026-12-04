# Environment Management

**File:** `docs/devops/ENVIRONMENT-MANAGEMENT.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Environment Isolation Matrix

- **Development (`dev.example.edu`):** Local Docker Compose, synthetic test data, debug logging.
- **Staging (`staging.example.edu`):** Production-like infrastructure, separate PostgreSQL/Redis, sandbox provider credentials.
- **Production (`app.example.edu` / `api.example.edu`):** Production PostgreSQL with automated backups, production SSL/TLS, managed secrets, production monitoring.
