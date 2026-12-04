# Student Counselling and Wellbeing Architecture (WEL-ARCH-001)

**File:** `docs/student-counselling-and-wellbeing/architecture/01-architecture-and-module-boundaries.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** WEL-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, privacy boundaries, and integration contracts for the Student Counselling, Guidance, Mentoring, and Wellbeing Support Management module (`student-wellbeing`).

---

## 2. Wellbeing Module Architecture Diagram

```mermaid
flowchart TD
    A[Counsellors, Mentors & Student Self-Service UI] --> B[NestJS Wellbeing REST APIs /api/v1/wellbeing/]
    B --> C[Central Identity & Record-Level RBAC]
    C --> D[Student Wellbeing Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Encrypted Session Ledger]
    D --> F[Private S3 Storage - Restricted Confidential Docs]
    D --> G[Discreet Appointment & Mentoring Scheduler]
    D --> H[Transactional Outbox - Wellbeing Domain Events]
    H --> I[Central Communication & Safeguarding Referral Services]
```

---

## 3. Core Architecture Rules

1. **Non-Clinical Administrative Scope:** Student Wellbeing is an administrative support platform. It strictly prohibits automated clinical diagnoses, psychiatric risk scoring, or prescription recommendations.
2. **Confidential Note Isolation:** Session notes and confidential support records are isolated from general student profiles, attendance dashboards, or teacher workspaces.
3. **Neutral Notifications:** All automated push/SMS notifications use neutral wording (`You have a school support appointment`) with zero session details in lock-screen previews.
