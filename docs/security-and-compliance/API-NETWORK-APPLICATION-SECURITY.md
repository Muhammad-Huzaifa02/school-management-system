# API, Network and Application Security

**File:** `docs/security-and-compliance/API-NETWORK-APPLICATION-SECURITY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Application Controls

- **Injection Prevention:** Prisma parameterized queries prevent SQL injection. Output sanitization prevents XSS.
- **Mass Assignment Defense:** NestJS DTO validation using `class-validator` with `whitelist: true` and `forbidNonWhitelisted: true`.
- **CORS:** Restricted strictly to approved frontend application origin URLs.
