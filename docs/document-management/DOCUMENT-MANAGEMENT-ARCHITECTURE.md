# Document Management Architecture

**File:** `docs/document-management/DOCUMENT-MANAGEMENT-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification  

---

## 1. Purpose

Create a centralized document management service that handles all institutional files independently of individual school modules.

---

## 2. High-Level Architecture Diagram

```mermaid
flowchart TD
    A[Flutter App Upload / Preview UI] --> B[NestJS API Gateway]
    B --> C[Authentication & RBAC Check]
    C --> D[Document Management Module]
    D --> E[Upload Validation & Malware Scanner]
    E --> F[Private S3 Object Storage - Bytes]
    D --> G[PostgreSQL Prisma - Metadata & Versions]
    D --> H[Background Job Queue - OCR & Retention]
```

---

## 3. Core Architectural Rules

1. **Centralized Service:** All school modules use the central NestJS document module. Modules do not construct separate upload paths.
2. **Private Storage by Default:** File bytes live in private S3 buckets. Downloads and previews use 15-minute expiring signed URLs.
3. **Metadata & File Byte Separation:** PostgreSQL stores document metadata, UUID references, versions, and access policies; S3 stores object bytes.
4. **Backend RBAC Enforcement:** Document access is validated against user roles and resource scope at every preview or download request.
