# Centralized RBAC and Permission Enforcement

**File:** `docs/security-and-compliance/RBAC-SECURITY-ENFORCEMENT.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Core Rule

The NestJS backend is the single authoritative evaluation engine for access control. Hiding buttons in Flutter is a usability feature, NOT a security control.

---

## 2. Permission Identifier Format (`module.resource.action`)

Examples:
- `students.records.read`
- `finance.payments.record`
- `examinations.results.publish`
- `approvals.requests.approve`
- `audit.logs.read`

---

## 3. Evaluation Order

1. Authenticate identity JWT token.
2. Check account status (`ACTIVE`).
3. Check required permission code.
4. Evaluate resource-level scope & ownership.
5. Check separation of duties (e.g. self-approval check).
6. Verify approval workflow requirements.
