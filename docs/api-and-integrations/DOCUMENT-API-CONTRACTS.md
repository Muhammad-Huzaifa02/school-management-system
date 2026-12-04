# File Upload, Download and Document API Contracts

**File:** `docs/api-and-integrations/DOCUMENT-API-CONTRACTS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Document Upload & Download Flow

1. **Upload Session:** `POST /api/v1/documents/upload-sessions` (returns short-lived S3 upload URL).
2. **Complete Upload:** `POST /api/v1/documents/{id}/complete-upload` (triggers malware scan & metadata save).
3. **Secure Download:** `POST /api/v1/documents/{id}/download-link` (evaluates RBAC & returns 15-minute signed S3 URL).

---

## 2. Storage Security

Files are stored in private S3 buckets and accessed exclusively via short-lived signed URLs. Raw file bytes are never stored in PostgreSQL.
