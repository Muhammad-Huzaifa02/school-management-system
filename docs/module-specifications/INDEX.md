# Batch 4 — Module-by-Module Technical Specifications

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification documentation  

---

## Purpose

This package defines the functional and technical requirements for the system's core modules. AI coding agents and developers must use these specifications alongside the PRD, SRS, architecture, project rules, development blueprint, and system-wide requirements.

---

## Documents Index

1. [01 — Identity and Access Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/01-identity-and-access-management.md)
2. [02 — School Configuration](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/02-school-configuration.md)
3. [03 — Dashboard and Navigation](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/03-dashboard-and-navigation.md)
4. [04 — Student Information Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/04-student-information-management.md)
5. [05 — Admissions and Enrollment](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/05-admissions-and-enrollment.md)
6. [06 — Staff and HR Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/06-staff-and-hr-management.md)
7. [07 — Attendance Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/07-attendance-management.md)
8. [08 — Academic Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/08-academic-management.md)
9. [09 — Timetable and Scheduling](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/09-timetable-and-scheduling.md)
10. [10 — Examination Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/10-examination-management.md)
11. [11 — Finance and Fee Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/11-finance-and-fee-management.md)
12. [12 — Payroll Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/12-payroll-management.md)
13. [13 — Library Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/13-library-management.md)
14. [14 — Transport Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/14-transport-management.md)
15. [15 — Approval and Workflow Management](file:///C:/Users/seith/StudioProjects/school_management_system/docs/module-specifications/15-approval-and-workflow-management.md)

---

## Global Technical Standards

- **Frontend:** Flutter and Dart using Provider.
- **Backend:** NestJS, Node.js and TypeScript.
- **Database:** PostgreSQL with Prisma ORM.
- **API:** REST JSON under `/api/v1/`.
- **Authentication:** Centralized authentication and session management.
- **Authorization:** Centralized role-based access control.
- **Background Jobs:** Redis and BullMQ.
- **Real-Time Updates:** WebSockets where appropriate.
- **Files:** Private S3-compatible object storage.
- **Documentation:** Swagger/OpenAPI.
- **UI/UX:** Consistent Liquid Glass design system across every platform.
- **Architecture:** Modular monolith.

---

## Implementation Rules

1. Read the complete project documentation before implementation.
2. Do not create duplicate functionality across modules.
3. Use shared services for permissions, notifications, approvals, documents and audit logging.
4. Enforce authorization on the backend, not only in the frontend.
5. Use database transactions for multi-record operations.
6. Protect finalized financial, examination and attendance records.
7. Record important actions in the audit log.
8. Do not allow AI to bypass permissions or approval workflows.
9. Do not invent institutional policies or approval thresholds.
10. Mark unresolved requirements as pending decisions.
