# Prisma Architecture, Migrations, Seed Data and Testing

**File:** `docs/database/PRISMA-IMPLEMENTATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Prisma Directory Blueprint

```
backend/
└── prisma/
    ├── schema.prisma       # Master Prisma schema definitions
    ├── seed.ts             # Idempotent seed script for system defaults
    └── migrations/         # Version-controlled migration SQL files
```

---

## 2. Seed Data Policy (`seed.ts`)

### Included in Seed:
- System permissions (e.g. `students.read`, `finance.record_payment`).
- Core system role definitions (`OWNER`, `PRINCIPAL`, `TEACHER`, `ACCOUNTANT`, etc.).
- Default school configuration settings for Govt. Central Model School, Lahore.
- Status enum references.

### Strictly Excluded from Seed:
- Real student, guardian, or staff personal data.
- Invented production financial ledger postings or actual fee amounts.

---

## 3. Migration Execution Protocol

1. Developers modify `backend/prisma/schema.prisma`.
2. Generate migration SQL: `npx prisma migrate dev --name <descriptive_change_name>`.
3. Verify generated SQL file under `prisma/migrations/`.
4. Test against local and staging test PostgreSQL databases before production deployment.
