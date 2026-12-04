# Document Metadata and Search

**File:** `docs/document-management/DOCUMENT-METADATA-AND-SEARCH.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Metadata Schema & Indexing

Metadata indexed in PostgreSQL: `id`, `referenceNumber`, `displayName`, `category`, `confidentialityLevel`, `ownerUserId`, `checksum`, `fileSizeBytes`, `status`.

Search results are filtered server-side by authenticated user RBAC and resource scope before returning metadata.
