# API Architecture and Communication Standards

**File:** `docs/api-and-integrations/API-ARCHITECTURE.md`  
**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification — validation required  

---

## 1. Purpose

Define the communication architecture connecting Flutter clients, the NestJS backend, PostgreSQL, Redis, background workers, real-time services and external providers.

---

## 2. Architecture Principles

1. Use a modular monolith for the initial release.
2. Keep business logic inside backend application and domain services.
3. Flutter clients must never connect directly to PostgreSQL or Redis.
4. All protected operations must pass through centralized authentication and authorization.
5. Modules communicate through defined application interfaces and domain events.
6. External providers must be accessed through dedicated integration adapters.
7. APIs must be documented, versioned, validated and tested.
8. Sensitive operations must be auditable.
9. Long-running tasks must use background jobs rather than blocking HTTP requests.
10. Real-time messages must not replace persistent database records.

---

## 3. Logical Communication Architecture

```mermaid
flowchart TD
    A[Flutter Web / Android / iOS / Windows] --> B[API Gateway / NestJS]
    A --> C[WebSocket Gateway]
    B --> D[Authentication and RBAC]
    B --> E[Application Modules]
    E --> F[Domain Services]
    F --> G[Prisma]
    G --> H[(PostgreSQL)]
    E --> I[Domain Event Bus]
    I --> J[Redis / BullMQ]
    J --> K[Background Workers]
    K --> L[External Provider Adapters]
    L --> M[WhatsApp / Email / FCM / Maps / AI]
    C --> N[Authorized Real-Time Events]
```

---

## 4. Backend Module Boundaries

The NestJS application contains independently organized modules:
- Identity and Access
- School Configuration
- Students and Admissions
- Staff and HR
- Attendance
- Academics and Timetable
- Examinations and Results
- Finance and Fees
- Payroll
- Library
- Transport
- Approvals and Workflows
- Notifications
- Documents
- Reporting and Analytics
- AI Assistant
- Audit and System Operations
- Integrations

Each module owns its application services, validation schemas, controllers, domain logic and persistence access.

---

## 5. Communication Patterns

| Communication | Required Pattern |
| :--- | :--- |
| **Flutter to backend** | HTTPS REST |
| **Live updates** | Secure WebSocket (`wss://`) |
| **Backend to database** | Prisma ORM |
| **Module-to-module** | Application services and domain events |
| **Background processing** | BullMQ queues |
| **External APIs** | Provider adapters |
| **File storage** | Private object-storage adapter |
| **AI services** | Governed AI provider adapter |

---

## 6. API Base Address

- **Development example:** `http://localhost:3000/api/v1`
- **Production example:** `https://api.<approved-school-domain>/api/v1`

The production domain must be confirmed by the institution.

---

## 7. Security & Governance Requirements

- HTTPS in production.
- Strict request DTO validation.
- Centralized server-side permission checks.
- Rate limiting and abuse protection.
- Secure session and refresh-token handling.
- Request correlation IDs.
- Audit records for sensitive actions.
- Secrets stored outside source code.
- No sensitive information in ordinary application logs.
- CORS restricted to approved application origins.
- WebSocket authentication and per-channel authorization.
