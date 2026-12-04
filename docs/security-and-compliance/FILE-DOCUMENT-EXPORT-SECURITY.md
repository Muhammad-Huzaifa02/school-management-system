# File, Document and Export Security

**File:** `docs/security-and-compliance/FILE-DOCUMENT-EXPORT-SECURITY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Document & File Handling Rules

- Files are stored in private S3 buckets.
- Uploads undergo MIME validation and malware scanning.
- Downloads use 15-minute expiring signed URLs.
- Bulk data exports run asynchronously and trigger audit events.
