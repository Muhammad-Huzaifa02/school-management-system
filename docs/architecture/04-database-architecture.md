# Database Architecture

**File:** `docs/architecture/04-database-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define database design principles, ownership, relationships, integrity, migrations and data protection.

---

## 2. Technology

- PostgreSQL 16 or a compatible supported release.
- Prisma ORM.
- Version-controlled database migrations.

Validate the selected database version against the supported Prisma and deployment versions before implementation.

---

## 3. Database Principles

1. Relational data integrity.
2. Explicit foreign-key relationships.
3. Consistent naming conventions.
4. Controlled migrations.
5. Transactional business operations.
6. Indexed query patterns.
7. Auditable protected records.
8. Data minimization.
9. Secure backups.
10. Documented data ownership.

---

## 4. Database Domains

Organize the schema around business domains:
- Identity and access.
- School configuration.
- Students and guardians.
- Admissions and enrollment.
- Staff and HR.
- Academic structure.
- Timetable and scheduling.
- Attendance.
- Examinations.
- Finance and fee management.
- Payroll.
- Library.
- Transport.
- Approvals.
- Notifications.
- Documents.
- Audit.
- AI interactions.

---

## 5. Entity Design

Each entity must have:
- Primary key.
- Required fields.
- Defined data types.
- Foreign keys where applicable.
- Created timestamp.
- Updated timestamp where appropriate.
- Status or lifecycle fields where needed.
- Audit strategy.

Use stable identifiers. Do not use student names, phone numbers or other changeable personal data as primary keys.

---

## 6. Naming Conventions

Recommended conventions:
- Tables: plural `snake_case`.
- Columns: `snake_case`.
- Primary keys: `id`.
- Foreign keys: `<entity>_id`.
- Timestamps: `created_at`, `updated_at`.
- Boolean fields: meaningful `is_` or `has_` names.

Document and apply one consistent Prisma naming strategy.

---

## 7. Referential Integrity

Use appropriate:
- Foreign keys.
- Unique constraints.
- Check constraints.
- Not-null constraints.
- Indexes.

Do not rely solely on frontend validation.

---

## 8. Historical Records

Preserve history for important records such as:
- Student class allocations.
- Staff employment changes.
- Attendance corrections.
- Fee transactions.
- Approval decisions.
- Examination result revisions.
- Timetable changes.

Do not silently overwrite finalized or legally significant records.

---

## 9. Financial Data

Financial records require special treatment.
- Use suitable fixed-precision decimal types for monetary amounts.
- Never use floating-point values for authoritative money calculations.
- Record transaction references.
- Preserve reversals and adjustments as traceable operations.
- Use database transactions for ledger-related changes.
- Record who initiated and authorized protected transactions.

---

## 10. Date and Time

- Store timestamps consistently in UTC.
- Convert to the school's configured local timezone for display.
- Store date-only academic concepts as dates where appropriate.
- Avoid ambiguous local timestamp handling.

The institution's operational timezone is expected to be Pakistan Standard Time, subject to configuration.

---

## 11. Soft Deletion and Retention

Do not apply soft deletion indiscriminately.

For each entity, document:
- Whether deletion is permitted.
- Whether archival is preferred.
- Whether historical references must remain.
- Who can authorize the action.
- Applicable retention rules.

Audit records must not be editable through ordinary application functions.

---

## 12. Indexing

Create indexes based on actual query patterns.

Potentially important fields include:
- Student registration number.
- Admission number.
- Staff employee number.
- Attendance date.
- Academic year.
- Class and section.
- Payment reference.
- Examination identifier.
- Approval status.

Avoid excessive indexing.

---

## 13. Database Transactions

Use transactions for logically atomic operations.

Examples:
- Student enrollment and class assignment.
- Payment posting and ledger updates.
- Result finalization.
- Approval execution.
- Timetable publication.

Define concurrency and duplicate-request protections for sensitive operations.

---

## 14. Migration Management

All schema changes must use version-controlled migrations.

Rules:
- Never modify production schema manually as a routine deployment method.
- Review destructive migrations.
- Test migrations against representative data.
- Provide rollback or recovery planning.
- Back up before risky changes.
- Record migration ownership and execution status.

---

## 15. Privacy

Restrict access to:
- Student personal information.
- Guardian contact details.
- Staff records.
- Financial data.
- Examination data.
- Transport location information.
- Authentication records.

---

## 16. Backup and Recovery

The initial planning targets are:
- RPO: 15 minutes.
- RTO: 4 hours.

These targets must be validated against infrastructure, backup frequency and restoration testing.

Use encrypted backups and periodically test restoration.

---

## 17. Acceptance Criteria

The database architecture is accepted when:
- Entity ownership is documented.
- Relationships are defined.
- Naming conventions are established.
- Financial data rules are enforced.
- Historical records are protected.
- Migration procedures are documented.
- Backup and recovery plans are testable.
