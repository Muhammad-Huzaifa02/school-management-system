# File Upload and Validation Management

**File:** `docs/document-management/FILE-UPLOAD-AND-VALIDATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. File Intake & Security Validation

- **Allowlist Formats:** PDF, JPEG, PNG, WebP, DOCX, XLSX, CSV. Executable files (`.exe`, `.bat`, `.sh`) are strictly prohibited.
- **Content Inspection:** Validates actual file signature magic bytes (never trusting file extensions alone).
- **Malware Scanning:** Uploaded files undergo automated virus/malware inspection before status transitions to `AVAILABLE`.
