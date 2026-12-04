# Data Classification and Handling Policy

**File:** `docs/security-and-compliance/DATA-CLASSIFICATION-AND-HANDLING.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Four-Tier Classification Matrix

| Level | Classification | Examples | Handling Rules |
| :--- | :--- | :--- | :--- |
| **Level 1** | Public | School announcements, calendar | Publicly readable |
| **Level 2** | Internal | School policies, class syllabi | Requires valid user login |
| **Level 3** | Confidential | Student profiles, attendance, fee challans | Requires explicit RBAC permission |
| **Level 4** | Highly Restricted | Passwords, payroll, exam papers, DB secrets | Encrypted, audited, step-up auth required |
