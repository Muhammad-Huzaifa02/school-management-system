# Document Approval, Review and Signature Workflows

**File:** `docs/document-management/DOCUMENT-APPROVAL-AND-SIGNATURE-WORKFLOWS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Document Approval & Signature Integration

- Reuses central workflow engine (`approval_requests`, `approval_decisions`).
- Approved document versions become immutable upon sign-off. Internal signature records store approver ID, timestamp, and document hash.
