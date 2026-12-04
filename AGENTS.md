# AGENTS.md
# Autonomous AI-Powered School Management System

## 1. Project Identity

Project: Autonomous AI-Powered School Management System

Institution: Govt. Central Model School, Lahore, Punjab, Pakistan.

Project Type: Greenfield development.

Architecture: Modular Monolith.

Platforms:
- Web
- Windows
- Android
- iOS

UI/UX: Liquid Glass Design System.

This file contains persistent engineering instructions for AI coding agents working in this repository.

## 2. Mandatory Documentation Reading

Before making significant changes, read the relevant documentation.

Start with:

1. `PRD.md`
2. `architecture.md`
3. `rules.md`
4. `phases.md`
5. `design.md`
6. `memory.md`
7. `README.md`
8. `docs/requirements/SRS.md`

Then read the relevant architecture, database, security, module, portal, and testing specifications.

Never assume that a document exists until you have verified its path.

If documentation conflicts, stop and report the conflict rather than silently choosing an interpretation.

## 3. Core Engineering Principles

All development must follow these principles:

- Correctness before speed.
- Security before convenience.
- Maintainability before unnecessary complexity.
- Reusable architecture.
- Modular implementation.
- Consistent user experience.
- Automated testing.
- Clear documentation.
- Traceable requirements.
- Verifiable results.

Do not implement the entire application in a single task.

Work in small, reviewable milestones.

## 4. Approved Technology Baseline

### Frontend
- Flutter
- Dart
- Provider

### Backend
- Node.js
- NestJS
- TypeScript
- REST API
- Swagger/OpenAPI

### Database
- PostgreSQL 16+
- Prisma ORM

### Infrastructure
- Redis
- BullMQ
- WebSockets
- S3-compatible object storage
- Docker
- GitHub Actions

### Testing
- Flutter Test
- Jest
- Supertest
- Playwright
- k6

### Observability
- OpenTelemetry
- Sentry
- Prometheus
- Grafana
- Loki

Do not replace approved technologies without presenting a technical justification and recording an Architecture Decision Record.

Verify compatibility and current supported versions before installing dependencies.

## 5. Architecture Rules

1. Use a Modular Monolith.
2. Keep business modules logically independent.
3. Avoid unnecessary microservices.
4. Separate presentation, application, domain, and infrastructure responsibilities where appropriate.
5. Keep business logic out of UI widgets.
6. Keep database access inside approved backend data-access boundaries.
7. Use DTOs and validation for API input.
8. Use database migrations for schema changes.
9. Avoid circular dependencies.
10. Use explicit interfaces for module communication.
11. Keep external integrations behind dedicated adapters.
12. Use asynchronous jobs for suitable long-running operations.

## 6. Project Structure Rules

Maintain clear separation between:

- Frontend applications.
- Backend applications.
- Shared contracts.
- Database schema and migrations.
- Documentation.
- Automated tests.
- Deployment configuration.
- Infrastructure configuration.

Do not create arbitrary duplicate folders or inconsistent naming conventions.

Update the architecture documentation when the approved project structure changes.

## 7. Security Requirements

Security is mandatory at every development stage.

- Enforce authentication on protected endpoints.
- Enforce authorization on the server.
- Apply least-privilege permissions.
- Validate all external input.
- Protect sensitive student and guardian information.
- Protect staff and financial records.
- Use secure password hashing.
- Use secure session and token management.
- Protect against common web application vulnerabilities.
- Apply rate limiting where appropriate.
- Use secure file upload validation.
- Maintain audit logs for sensitive operations.
- Avoid exposing internal errors or secrets.
- Never commit credentials or production secrets.
- Never use real student or staff personal data in development seed files.

Frontend permission checks are not a replacement for backend authorization.

## 8. Role and Authority Rules

The system supports:

1. Owner
2. Principal
3. Vice Principal
4. Teacher
5. Accountant
6. Admissions Officer
7. Examination Controller
8. Librarian
9. Transport Manager
10. Student
11. Parent/Guardian

Each role must follow its approved authority boundaries.

The Owner has institutional oversight and approval authority but does not directly edit ordinary operational records.

The Principal operates within delegated authority.

The Vice Principal operates within explicitly delegated authority.

Teachers cannot independently publish or finalize examination results.

Accountants cannot approve their own restricted expenses or bypass financial approval controls.

The Admissions Officer cannot independently authorize financial concessions.

The Examination Controller must follow result verification and authorized correction workflows.

The Librarian must follow approved library and payment boundaries.

The Transport Manager must follow student safety and restricted location-data access controls.

Do not grant permissions simply because a user can access a particular portal.

## 9. Approval Workflow Rules

- Approval limits must be configurable.
- Approval authority must be checked on the backend.
- Approval actions must be auditable.
- Users must not approve their own restricted requests.
- Delegations must be scoped, time-limited, and revocable.
- Approval history must be preserved.
- Requests must not silently change approval routes.
- Finalized records must not be modified outside authorized correction workflows.

## 10. AI Agent Rules

AI is an assistant, not an independent institutional authority.

AI must:

- Respect the requesting user's permissions.
- Respect record-level access restrictions.
- Use approved APIs and tools.
- Explain uncertainty.
- Avoid inventing school records.
- Maintain appropriate audit information.
- Request confirmation before permitted consequential actions.
- Escalate restricted decisions to authorized human users.

AI must never:

- Bypass authentication.
- Bypass authorization.
- Approve its own restricted actions.
- Independently authorize payments.
- Modify finalized examination results.
- Delete audit history.
- Access records outside the user's authorization.
- Execute unapproved destructive operations.

## 11. Liquid Glass Design Requirements

The complete application must use the approved Liquid Glass aesthetic.

Apply it consistently to:

- Login screens.
- Dashboards.
- Navigation.
- Forms.
- Data tables.
- Dialogs.
- Reports.
- Notifications.
- AI assistant interfaces.
- Web, desktop, and mobile interfaces.

Maintain:

- Text readability.
- Adequate contrast.
- Keyboard accessibility.
- Responsive layouts.
- Consistent spacing.
- Reusable components.
- Appropriate motion.
- Performance on supported devices.

Visual effects must never make important information difficult to read.

## 12. Database Rules

- Use PostgreSQL as the primary database.
- Use Prisma as the ORM.
- Maintain explicit relationships.
- Use appropriate constraints.
- Use transactions for related financial and academic operations.
- Add indexes based on query patterns.
- Use migrations for schema changes.
- Preserve historical records where required.
- Avoid unnecessary destructive migrations.
- Define retention policies before deleting regulated or sensitive records.

Never modify production data during development or testing without explicit authorization.

## 13. API Rules

- Use REST APIs under `/api/v1/`.
- Maintain consistent endpoint naming.
- Validate request bodies, parameters, and query strings.
- Use consistent response and error formats.
- Apply server-side authorization.
- Document endpoints.
- Support pagination for large collections.
- Avoid exposing internal database structures.
- Maintain backward compatibility where required.

## 14. Code Quality

- Use meaningful names.
- Avoid unnecessary duplication.
- Prefer small, focused functions.
- Handle errors explicitly.
- Avoid hidden side effects.
- Document complex business rules.
- Follow formatter and linter rules.
- Avoid unnecessary dependencies.
- Remove unused code when safe.
- Never suppress errors merely to make tests pass.

## 15. Testing Requirements

For each implemented feature, consider:

- Unit tests.
- Integration tests.
- API tests.
- Authorization tests.
- Validation tests.
- Error handling tests.
- UI tests.
- End-to-end tests where appropriate.

Test both successful and unsuccessful scenarios.

Never claim that tests passed without running them and checking the results.

## 16. Development Workflow

For every development task:

1. Read relevant documentation.
2. Inspect existing implementation.
3. Identify dependencies.
4. Prepare an implementation plan.
5. Identify files to create or modify.
6. Implement the smallest appropriate change.
7. Run relevant formatting and static analysis.
8. Run relevant automated tests.
9. Inspect the final changes.
10. Update documentation.
11. Report results honestly.

For significant architectural changes, prepare an ADR.

## 17. File Modification Safety

Before changing important files:

- Inspect their current content.
- Preserve unrelated changes.
- Check Git status.
- Avoid overwriting user work.
- Avoid deleting files without explicit justification.
- Never reset or clean the repository destructively without approval.

Ask for confirmation before irreversible or high-impact operations.

## 18. Completion Criteria

A task is complete only when:

- The requested functionality is implemented.
- Relevant validation is in place.
- Appropriate authorization is enforced.
- Required tests have been run.
- Failures are reported.
- Documentation is updated.
- No known critical regression remains unreported.

## 19. Final Reporting Format

After each milestone, report:

1. Objective.
2. Work completed.
3. Files created.
4. Files modified.
5. Architecture changes.
6. Database changes.
7. Tests executed.
8. Test results.
9. Known limitations.
10. Pending decisions.
11. Recommended next milestone.

Clearly distinguish completed, partially completed, blocked, and unverified work.

## 20. Final Instruction

Treat the documentation as the project's engineering contract.

Do not invent requirements, silently change approved decisions, or claim unverified implementation.

Develop the system incrementally, securely, consistently, and with measurable verification.