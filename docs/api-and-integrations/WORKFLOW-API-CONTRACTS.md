# Approval and Workflow API Contracts

**File:** `docs/api-and-integrations/WORKFLOW-API-CONTRACTS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Approval Endpoints

- `POST /api/v1/approvals/requests` — Submit approval request
- `GET /api/v1/approvals/inbox` — View pending approvals for active user
- `POST /api/v1/approvals/requests/{id}/approve` — Approve request
- `POST /api/v1/approvals/requests/{id}/reject` — Reject request with reason
- `POST /api/v1/approvals/requests/{id}/return` — Return for revision

---

## 2. Workflow Rules

- Self-approval prohibited (`SELF_APPROVAL_PROHIBITED`).
- Re-evaluates target entity version (`expectedVersion`).
- Decision actions are idempotent and write to immutable audit logs.
