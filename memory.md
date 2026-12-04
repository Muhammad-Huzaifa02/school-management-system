# Project Memory and AI Context

**Project:** Autonomous AI-Powered School Management System  
**Version:** 1.0  
**Purpose:** Persistent project context for developers and AI coding assistants  

This document contains the essential project context that must remain consistent across development sessions.

---

## 1. Project Identity

- **Project Name:** Autonomous AI-Powered School Management System
- **Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan
- **Project Type:** Greenfield school ERP and LMS
- **Campus Scope:** One campus initially
- **Education Level:** Primary and Secondary
- **Expected Population:** Approximately 500–2,000 students
- **Platforms:** Web, Windows, Android and iOS
- **Development Status:** Documentation and planning baseline

---

## 2. Core Vision

Build a centralized, secure and intelligent school management platform that manages institutional operations through role-based portals, automated workflows, reporting and a permission-aware AI assistant.

---

## 3. Important Project Decisions

### Architecture
- Modular Monolith.
- Flutter frontend.
- NestJS backend.
- PostgreSQL database.
- Prisma ORM.
- REST API under `/api/v1/`.
- Redis and BullMQ for background jobs.
- WebSockets for real-time updates.
- S3-compatible private object storage.

### Frontend
- Flutter & Dart.
- Provider state management.
- Shared component library (`lib/core/design_system/`).
- Responsive web, Windows and mobile interfaces.

### Backend
- Node.js & NestJS with TypeScript.
- Modular business domains.
- Centralized authentication (Argon2id) and authorization (RBAC).

### Security
- Argon2id password hashing.
- Secure access and refresh sessions.
- MFA capability.
- Centralized RBAC & record-level authorization.
- Immutable audit logs.
- Separation of duties.

### Design
The entire system must use a Liquid Glass / Glassmorphism visual identity across all portals and screens. Readability and accessibility take priority over visual effects.

---

## 4. Portals

Nine primary administrative portals:
1. Owner
2. Principal
3. Vice Principal
4. Faculty / Teacher
5. Accountant
6. Admissions Officer
7. Examination Controller
8. Librarian
9. Transport Manager

Additional supporting user groups:
- Student
- Parent / Guardian

---

## 5. Role Authority Summary

- **Owner:** Highest institutional authority. Monitors operations and approves reserved decisions. Does not directly edit ordinary operational records. Cannot delete audit history.
- **Principal:** Manages routine school operations within delegated authority. Escalates reserved decisions to the Owner.
- **Vice Principal:** Works within explicit delegation from the Principal.
- **Teacher:** Manages assigned academic activities, attendance and draft marks. Final marks follow examination workflows.
- **Accountant:** Manages authorized fee and financial operations. Cannot approve restricted requests submitted by themselves or bypass approval thresholds.
- **Admissions Officer:** Manages inquiries and applications and recommends admission decisions. Does not independently grant financial concessions.
- **Examination Controller:** Manages examination setup, verification and publication. Finalized results require an authorized correction workflow.
- **Librarian:** Manages catalogue and circulation. Does not control financial payment records.
- **Transport Manager:** Manages vehicles, routes, drivers and transport allocations. Must protect student location information.

---

## 6. Core Business Rules

- Apply least privilege; backend authorization is authoritative.
- Deny access by default.
- Approval thresholds are configurable.
- Requests must follow applicable approval policies.
- A requester cannot approve their own restricted request.
- Delegation must be scoped, time-limited and revocable.
- Financial transactions must retain history.
- Finalized examination records are protected.
- AI cannot bypass authorization or independently approve restricted decisions.
- Sensitive actions must be audited.
- Institutional policies must not be invented.

---

## 7. Main System Modules

1. Authentication and Identity.
2. Role and Permission Management.
3. School Configuration.
4. Student Information.
5. Admissions.
6. Staff and HR.
7. Student Attendance.
8. Staff Attendance.
9. Timetable and Scheduling.
10. Academic Management.
11. Examination Management.
12. Finance and Fees.
13. Library.
14. Transport.
15. Notifications.
16. Document Management.
17. Dashboards.
18. Reporting and Analytics.
19. Approval Workflows.
20. AI Assistant.
21. Audit and Governance.

---

## 8. AI Assistant Boundaries

The AI assistant must:
- Respect the current user's access rights.
- Retrieve information through approved backend services.
- Explain information and summarize authorized records.
- Suggest actions & require confirmation for permitted record-changing actions.
- Keep an auditable record of tool activity.

It must not:
- Connect directly to the production database.
- Bypass RBAC.
- Approve restricted requests.
- Change finalized financial or examination records outside authorized workflows.
- Make unauthorized payments.
- Invent institutional policies.

---

## 9. Development Rules

- Start from a clean project structure.
- Do not assume an existing codebase.
- Do not claim code exists without inspecting the repository.
- Do not mark a planned feature as implemented.
- Use reusable components & Prisma schema migrations.
- Add tests for important business rules.
- Keep documentation synchronized.

---

## 10. Technical Targets

- Approximately 200 concurrent users.
- 500–2,000 students.
- API p95 below 500 ms for standard operations.
- Standard dashboard load below 3 seconds under agreed conditions.
- 99.9% monthly availability target.
- RPO: 15 minutes; RTO: 4 hours.

---

## 11. Instructions for Future AI Sessions

At the beginning of a new development session:
1. Read all six project root documents (`PRD.md`, `architecture.md`, `rules.md`, `phases.md`, `design.md`, `memory.md`).
2. Read the relevant SRS and implementation-stage documents.
3. Inspect the actual repository and current branch.
4. Identify the current completed phase.
5. Check for uncommitted changes before modifying files.
6. Follow the documented architecture and rules.
7. Ask for clarification when an institutional policy is missing.
8. Implement only the requested scope.
9. Run relevant tests.
10. Update documentation and report actual results.

**Golden Rule:** The actual repository and verified implementation are the source of truth for what has been built. These documents describe intended requirements, architecture, rules and plans.
