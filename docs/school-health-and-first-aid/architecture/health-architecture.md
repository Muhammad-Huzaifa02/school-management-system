# School Health Management Architecture and Module Boundaries (HLT-ARCH-001)

**File:** `docs/school-health-and-first-aid/architecture/health-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** HLT-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, security boundaries, and integration contracts for the School Health and First Aid Management module.

---

## 2. Health Architecture Diagram

```mermaid
flowchart TD
    A[Authorized Health Staff / Medical Room UI] --> B[NestJS Health REST APIs /api/v1/health/]
    B --> C[Central Identity & Highly Restricted RBAC]
    C --> D[School Health Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Encrypted Storage]
    D --> F[Private S3 Storage - Restricted Health Docs]
    D --> G[Emergency Contact & Guardian Relationship Service]
    D --> H[Transactional Outbox - Health Events]
    H --> I[Central Communication Service - Privacy Alerts]
```

---

## 3. Core Architecture Rules

1. **Non-Clinical Boundary:** School Health is an administrative tracking module. It does not provide medical diagnoses, prescribe drugs, or generate automated medical risk scores.
2. **Highly Restricted Access:** Health profiles and incident records use narrow, role-scoped backend RBAC with strict audit logging.
3. **Emergency Priority:** Emergency contact access functions rapidly without blocking on lengthy digital forms.
