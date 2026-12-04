# Requirements Traceability Matrix

## 1. Purpose

This document establishes traceability between requirements, design, implementation, and testing.

The objective is to ensure that every approved requirement is implemented and verified.

## 2. Traceability Model

Each requirement must connect to:

1. Requirement ID.
2. Requirement description.
3. Source document.
4. Responsible module.
5. Related user roles.
6. Architecture component.
7. Database entities.
8. API endpoints.
9. Implementation task.
10. Test case.
11. Acceptance criterion.
12. Current status.

## 3. Requirement Identifier Convention

Use these prefixes:

| Prefix | Category |
|---|---|
| FR | Functional requirement |
| NFR | Non-functional requirement |
| SYS | System-wide requirement |
| BR | Business rule |
| UC | Use case |
| SEC | Security requirement |
| UI | User interface requirement |
| DB | Database requirement |
| API | API requirement |
| AI | AI requirement |
| TEST | Test case |

Identifiers must remain stable after assignment.

## 4. Requirement Status

Allowed statuses:

- Proposed
- Draft
- Under Review
- Approved
- Implemented
- Verified
- Rejected
- Deferred
- Superseded

A requirement must not become Verified simply because implementation code exists.

## 5. Traceability Records

| Requirement ID | Description | Module | Test Reference | Status |
|---|---|---|---|---|
| FR-AUTH-001 | Secure login | Authentication | TEST-AUTH-001 | Approved |
| FR-AUTH-005 | Token management | Authentication | TEST-AUTH-005 | Approved |
| FR-STU-001 | Student master records | Student Management | TEST-STU-001 | Approved |
| FR-ADM-009 | Convert approved applicant | Admissions | TEST-ADM-009 | Approved |
| FR-HR-001 | Staff records | HR | TEST-HR-001 | Approved |
| FR-ATT-001 | Student attendance | Attendance | TEST-ATT-001 | Approved |
| FR-TIME-007 | Detect scheduling conflicts | Timetable | TEST-TIME-007 | Approved |
| FR-EXAM-007 | Verify marks | Examination | TEST-EXAM-007 | Approved |
| FR-FEE-003 | Record payments | Fees | TEST-FEE-003 | Approved |
| FR-FIN-003 | Expense approval | Finance | TEST-FIN-003 | Approved |
| FR-LIB-004 | Issue and return books | Library | TEST-LIB-004 | Approved |
| FR-TRANS-004 | Student transport allocation | Transport | TEST-TRANS-004 | Approved |
| FR-AI-003 | AI respects permissions | AI | TEST-AI-003 | Approved |
| FR-AUDIT-005 | Protect audit history | Audit | TEST-AUDIT-005 | Approved |

These are initial traceability examples, not a complete implementation or test inventory.

## 6. Traceability Rules

- Every approved functional requirement must have at least one acceptance criterion.
- Every critical requirement must have one or more test cases.
- Every implemented feature must reference the requirements it satisfies.
- Every test case must reference the requirement it verifies.
- Every requirement change must be reviewed for downstream impact.
- Superseded requirements must retain their history.
- Missing test coverage must be visible.

## 7. Module Traceability

Each module must maintain a detailed mapping between:

- Requirements.
- Business rules.
- Use cases.
- Data entities.
- API endpoints.
- UI screens.
- Permissions.
- Test cases.

## 8. Change Impact Analysis

When a requirement changes, assess:

1. Affected modules.
2. Affected portals.
3. Affected database tables.
4. Affected API contracts.
5. Affected workflows.
6. Affected permissions.
7. Affected reports.
8. Affected notifications.
9. Affected AI tools.
10. Affected tests.
11. Migration impact.
12. Deployment impact.

## 9. Reporting

The project should generate periodic traceability reports showing:

- Total requirements.
- Approved requirements.
- Implemented requirements.
- Verified requirements.
- Deferred requirements.
- Requirements without tests.
- Requirements with failed tests.
- Requirements awaiting decisions.

## 10. Completion Rule

A feature cannot be accepted solely because it works in a demonstration.

It must satisfy its approved requirements, authorization rules, acceptance criteria, and relevant tests.