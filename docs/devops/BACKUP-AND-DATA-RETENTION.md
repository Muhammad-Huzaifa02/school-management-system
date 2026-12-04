# Backup and Data Retention Policy

**File:** `docs/devops/BACKUP-AND-DATA-RETENTION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Automated Encrypted Backups

- Daily automated PostgreSQL snapshots + point-in-time recovery logs.
- Backups encrypted at rest (AES-256) and replicated off-site.
- Retained for 30 days (daily) and 12 months (monthly).
