# Staff Rewards and Employee Engagement Architecture (RWD-ARCH-001)

**File:** `docs/school-staff-rewards-and-employee-engagement/architecture/01-rewards-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** RWD-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the Staff Rewards, Recognition, Awards, and Employee Engagement System (`StaffRewardsModule`).

---

## 2. Rewards Architecture Diagram

```mermaid
flowchart TD
    A[Employee Portal & Recognition Coordinator UI] --> B[NestJS Rewards REST APIs /api/v1/rewards/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Staff Rewards & Engagement Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Recognition Ledger]
    D --> F[Private S3 Storage - Certificates & Nomination Evidence]
    D --> G[Survey Privacy & Nomination Evaluation Engine]
    D --> H[Transactional Outbox - Rewards Domain Events]
    H --> I[Finance Budgeting & Payroll Compensation Integration Services]
```

---

## 3. Core Architecture Rules

1. **Finance & Payroll Execution Ownership:** Staff Rewards manages nominations, evaluation reviews, and award references; Finance and Payroll control all cash disbursements, bonus calculations, and accounting entries.
2. **Confidential Survey Isolation:** Survey feedback (anonymous or identified) uses small-group suppression rules and strict access boundaries, keeping individual survey answers out of performance appraisal records.
3. **No Autonomous AI Awarding:** AI tools format announcements and summarize feedback; AI is strictly prohibited from picking award winners, ranking staff, or deciding financial incentives.
