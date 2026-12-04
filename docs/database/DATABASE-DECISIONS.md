# Database Architecture Decisions (ADRs)

**File:** `docs/database/DATABASE-DECISIONS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Approved ADR Record  

---

## ADR-DB-001: PostgreSQL 16+ as Primary Database
- **Decision:** Adopt PostgreSQL 16+ as the single authoritative relational store for the school management system.
- **Rationale:** Superior transactional guarantees, strong foreign key constraint enforcement, JSONB support for integration payloads, and native UUID indexing.

## ADR-DB-002: Prisma ORM for Schema & Migrations
- **Decision:** Use Prisma ORM with version-controlled SQL migration scripts (`prisma/migrations/`).
- **Rationale:** Strongly typed client generation for NestJS TypeScript, declarative schema modeling, and safe migrations.

## ADR-DB-003: UUID Primary Keys & Immutable Financial Ledgers
- **Decision:** All primary keys shall use UUIDv4 identifiers. Financial postings are recorded in immutable ledger lines (`financial_transaction_lines`) using exact `NUMERIC(14, 2)` precision in Pakistani Rupees (PKR).

## ADR-DB-004: Transactional Outbox Pattern for Asynchronous Events
- **Decision:** Use an `outbox_events` table inside PostgreSQL to guarantee atomic event persistence alongside database state mutations before dispatches to Redis/BullMQ queues.
