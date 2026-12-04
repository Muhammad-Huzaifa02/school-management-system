# Inter-Module Communication Standards

**File:** `docs/system-integration/INTER-MODULE-COMMUNICATION-STANDARDS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Internal Communication Patterns

- **Synchronous Queries/Commands:** Injected NestJS module domain services (`StudentModuleService`, `FinanceModuleService`).
- **Asynchronous Business Events:** Domain events published to the Transactional Outbox.
- **Scheduled & Heavy Work:** BullMQ job queues.
- **Live Client Refresh:** Authenticated WebSockets.
