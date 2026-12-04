# AI Architecture and System Design

**File:** `docs/ai/AI-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification  

---

## 1. Purpose

Define the architecture for integrating AI into the school management platform without weakening security, data integrity, role permissions, institutional authority, or human oversight.

---

## 2. High-Level Architecture Diagram

```mermaid
flowchart TD
    A[Flutter App Liquid Glass UI] --> B[NestJS API Gateway]
    B --> C[Authentication + RBAC Engine]
    C --> D[AI Gateway / Assistant API]
    D --> E[Intent Router & Context Builder]
    E --> F[Policy & Guardrails Engine]
    F --> G[Agent Coordinator & Tool Registry]
    G --> H[Read / Draft / Action Tools]
    H --> I[NestJS Module Services & Prisma DB]
    G --> J[Human Approval Workflow]
```

---

## 3. Core Architectural Rules

1. **AI is an Assistance Layer:** AI is not an authority layer. The NestJS backend remains the source of truth.
2. **Inherited RBAC:** AI inherits the authenticated user's permissions and scope. AI cannot grant permissions.
3. **No Direct DB Access:** AI providers must not receive database credentials or execute raw SQL.
4. **Governed AI Gateway:** All AI requests pass through a centralized NestJS AI module.
5. **Action Proposals:** AI actions produce preview proposals requiring explicit human confirmation.
