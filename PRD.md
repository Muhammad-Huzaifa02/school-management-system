# Product Requirements Document (PRD)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Version:** 1.0  
**Status:** Project baseline — requirements documented; formal institutional sign-off pending  
**Project Type:** Greenfield development  
**Platforms:** Web, Windows, Android and iOS  

---

## 1. Product Overview

The Autonomous AI-Powered School Management System is an integrated school ERP and Learning Management System designed to manage the academic, administrative, financial and operational activities of a school through a centralized platform.

The system will provide role-based portals, automated workflows, centralized records, dashboards, reporting, notifications and an AI assistant.

The system is intended for a single-campus primary and secondary school with approximately 500–2,000 students.

---

## 2. Product Vision

Build a secure, intelligent, reliable and user-friendly school management platform that reduces manual administrative work, improves institutional transparency, centralizes school information and supports informed decision-making.

The platform must allow authorized users to complete their responsibilities through dedicated portals while maintaining one consistent source of school data.

---

## 3. Product Objectives

- Centralize student, staff, academic and financial information.
- Digitize admissions and student lifecycle management.
- Manage staff records, attendance, leave and workload.
- Manage classes, subjects, timetables and academic activities.
- Manage examinations, marks, results and report cards.
- Manage fees, payments, expenses and financial reporting.
- Manage library resources and circulation.
- Manage transport routes, vehicles and student allocations.
- Provide real-time dashboards and notifications.
- Introduce AI-assisted information retrieval and operational support.
- Maintain strong access control, auditability and data protection.
- Provide a consistent Liquid Glass user experience across platforms.

---

## 4. Target Users

### Administrative Portals
1. Owner
2. Principal
3. Vice Principal
4. Faculty / Teacher
5. Accountant
6. Admissions Officer
7. Examination Controller
8. Librarian
9. Transport Manager

### Supporting User Groups
- Student
- Parent / Guardian

Student and Parent/Guardian access are supporting user experiences and are not counted among the nine primary administrative portals.

---

## 5. Product Scope

### 5.1 Included in the Initial Product Scope
- Centralized authentication and identity management
- Role-based access control
- School configuration and administration
- Student information management
- Admissions and enrollment
- Staff and teacher management
- Student and staff attendance
- Timetable and academic scheduling
- Class, section and subject management
- Homework and academic activities
- Examination management
- Results and report cards
- Fee management and financial records
- Payroll-related records and reporting
- Library management
- Transport management
- Notifications and communication
- Document and file management
- Dashboards and reports
- Audit logs
- AI assistant and governed automation
- Data import and export
- System administration

### 5.2 Outside the Initial Scope
The following are not assumed to be part of the first release:
- Multi-campus enterprise management
- Public student admission marketplace
- Full online video-conferencing platform
- Full banking core system
- Unrestricted autonomous AI decision-making
- Automatic financial transactions without authorized controls
- Unapproved integrations with third-party services

These may be considered through future change requests.

---

## 6. Functional Requirements

### FR-01: Authentication and Identity
The system shall:
- Support secure login and logout.
- Support password recovery.
- Support configurable multi-factor authentication.
- Manage user accounts centrally.
- Support account activation, suspension and deactivation.
- Support secure access and refresh sessions.
- Record relevant authentication and security events.
- Apply centralized authorization on the backend.

### FR-02: Role-Based Access Control
The system shall:
- Provide role-based permissions.
- Support granular permissions for modules and actions.
- Restrict records according to role, assignment and organizational scope.
- Support controlled delegation.
- Prevent users from approving their own restricted requests.
- Maintain an auditable record of access-sensitive actions.

### FR-03: Student Information
The system shall:
- Maintain a centralized student profile.
- Store guardian and emergency contact information.
- Manage student documents.
- Generate unique student identifiers.
- Maintain enrollment and academic history.
- Support class and section allocation.
- Support promotion, transfer, withdrawal and completion workflows.
- Maintain student status history.

### FR-04: Admissions
The system shall:
- Manage admission inquiries.
- Record applications.
- Store submitted documents.
- Track application progress.
- Support admission tests and interviews where configured.
- Allow authorized staff to recommend admission decisions.
- Convert approved applications into student records.
- Maintain an admissions audit trail.

### FR-05: Staff and Human Resources
The system shall:
- Maintain staff profiles.
- Store employment information.
- Manage departments and designations.
- Maintain teacher qualifications and subject expertise.
- Manage teacher assignments.
- Record staff attendance.
- Manage leave requests and balances.
- Record workload and schedules.
- Support performance and training records.
- Maintain employment lifecycle history.

### FR-06: Attendance
The system shall:
- Record student attendance.
- Record staff attendance.
- Support daily and period-wise attendance.
- Support configured attendance statuses.
- Manage corrections through authorized workflows.
- Integrate attendance with student and staff leave records.
- Provide attendance summaries and reports.
- Support controlled offline capture where technically appropriate.

### FR-07: Timetable and Scheduling
The system shall:
- Configure academic periods and breaks.
- Allocate subjects to classes and sections.
- Allocate teachers.
- Allocate rooms and facilities.
- Detect scheduling conflicts.
- Support teacher workload checks.
- Publish approved timetables.
- Maintain timetable revision history.
- Provide role-appropriate timetable views.

### FR-08: Academic Management
The system shall:
- Manage academic years and terms.
- Manage classes, sections and subjects.
- Manage syllabus and academic plans.
- Support lesson planning.
- Support homework and assignments.
- Track academic progress.
- Support teacher and student academic views.

### FR-09: Examination Management
The system shall:
- Create examination sessions.
- Configure examination schedules.
- Manage student eligibility.
- Manage seating and invigilation.
- Collect and verify marks.
- Support result calculation using configured grading rules.
- Generate report cards and DMCs.
- Control result publication.
- Protect finalized examination records.

### FR-10: Finance and Fees
The system shall:
- Configure fee categories and schedules.
- Generate student fee challans.
- Record payments.
- Maintain student fee ledgers.
- Track outstanding balances.
- Manage approved concessions and adjustments.
- Record expenses.
- Support cash and bank account records.
- Provide financial reports.
- Maintain transaction history and audit records.

### FR-11: Library
The system shall:
- Manage books and catalogue records.
- Manage physical copy inventory.
- Support barcodes and QR codes.
- Manage issue, return and renewal.
- Track reservations and overdue items.
- Record damage and loss.
- Provide library reports.

### FR-12: Transport
The system shall:
- Manage vehicles and drivers.
- Manage routes and stops.
- Allocate students to routes.
- Track transport capacity.
- Record vehicle maintenance and safety information.
- Manage transport-related incidents.
- Support authorized parent communication.

### FR-13: Notifications
The system shall provide:
- In-app notifications.
- Email notifications.
- Push notifications.
- WhatsApp Business integration where approved and available.
- Configurable templates.
- Delivery status tracking where supported.
- User notification preferences.

### FR-14: Document Management
The system shall:
- Store authorized documents securely.
- Support document categories.
- Apply access permissions.
- Maintain relevant document metadata.
- Support controlled downloads and exports.
- Record important document actions.

### FR-15: Dashboards and Reporting
The system shall:
- Provide role-specific dashboards.
- Display authorized information only.
- Support date filters.
- Provide relevant operational indicators.
- Generate reports.
- Support PDF and Excel exports where appropriate.
- Record sensitive report exports.

### FR-16: AI Assistant
The system shall:
- Accept natural-language questions.
- Retrieve information only within the user's permissions.
- Explain reports and trends using available data.
- Summarize authorized records.
- Assist with routine administrative tasks.
- Suggest actions and identify potential issues.
- Require authorization and confirmation for permitted record-changing actions.
- Never independently approve restricted decisions.

---

## 7. Non-Functional Requirements

### Security
- Centralized backend authorization.
- Secure password hashing using Argon2id.
- Encrypted communication using HTTPS.
- Secure token and session management.
- Configurable MFA.
- Audit logging.
- Secure document storage.
- Protection against common application vulnerabilities.

### Performance Targets
- Support approximately 200 concurrent users.
- API response time target: p95 below 500 ms for standard operations.
- Standard dashboard target: below 3 seconds under agreed test conditions.
- Support the expected school population of 500–2,000 students.

### Availability and Recovery
- 99.9% monthly availability.
- Recovery Point Objective (RPO): 15 minutes.
- Recovery Time Objective (RTO): 4 hours.

### Usability
- Responsive interface.
- Consistent design system.
- Accessible contrast and readable typography.
- Clear validation and error messages.
- Support for light, dark and system themes.
- Liquid Glass aesthetic across the product.

### Maintainability
- Modular backend architecture.
- Reusable frontend components.
- Automated tests.
- API documentation.
- Version-controlled database migrations.
- Code review and CI checks.

---

## 8. Proposed Technology Stack

| Layer | Technology |
| :--- | :--- |
| **Frontend** | Flutter and Dart |
| **State management** | Provider |
| **Backend** | Node.js, NestJS, TypeScript |
| **API** | REST, JSON, OpenAPI |
| **Database** | PostgreSQL 16+ |
| **ORM** | Prisma |
| **Cache** | Redis |
| **Background jobs** | BullMQ |
| **Real-time** | WebSockets |
| **Object storage** | S3-compatible private storage |
| **Authentication** | Secure access/refresh tokens, Argon2id |
| **Containers** | Docker |
| **CI/CD** | GitHub Actions |
| **Monitoring** | OpenTelemetry, Sentry, Prometheus, Grafana, Loki |
| **Testing** | Flutter Test, Jest, Supertest, Playwright, k6 |

---

## 9. External Integrations

Potential integrations include:
- WhatsApp Business Cloud API
- Email provider
- Firebase Cloud Messaging
- Payment providers
- Bank services where supported
- Google Maps
- Barcode and QR libraries
- PDF and Excel generation
- AI model provider

All integrations require configuration, credential protection, provider approval where applicable and failure-handling procedures.

---

## 10. Product Success Criteria

The product will be considered ready for an initial production release when:
1. All approved critical workflows work end-to-end.
2. Backend authorization is enforced and tested.
3. Core student and staff records are reliable.
4. Attendance and academic workflows pass acceptance tests.
5. Examination and financial records have appropriate controls.
6. Dashboards show permission-filtered data.
7. Audit logs capture required sensitive actions.
8. Backup and restore procedures are tested.
9. Critical security issues are resolved.
10. User acceptance testing is completed.
11. Deployment and rollback procedures are documented.
12. Formal institutional approval is obtained.

---

## 11. Constraints and Assumptions

- The project starts from scratch.
- One campus is in the initial scope.
- Primary and secondary education are supported.
- Actual school policies must be confirmed by authorized institutional representatives.
- Approval thresholds must be configurable.
- AI capabilities depend on provider availability, cost and privacy controls.
- iOS native builds require access to macOS tooling.
- No feature should be marked implemented merely because it is documented.

---

## 12. Risks

- Incomplete school policy information.
- Incorrect or inconsistent initial data.
- Unauthorized access to sensitive records.
- Integration provider outages.
- AI-generated incorrect interpretations.
- Scope expansion.
- Poor performance under real-world usage.
- Inadequate staff training.
- Insufficient backup and recovery testing.

---

## 13. Governance

Requirements changes must be documented, reviewed, approved and reflected in the relevant project documents.

No institutional policy, financial threshold, grading formula or legal requirement should be invented by developers or AI assistants.

---

## 14. Current Project Status

**Status:** Documentation and planning.

The project is a greenfield initiative. Requirements and proposed architecture have been documented, but implementation, testing, deployment and institutional acceptance must be completed separately.
