# Database Migration Strategy

**File:** `docs/database/DATABASE-MIGRATION-STRATEGY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Zero-Downtime Migration Pattern

For non-breaking schema additions:
1. Add new table/column in Prisma schema (`npx prisma migrate dev`).
2. Deploy backend service compatible with both schema versions.
3. Apply migration to staging and production databases.

For breaking schema alterations (Expand-and-Contract):
1. **Expand:** Add new column alongside old column.
2. **Backfill:** Populate new column via background job.
3. **Contract:** Deprecate and safely remove old column in subsequent release after audit validation.
