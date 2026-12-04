# Database Naming Conventions and Common Data Standards

**File:** `docs/database/DATABASE-NAMING-STANDARDS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Naming Conventions

### Table Names
- Plural, `snake_case` (e.g. `students`, `fee_challans`, `staff_members`, `attendance_records`).

### Column Names
- Lowercase, `snake_case` (e.g. `student_id`, `admission_number`, `created_at`).
- Foreign keys: `<referenced_entity>_id` (e.g. `class_id`, `created_by_user_id`).

### Common Audit Columns
- `id` (UUID, Primary Key)
- `created_at` (`TIMESTAMPTZ`, default `now()`)
- `updated_at` (`TIMESTAMPTZ`, auto-update)
- `created_by_user_id` (UUID, nullable foreign key to `users.id`)
- `deleted_at` (`TIMESTAMPTZ`, nullable for soft deletion where applicable)

---

## 2. Standard Data Types

| Purpose | PostgreSQL Type | Prisma Type | Example |
| :--- | :--- | :--- | :--- |
| Primary Key | `UUID` | `String @id @default(uuid()) @db.Uuid` | `550e8400-e29b-41d4-a716-446655440000` |
| Foreign Key | `UUID` | `String @db.Uuid` | `550e8400-e29b-41d4-a716-446655440000` |
| Money / Currency | `NUMERIC(14, 2)` | `Decimal @db.Decimal(14, 2)` | `45000.00` |
| Event Timestamp | `TIMESTAMPTZ` | `DateTime @db.Timestamptz(6)` | `2025-03-30 09:30:00+00` |
| Calendar Date | `DATE` | `DateTime @db.Date` | `2025-04-01` |
| Short String | `VARCHAR(N)` | `String @db.VarChar(N)` | `Admission No` |
| Long Text | `TEXT` | `String @db.Text` | Remarks / Descriptions |
| Status Enum | `VARCHAR(50)` / Enum | `Enum` | `ACTIVE`, `PENDING`, `APPROVED` |
| Flexible Metadata | `JSONB` | `Json` | Integration payload snapshots |

---

## 3. Strict Prohibitions

1. **NO Floating Point Money:** Never use `FLOAT` or `DOUBLE PRECISION` for money calculations.
2. **NO Plaintext Secrets:** Passwords must use Argon2id/bcrypt hashes; API keys & refresh tokens must be hashed or encrypted.
3. **NO Plaintext Blob Storage:** Large file contents belong in private S3 object storage, with metadata keys stored in `stored_files`.
