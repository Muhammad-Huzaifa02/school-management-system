# Communication and Public Relations Architecture (CPR-ARCH-001)

**File:** `docs/school-communication-and-public-relations/architecture/01-communication-and-public-relations-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** CPR-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Establish a centralized Communication and Public Relations Management module for planning, reviewing, approving, and auditing internal and external school communications.

---

## 2. Architecture Diagram

```mermaid
flowchart TD
    A[Communication Officer & Staff Workspaces] --> B[NestJS Communications REST APIs /api/v1/communications/]
    B --> C[Central Identity & RBAC Authorization]
    C --> D[Communication & PR Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database]
    D --> F[Audience Segmentation & Recipient Engine]
    D --> G[Editorial Approval Workflow Engine]
    D --> H[Transactional Outbox - Communication Events]
    H --> I[Central Notification Delivery Module]
    H --> J[Public Website CMS Module]
```

---

## 3. Core Architecture Boundaries

1. **Planning vs Delivery Isolation:** Communication & PR owns message content, campaigns, editorial approvals, and audience definitions. Central Notification (Batch 10) owns actual delivery across channels (Email, SMS, WhatsApp, Push).
2. **Public vs Internal Separation:** Public press releases and website news route through CMS contracts; internal circulars and parent notices stay within authenticated portal endpoints.
