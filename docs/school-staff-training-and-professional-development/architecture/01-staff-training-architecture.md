# Staff Training and Professional Development Architecture (TRN-ARCH-001)

**File:** `docs/school-staff-training-and-professional-development/architecture/01-staff-training-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** TRN-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the Staff Training and Professional Development Management System (`StaffTrainingModule`).

---

## 2. Staff Training Architecture Diagram

```mermaid
flowchart TD
    A[Employee Learning Portal & Training Coordinator UI] --> B[NestJS Training REST APIs /api/v1/training/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Staff Training & Professional Development Services]
    D --> E[Prisma ORM & PostgreSQL Database - Learning Ledger]
    D --> F[Private S3 Storage - Certificates & Course Resources]
    D --> G[Competency Assessment & Course Scheduling Engine]
    D --> H[Transactional Outbox - Training Domain Events]
    H --> I[HR Management & Finance Budgeting Services]
```

---

## 3. Core Architecture Rules

1. **Separation of Learning & Performance Appraisal:** Training completion and certification records are owned by Staff Training; performance appraisals remain under Staff Performance Management.
2. **Verified Qualifications Ledger:** Certificates and licenses require explicit verification before updating an employee's verified qualifications inventory.
3. **No Autonomous Competency or Promotion Decisions:** AI tools assist with learning recommendations and content summaries; AI is strictly prohibited from evaluating employee competence or authorizing promotions.
