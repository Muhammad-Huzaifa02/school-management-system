# Communication Architecture and System Design

**File:** `docs/communication/COMMUNICATION-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification  

---

## 1. Purpose

Define a centralized communication architecture allowing all school modules to send notifications through approved communication channels.

---

## 2. Communication Architecture Diagram

```mermaid
flowchart TD
    A[School Business Modules] -->|Domain Events| B[Central Communication Service]
    B --> C[Recipient Resolver & Preference Validation]
    C --> D[Template Engine]
    D --> E[Redis / BullMQ Dispatch Queues]
    E --> F1[WhatsApp Business Cloud API Adapter]
    E --> F2[Email SMTP / Transactional Adapter]
    E --> F3[Pakistani SMS Gateway Adapter]
    E --> F4[FCM Push Notification Adapter]
    F1 & F2 & F3 & F4 --> G[Webhook Status & Audit Store]
    G --> H[In-App Notification Center]
```

---

## 3. Core Architecture Rules

1. **Centralized Communication Module:** Modules emit domain events (`student.absence.recorded`, `fee.challan.generated`). They NEVER invoke external provider APIs directly.
2. **Provider Adapters:** All external providers (WhatsApp, Email, SMS, FCM) are encapsulated behind server-side NestJS adapters.
3. **Queue Infrastructure:** Message dispatches execute asynchronously via Redis and BullMQ queues with retry backoff and dead-letter queue management.
4. **Server-Side Credentials:** All API keys and access tokens remain in server-side secret management.
