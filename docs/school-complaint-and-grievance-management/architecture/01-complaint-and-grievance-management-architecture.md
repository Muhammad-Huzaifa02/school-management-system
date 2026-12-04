# Complaint and Grievance Management Architecture (CGM-ARCH-001)

**File:** `docs/school-complaint-and-grievance-management/architecture/01-complaint-and-grievance-management-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** CGM-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Establish a centralized, confidential, and auditable Complaint, Grievance, Feedback, and Case Management module for Govt. Central Model School, Lahore.

---

## 2. Complaint Module Architecture Diagram

```mermaid
flowchart TD
    A[Complainant Portal & Case Handler UI] --> B[NestJS Complaints REST APIs /api/v1/complaints/]
    B --> C[Central Identity & Case-Level RBAC]
    C --> D[Complaint & Case Management Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Conflict-of-Interest & Reassignment Engine]
    D --> G[Private S3 Storage - Confidential Evidence]
    D --> H[Transactional Outbox - Case Domain Events]
    H --> I[Central Communication & Safeguarding Referral Services]
```

---

## 3. Core Architecture Rules

1. **Conflict-of-Interest Isolation:** A complaint can never be assigned to or controlled by an individual who is the subject of that grievance. Independent reassignment is enforced.
2. **Case-Level Access Control:** Case files, evidence attachments, and investigation notes use granular case-level permissions.
3. **Non-Overwriting Resolution Ledger:** Decisions, appeals, and post-investigation corrections write new immutable history records.
