# Resource-Level Authorization and Data Isolation

**File:** `docs/security-and-compliance/RESOURCE-AUTHORIZATION-AND-DATA-ISOLATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Preventing Insecure Direct Object References (IDOR)

Possession of a UUID resource identifier NEVER implies authorization.

Every endpoint handler must evaluate:
- **Teacher:** Can only read/update students in assigned class/sections.
- **Parent/Guardian:** Can only view linked, verified ward records (`student_guardians`).
- **Student:** Can only access own student record.

---

## 2. Backend Query Isolation

All Prisma query calls must inject the actor's authorized scope parameters into the `where` filter rather than querying by ID alone.
