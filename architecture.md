# System Architecture

**Project:** Autonomous AI-Powered School Management System  
**Version:** 1.0  
**Status:** Proposed architecture baseline  

---

## 1. Architecture Goals

The architecture must provide:
- Centralized and consistent school data.
- Secure role-based access.
- Modular development.
- Maintainable code.
- Reliable financial and academic workflows.
- Controlled AI integration.
- Multi-platform Flutter applications.
- Scalability for the expected school population.
- Clear separation between presentation, business logic and data access.

---

## 2. Architecture Style

Selected baseline: **Modular Monolith**.

The backend will initially be one deployable NestJS application organized into independent business modules.

A modular monolith is preferred over microservices at the beginning because the project is a single-campus school system and requires strong consistency across connected modules.

Modules must have clear boundaries so that future extraction into services remains possible if justified by actual scale or operational needs.

---

## 3. High-Level Architecture

```mermaid
flowchart TB
    U[Users]
    U --> F[Flutter Applications]
    F --> API[REST API / WebSocket]
    API --> AUTH[Authentication and RBAC]
    API --> MOD[Backend Business Modules]
    MOD --> DB[(PostgreSQL)]
    MOD --> REDIS[(Redis)]
    MOD --> OBJ[Private Object Storage]
    REDIS --> JOBS[Background Job Workers]
    JOBS --> EXT[External Providers]
    MOD --> AI[AI Orchestration Layer]
    AI --> LLM[Approved AI Provider]
    MOD --> OBS[Logging and Monitoring]
```

---

## 4. Application Platforms

A shared Flutter codebase will support:
- Web application.
- Windows desktop application.
- Android application.
- iOS application.

Platform-specific behavior must be isolated behind appropriate services and adapters.

The user interface should remain consistent while respecting platform navigation and accessibility conventions.

---

## 5. Frontend Architecture

### 5.1 Technology
- Flutter
- Dart
- Provider for state management
- Reusable Liquid Glass component library
- REST API client
- WebSocket client

### 5.2 Suggested Directory Structure
```
frontend/
└── lib/
    ├── main.dart
    ├── app/
    │   ├── app.dart
    │   ├── router/
    │   └── bootstrap/
    ├── core/
    │   ├── config/
    │   ├── constants/
    │   ├── errors/
    │   ├── network/
    │   ├── security/
    │   ├── storage/
    │   ├── theme/
    │   ├── widgets/
    │   └── utils/
    ├── shared/
    │   ├── models/
    │   ├── services/
    │   └── components/
    ├── features/
    │   ├── authentication/
    │   ├── dashboard/
    │   ├── students/
    │   ├── admissions/
    │   ├── staff/
    │   ├── attendance/
    │   ├── timetable/
    │   ├── academics/
    │   ├── examinations/
    │   ├── finance/
    │   ├── library/
    │   ├── transport/
    │   ├── notifications/
    │   ├── documents/
    │   ├── reports/
    │   └── ai_assistant/
    └── l10n/
├── test/
└── pubspec.yaml
```

### 5.3 Frontend Rules
- Never rely on hidden buttons as the only authorization mechanism.
- Backend authorization is authoritative.
- Avoid duplicating business rules in widgets.
- Keep API access in service/repository layers.
- Use shared components.
- Handle loading, empty, success and error states.
- Do not store sensitive credentials in source code.
- Avoid unnecessary rebuilds and expensive blur effects.

---

## 6. Backend Architecture

### 6.1 Technology
- Node.js
- NestJS
- TypeScript
- REST API
- WebSockets
- Prisma ORM

### 6.2 Suggested Directory Structure
```
backend/
├── src/
│   ├── main.ts
│   ├── app.module.ts
│   ├── config/
│   ├── common/
│   │   ├── decorators/
│   │   ├── guards/
│   │   ├── interceptors/
│   │   ├── filters/
│   │   ├── pipes/
│   │   └── utils/
│   ├── infrastructure/
│   │   ├── database/
│   │   ├── cache/
│   │   ├── queue/
│   │   ├── storage/
│   │   ├── email/
│   │   ├── messaging/
│   │   └── observability/
│   ├── modules/
│   │   ├── auth/
│   │   ├── users/
│   │   ├── roles/
│   │   ├── permissions/
│   │   ├── school-settings/
│   │   ├── students/
│   │   ├── admissions/
│   │   ├── staff/
│   │   ├── attendance/
│   │   ├── timetable/
│   │   ├── academics/
│   │   ├── examinations/
│   │   ├── finance/
│   │   ├── library/
│   │   ├── transport/
│   │   ├── notifications/
│   │   ├── documents/
│   │   ├── reports/
│   │   ├── approvals/
│   │   ├── audit/
│   │   └── ai/
│   └── database/
├── prisma/
│   ├── schema.prisma
│   └── migrations/
├── test/
└── package.json
```

---

## 7. Backend Module Boundaries

Each business module should own its:
- Domain entities and rules.
- DTOs and validation.
- Controllers.
- Services.
- Persistence logic.
- Authorization requirements.
- Events.
- Tests.

Modules must communicate through defined services or internal events rather than directly accessing another module's private implementation.

---

## 8. Database Architecture

### 8.1 Database
PostgreSQL 16 or a compatible supported release.

### 8.2 ORM
Prisma.

### 8.3 Database Principles
- Use stable primary keys.
- Enforce foreign-key relationships.
- Use unique constraints where required.
- Use transactions for multi-step financial and academic operations.
- Store timestamps consistently.
- Record creation and update metadata.
- Preserve historical records where required.
- Use soft deletion only where appropriate.
- Do not use soft deletion to bypass retention or audit rules.
- Use migrations for schema changes.

### 8.4 Core Domain Groups
| Domain | Example Records |
| :--- | :--- |
| **Identity** | Users, sessions, roles, permissions |
| **School** | Settings, academic years, terms, departments |
| **Students** | Students, guardians, enrollments |
| **Admissions** | Applications, inquiries, decisions |
| **HR** | Staff, employment, leave, assignments |
| **Attendance** | Student and staff attendance |
| **Timetable** | Periods, rooms, allocations, schedules |
| **Academics** | Subjects, syllabus, lessons, assignments |
| **Exams** | Sessions, papers, marks, results |
| **Finance** | Fee plans, challans, payments, expenses |
| **Library** | Books, copies, circulation |
| **Transport** | Vehicles, routes, stops, allocations |
| **Governance** | Approvals, audit events |
| **Documents** | Files, metadata, permissions |
| **AI** | Conversations, tool requests, execution logs |

---

## 9. API Architecture

Base path: `/api/v1/`

Use RESTful resources, JSON, consistent validation and structured errors.

Example endpoints:
```
POST   /api/v1/auth/login
POST   /api/v1/auth/refresh
POST   /api/v1/auth/logout

GET    /api/v1/students
POST   /api/v1/students
GET    /api/v1/students/:id
PATCH  /api/v1/students/:id

GET    /api/v1/attendance
POST   /api/v1/attendance/sessions

GET    /api/v1/timetables
POST   /api/v1/timetables
POST   /api/v1/timetables/:id/publish

GET    /api/v1/approvals
POST   /api/v1/approvals/:id/decision

POST   /api/v1/ai/assistant/messages
```
All endpoints must have authorization, validation, error handling and appropriate audit coverage.

API documentation must be generated and maintained using OpenAPI/Swagger.

---

## 10. Authentication and Authorization

Centralized authentication and authorization.

Proposed components:
- Password authentication.
- Argon2id password hashing.
- Short-lived access tokens.
- Refresh-session management.
- MFA.
- Account recovery.
- Session revocation.
- Role-based permissions.
- Record-level and assignment-level access.
- Separation-of-duties controls.

The backend must verify authorization for every protected operation.

---

## 11. Approval Architecture

A centralized approval engine will manage requests requiring review.

Core concepts:
- Request type.
- Requesting user.
- Request data.
- Approval policy.
- Required approver role or authority.
- Current status.
- Decision history.
- Comments and supporting documents.
- Delegation and escalation rules.

Approval thresholds must be configurable by authorized administrators.

A request must not approve itself merely because the requesting user also has a general administrative role.

---

## 12. Event and Background Job Architecture

Redis and BullMQ are proposed for background processing.

Examples:
- Notification delivery.
- Scheduled reminders.
- Report generation.
- Import processing.
- Export processing.
- Document processing.
- Approved AI background tasks.

Important events should be persisted reliably where needed. Use transactional outbox patterns for workflows that must not lose events between database commits and message publication.

Jobs must be idempotent where possible and support retry and failure monitoring.

---

## 13. Real-Time Architecture

WebSockets may provide:
- Notification updates.
- Approval status updates.
- Dashboard refresh signals.
- Attendance session updates.
- Operational alerts.

WebSocket connections must authenticate users and enforce authorization for subscribed channels.

---

## 14. Document Storage

Use private S3-compatible object storage.

Requirements:
- Private buckets.
- Short-lived signed access URLs.
- File type and size validation.
- Malware scanning where feasible.
- Permission checks.
- Document metadata in PostgreSQL.
- Encryption in transit and at rest where supported.
- Audit logging for sensitive downloads.

---

## 15. AI Architecture

AI must operate through a controlled orchestration layer.

```
User
  |
  v
AI Assistant Interface
  |
  v
Identity and Permission Check
  |
  v
Intent and Request Classification
  |
  v
Approved Tool Catalogue
  |
  v
Backend Business Services
  |
  v
Authorized Data
  |
  v
Response and Audit Record
```

AI must not connect directly to the production database.

AI tools must call existing backend services. Every tool must declare its permissions, validation, confirmation requirements and audit behavior.

---

## 16. Security Architecture

Security controls include:
- HTTPS.
- Secure headers.
- Input validation.
- Output encoding.
- Rate limiting.
- Secure password storage.
- Token rotation and revocation.
- CSRF protection where applicable.
- CORS allowlisting.
- Secrets management.
- Audit logging.
- Least-privilege access.
- Database backups.
- Secure export handling.
- Dependency vulnerability scanning.

---

## 17. Observability

Proposed tools: OpenTelemetry, Sentry, Prometheus, Grafana, Loki, and compatible distributed trace storage.

Monitor:
- API performance.
- Error rates.
- Database health.
- Queue delays.
- Background job failures.
- Authentication anomalies.
- Notification delivery.
- Storage capacity.
- Backup status.

Logs must avoid unnecessary personal or confidential data.

---

## 18. Testing Architecture

- Flutter Test for frontend unit and widget tests.
- Jest for backend unit tests.
- Supertest for API integration tests.
- Playwright for web end-to-end tests.
- k6 for load testing.
- Security testing and dependency scanning.
- Backup restoration tests.

---

## 19. Deployment Architecture

Proposed environments: Development, Testing / QA, Staging, Production.

Use Docker for reproducible services and GitHub Actions for CI/CD.

Production secrets must be stored outside the repository.

Deployment must support database migration review, health checks, rollback planning and backup verification.

---

## 20. Architecture Decision Records

Major architectural changes must be documented using Architecture Decision Records (ADRs).

Each ADR should contain: Context, Decision, Alternatives, Consequences, Security impact, Operational impact, Status.

---

## 21. Important Constraints

- Begin with a modular monolith.
- Do not introduce microservices without a documented need.
- Do not allow direct frontend database access.
- Do not allow AI direct database access.
- Enforce authorization on the backend.
- Preserve financial and examination audit history.
- Do not invent institutional policies.

---

## 22. Architecture Status

This document defines the proposed architecture baseline. It does not mean the frontend, backend, database, infrastructure or integrations have already been created or deployed.
