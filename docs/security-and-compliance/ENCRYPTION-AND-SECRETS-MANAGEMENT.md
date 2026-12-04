# Encryption and Secrets Management

**File:** `docs/security-and-compliance/ENCRYPTION-AND-SECRETS-MANAGEMENT.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Standards

- **In Transit:** TLS 1.3 enforced for HTTPS and WebSocket (`wss://`) traffic.
- **At Rest:** PostgreSQL disk encryption, private S3 object-storage encryption.
- **Secrets:** Environment variables managed via secret managers (never committed to repository).
