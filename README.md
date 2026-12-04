# Autonomous AI-Powered School Management System

## Project Overview

The Autonomous AI-Powered School Management System is a centralized digital school administration platform designed for Govt. Central Model School, Lahore, Punjab, Pakistan.

The system aims to integrate academic, administrative, financial, communication, and operational activities into one secure platform.

It will support authorized users through role-specific portals and provide AI-assisted information retrieval, reporting, and workflow automation.

## Project Information

| Property | Description |
|---|---|
| Project | Autonomous AI-Powered School Management System |
| Institution | Govt. Central Model School |
| Location | Lahore, Punjab, Pakistan |
| School Level | Primary and Secondary |
| Initial Capacity | 500–2,000 students |
| Development | Greenfield |
| Architecture | Modular Monolith |
| Frontend | Flutter |
| Backend | NestJS |
| Database | PostgreSQL |
| ORM | Prisma |
| UI/UX | Liquid Glass |

## Supported Platforms

- Web application
- Windows desktop application
- Android application
- iOS application

Native iOS development and builds require a compatible macOS environment.

## Primary User Portals

1. Owner
2. Principal
3. Vice Principal
4. Faculty / Teacher
5. Accountant
6. Admissions Officer
7. Examination Controller
8. Librarian
9. Transport Manager

Supporting user groups:

- Students
- Parents/Guardians

## Main System Modules

1. Authentication and Identity Management
2. School Configuration
3. Dashboard and Navigation
4. Student Information Management
5. Admissions and Enrollment
6. Staff and HR Management
7. Student and Staff Attendance
8. Timetable and Scheduling
9. Academic and Curriculum Management
10. Homework and Assignments
11. Examination and Results
12. Fees and Fee Collection
13. Accounting and Finance
14. Library Management
15. Transport Management
16. Notifications and Communication
17. Document Management
18. Reports and Analytics
19. AI Assistant and Agent System
20. Audit and Activity Management

Module scope must remain consistent with the approved SRS.

## Technology Stack

### Frontend
- Flutter
- Dart
- Provider

### Backend
- Node.js
- NestJS
- TypeScript

### Data
- PostgreSQL
- Prisma ORM
- Redis

### Background Processing
- BullMQ

### Communication
- REST APIs
- WebSockets

### Infrastructure
- Docker
- GitHub Actions
- S3-compatible storage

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

Exact dependency versions must be selected and validated during project initialization.

## Architecture Overview

The application follows a Modular Monolith architecture.

The Flutter applications communicate with the NestJS backend through versioned REST APIs.

The backend owns business rules, authentication, authorization, workflow enforcement, data validation, and database access.

PostgreSQL is the primary persistent database.

Redis supports caching and background processing infrastructure.

External services are integrated through dedicated adapters.

## Design Philosophy

The entire application follows a Liquid Glass design language.

The design system emphasizes:

- Frosted glass surfaces.
- Controlled translucency.
- Subtle borders.
- Layered depth.
- Floating navigation.
- Consistent typography.
- Responsive layouts.
- Light and dark themes.
- Smooth and purposeful animations.

Accessibility and readability take priority over decorative effects.

## Security Philosophy

The system must follow:

- Centralized authentication.
- Role-based access control.
- Record-level authorization.
- Least-privilege access.
- Secure session management.
- Auditable approval workflows.
- Data privacy.
- Secure document handling.
- Human approval for restricted AI-assisted actions.

## Repository Documentation

The project documentation is organized into:

- Requirements
- Architecture
- Database
- API
- Governance
- Modules
- Portals
- Design
- Security
- AI
- Testing
- DevOps
- Integrations
- Data Management
- Project Management
- User Guides

Read `AGENTS.md` before performing development tasks.

Read `docs/INDEX.md` for the documentation directory index.

## Development Status

**Current status: Documentation and development preparation.**

The existence of this README does not indicate that the application has been implemented.

Implementation, tests, deployment, and institutional acceptance must be recorded only after they have actually occurred.

## Getting Started

Development setup instructions will be maintained in:

`docs/devops/development-environment.md`

The setup guide must cover:

- Required software.
- Flutter configuration.
- Node.js configuration.
- PostgreSQL setup.
- Prisma configuration.
- Redis setup.
- Docker.
- Environment variables.
- Database migrations.
- Running frontend and backend.
- Testing.

Do not invent commands or claim a successful setup before verifying them against the actual repository.

## Project Governance

- Approved requirements must be preserved.
- Unresolved policies must be documented.
- Significant architecture changes require ADRs.
- Every module must have acceptance criteria.
- Tests must verify important business rules.
- Security must be enforced on the backend.
- Development progress must be traceable.

## License

The project license and ownership terms must be confirmed by the institution before public distribution or open-source publication.
