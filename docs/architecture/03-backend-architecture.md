# Backend Architecture

**File:** `docs/architecture/03-backend-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define the NestJS backend architecture and the organization of institutional business logic.

---

## 2. Technology

- Node.js
- NestJS
- TypeScript
- PostgreSQL
- Prisma
- Redis
- BullMQ
- WebSockets
- Swagger/OpenAPI

---

## 3. Architecture Pattern

Use a modular monolith with clear module boundaries.

Each module should contain:
- Controllers.
- Application services.
- Domain logic.
- DTOs.
- Database access.
- Events.
- Tests.

---

## 4. Recommended Project Structure

```
backend/
├── src/
│   ├── main.ts
│   ├── app.module.ts
│   ├── common/
│   │   ├── decorators/
│   │   ├── guards/
│   │   ├── interceptors/
│   │   ├── filters/
│   │   ├── pipes/
│   │   ├── exceptions/
│   │   └── utilities/
│   ├── config/
│   ├── infrastructure/
│   │   ├── database/
│   │   ├── redis/
│   │   ├── queue/
│   │   ├── storage/
│   │   ├── email/
│   │   ├── messaging/
│   │   └── observability/
│   ├── modules/
│   │   ├── identity/
│   │   ├── users/
│   │   ├── school-config/
│   │   ├── students/
│   │   ├── admissions/
│   │   ├── staff/
│   │   ├── attendance/
│   │   ├── academics/
│   │   ├── timetable/
│   │   ├── examinations/
│   │   ├── finance/
│   │   ├── payroll/
│   │   ├── library/
│   │   ├── transport/
│   │   ├── approvals/
│   │   ├── notifications/
│   │   ├── documents/
│   │   ├── reports/
│   │   ├── audit/
│   │   └── ai/
│   └── shared/
├── prisma/
│   ├── schema.prisma
│   └── migrations/
├── test/
└── package.json
```

---

## 5. Module Responsibilities

Every module must have:
- A documented purpose.
- Defined owned entities.
- Clear public interfaces.
- Explicit dependencies.
- Authorization requirements.
- Audit requirements.
- Unit and integration tests.

---

## 6. Controllers

Controllers must:
- Accept HTTP requests.
- Validate DTOs.
- Apply required guards.
- Call application services.
- Return consistent responses.

Controllers must not contain complex business logic.

---

## 7. Application Services

Services coordinate use cases.

Examples:
- `CreateStudentService`
- `EnrollStudentService`
- `RecordAttendanceService`
- `PublishTimetableService`
- `RecordFeePaymentService`
- `FinalizeExaminationResultsService`

Use descriptive names and keep services focused.

---

## 8. Domain Rules

Business rules must be enforced by the backend.

Examples:
- Only authorized users can finalize examination results.
- A user cannot approve their own restricted financial request.
- A teacher can only access assigned classes and subjects.
- A finalized transaction cannot be silently overwritten.
- Approval thresholds must come from approved configuration.

---

## 9. Database Access

Use Prisma through controlled repositories or module-specific data-access services.

Do not allow controllers to execute arbitrary database queries.

Use transactions for multi-record operations.

---

## 10. Background Processing

Use BullMQ for tasks such as:
- Bulk notifications.
- Report generation.
- Document processing.
- Scheduled reminders.
- Data imports.
- Non-urgent AI processing.

Every job must define:
- Input schema.
- Retry policy.
- Timeout.
- Failure handling.
- Idempotency strategy where needed.
- Monitoring requirements.

---

## 11. Events

Use explicit internal events for cross-module workflows.

Examples:
- `StudentEnrolled`
- `AttendanceRecorded`
- `FeePaymentRecorded`
- `TimetablePublished`
- `ExaminationResultsFinalized`
- `ApprovalRequestCreated`

Important events must be reliably recorded and processed.

---

## 12. Error Handling

Implement centralized exception handling.

Return safe, consistent errors without revealing:
- Stack traces.
- Database internals.
- Secrets.
- Sensitive personal information.

---

## 13. Logging and Audit

Operational logs and audit records are different.

Operational logs help diagnose software behavior.

Audit records preserve who performed a protected business action, what changed, when it happened and the associated authorization context.

---

## 14. Configuration

Use environment-specific configuration.

Validate required configuration during startup.

Never commit production credentials.

---

## 15. Testing

Use Jest and Supertest for:
- Unit tests.
- Service tests.
- API integration tests.
- Authorization tests.
- Database integration tests.
- Workflow tests.

---

## 16. Acceptance Criteria

The backend architecture is accepted when:
- Modules are defined.
- Layer boundaries are enforced.
- Business logic is centralized.
- Database access is controlled.
- Background jobs are reliable.
- Events are documented.
- Error handling is standardized.
- Tests cover critical workflows.
