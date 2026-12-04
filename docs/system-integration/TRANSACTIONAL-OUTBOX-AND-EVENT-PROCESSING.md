# Transactional Outbox and Event Processing

**File:** `docs/system-integration/TRANSACTIONAL-OUTBOX-AND-EVENT-PROCESSING.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Transactional Outbox Workflow

```mermaid
flowchart LR
    A[Business Command] --> B[Prisma Transaction]
    B --> C[Update Authoritative Entity]
    B --> D[Insert Outbox Event Record]
    C & D --> E[Commit Transaction]
    E --> F[Outbox Dispatcher Poller]
    F --> G[Publish to BullMQ / Event Bus]
    G --> H[Mark Outbox Event Published]
```

Guarantees atomic event creation alongside business state updates, preventing lost events if message brokers fail during database commits.
