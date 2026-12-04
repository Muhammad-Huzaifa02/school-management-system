# LMS Architecture and Module Boundaries (LMS-ARCH-001)

**File:** `docs/learning-management-system/architecture/LMS-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** LMS-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture for the Learning Management System within the Autonomous AI-Powered School Management System.

---

## 2. High-Level LMS Architecture Diagram

```mermaid
flowchart TD
    A[Flutter App - Teacher & Student LMS] --> B[NestJS REST API Gateway /api/v1/lms/]
    B --> C[Central Authentication & RBAC Authorization]
    C --> D[LMS Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Private S3 Storage - Educational Media & Submissions]
    D --> G[Transactional Outbox - LMS Events]
    G --> H[Redis / BullMQ Queue Workers]
```

---

## 3. Core Architecture Rules

1. **Modular Monolith Boundaries:** Reuses existing Academic Management entities (Classes, Sections, Subjects) and Examination Management records without creating duplicate master structures.
2. **Teacher Ownership:** Teachers manage their assigned course workspaces, lesson plans, learning materials, homework, and formative assessments.
3. **Examination Isolation:** LMS classroom assessments remain distinct from official BISE examination records owned by Examination Management.
