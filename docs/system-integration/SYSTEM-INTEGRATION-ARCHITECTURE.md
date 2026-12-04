# System Integration Architecture

**File:** `docs/system-integration/SYSTEM-INTEGRATION-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification  

---

## 1. Purpose

Establish a centralized architecture enabling all school modules to exchange information and coordinate operations without duplicating authoritative records.

---

## 2. Integration Architecture Diagram

```mermaid
flowchart TD
    A[Flutter Clients Web / Mobile / Desktop] --> B[NestJS REST & WebSocket API Gateway]
    B --> C[Central Authentication & RBAC Engine]
    C --> D[Modular Monolith Application Modules]
    D --> E[Prisma ORM & PostgreSQL DB]
    D --> F[Transactional Outbox Table]
    F --> G[Outbox Event Dispatcher]
    G --> H[Redis / BullMQ Queue Workers]
    H --> I[Event Consumers & Idempotency Store]
    H --> J[Third-Party Integration Adapters]
    J --> K[WhatsApp / Email / SMS / Payments / S3]
```

---

## 3. Core Principles

1. **Modular Monolith Baseline:** Single deployment unit with strict module boundaries.
2. **Transactional Outbox:** State changes and domain event records commit in the same database transaction.
3. **Idempotent Consumers:** All event processing assumes at-least-once delivery and tracks idempotency keys.
4. **Provider Adapters:** External APIs are isolated behind provider-agnostic interfaces.
