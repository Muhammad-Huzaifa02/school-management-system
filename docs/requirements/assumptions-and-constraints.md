# Assumptions, Constraints and Dependencies

## 1. Purpose

This document records project assumptions, technical constraints, external dependencies, and matters requiring validation.

Assumptions are not automatically approved institutional policies.

## 2. Project Assumptions

### AS-001: Institution

The system is intended for Govt. Central Model School, Lahore, Punjab, Pakistan.

### AS-002: School Structure

The initial system is intended to support primary and secondary education.

### AS-003: Campus

The initial deployment is designed around one campus.

Multi-campus support is not assumed unless formally approved.

### AS-004: Student Population

The planning range is approximately 500–2,000 students.

### AS-005: Greenfield Development

The system will be developed from scratch without assuming an existing application codebase.

### AS-006: User Groups

The system will support administrative, teaching, student, and parent/guardian users.

### AS-007: Design

The entire application will follow the Liquid Glass design direction.

### AS-008: Language

English is the initial interface language. Urdu support should be architecturally possible, subject to scope confirmation.

## 3. Technical Constraints

### TC-001: Frontend

Flutter and Dart are the approved frontend baseline.

### TC-002: State Management

Provider is the approved initial state management approach.

### TC-003: Backend

NestJS and TypeScript are the approved backend baseline.

### TC-004: Database

PostgreSQL is the primary relational database.

### TC-005: ORM

Prisma is the approved ORM baseline.

### TC-006: Architecture

The project follows a Modular Monolith architecture.

### TC-007: Native iOS Build

Native iOS builds require a compatible macOS environment.

### TC-008: External Services

Third-party integrations depend on provider availability, credentials, pricing, service limits, and applicable agreements.

### TC-009: Infrastructure

Performance and availability targets depend on actual infrastructure sizing and deployment configuration.

## 4. Security Constraints

- Student and guardian information is sensitive.
- Staff and employment records are sensitive.
- Financial information requires restricted access.
- Examination information may require additional confidentiality controls.
- AI access must follow user permissions.
- Production secrets must never be committed to Git.

## 5. Institutional Dependencies

The following information must be confirmed by authorized institutional representatives:

- Official school organizational structure.
- Academic calendar.
- Class and section structure.
- Grading policies.
- Attendance policies.
- Leave policies.
- Admission requirements.
- Fee structures.
- Financial approval limits.
- Examination approval processes.
- Library policies.
- Transport policies.
- Document retention policies.
- User account provisioning policies.
- Parent and guardian verification requirements.

## 6. External Dependencies

Potential integrations include:

- WhatsApp Business Cloud API.
- Email provider.
- Firebase Cloud Messaging or an approved alternative.
- Payment provider.
- Map provider.
- AI provider.
- Object storage provider.

No integration should be considered operational until credentials, contracts, configuration, and testing are complete.

## 7. Project Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Unconfirmed policies | Incorrect workflows | Obtain institutional approval |
| Incomplete requirements | Rework | Requirements traceability |
| Permission mistakes | Data exposure | Authorization testing |
| Incorrect financial logic | Financial errors | Transaction testing and reconciliation |
| AI hallucinations | Misleading output | Grounded retrieval and human review |
| External API failure | Integration interruption | Retry and fallback mechanisms |
| Poor performance | Slow user experience | Load testing and monitoring |
| Data loss | Operational disruption | Backup and restore testing |
| Scope expansion | Schedule delay | Change control |
| Inconsistent UI | Poor usability | Shared design system |

## 8. Assumption Validation

Every assumption must have:

- An owner.
- A validation method.
- A status.
- A target review date.
- A linked decision where relevant.

## 9. Constraint Changes

Changes to approved technical constraints require an Architecture Decision Record.

Changes to approved school requirements require documented change control.

## 10. Final Rule

Do not convert an assumption into an approved requirement without validation.