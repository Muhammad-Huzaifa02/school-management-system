# Private Storage and Object Management

**File:** `docs/document-management/PRIVATE-STORAGE-AND-OBJECT-MANAGEMENT.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. S3 Private Object Storage Architecture

- Server-side provider-neutral storage adapter (`uploadObject`, `downloadObject`, `createPresignedDownload`).
- Opaque object key paths (e.g. `school-documents/students/{studentId}/{versionId}.pdf`). Object keys NEVER expose student names or CNICs.
- Public bucket access is disabled.
