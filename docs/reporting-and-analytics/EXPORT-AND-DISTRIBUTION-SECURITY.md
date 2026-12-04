# Export, PDF, Excel and Data Distribution Security

**File:** `docs/reporting-and-analytics/EXPORT-AND-DISTRIBUTION-SECURITY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Secure Export Controls

- **Separate Permissions:** `reports.view` is separate from `reports.export.pdf` or `reports.export.excel`.
- **Async Execution:** Exports run asynchronously via BullMQ and output to private S3 buckets.
- **Expiring Links:** Download links expire in 15 minutes.
- **CSV Injection Defense:** Cell values starting with `=`, `+`, `-`, `@` are safely sanitized.
- **Audit Logging:** Every report export event is recorded in `audit_logs`.
