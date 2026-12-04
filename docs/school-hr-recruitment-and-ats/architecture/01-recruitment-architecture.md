# Recruitment and Applicant Tracking System Architecture (ATS-ARCH-001)

**File:** `docs/school-hr-recruitment-and-ats/architecture/01-recruitment-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** ATS-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the School HR Recruitment and Applicant Tracking System (`school-hr-recruitment`).

---

## 2. ATS Architecture Diagram

```mermaid
flowchart TD
    A[Candidate Portal & HR Recruitment Workspace] --> B[NestJS Recruitment REST APIs /api/v1/recruitment/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Recruitment & ATS Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Candidate Schema]
    D --> F[Private S3 Storage - CVs & Transcripts]
    D --> G[Interview Scheduling & Panel Evaluation Engine]
    D --> H[Transactional Outbox - Recruitment Domain Events]
    H --> I[HR Employee Creation & Finance Budgeting Services]
```

---

## 3. Core Architecture Boundaries

1. **Pre-Hiring vs Post-Hiring Isolation:** Recruitment owns candidate profiles, applications, interview scorecards, and offer acceptances. Official employee master creation occurs in HR Management only after an explicit, idempotent onboarding handover.
2. **Finance Budget Confirmation:** Vacancy publishing and offer generation require Finance budget validation before authorization.
3. **No Automatic AI Hiring:** AI tools parse CV text and format summaries; candidate rejection, shortlisting, and selection remain 100% human-controlled.
