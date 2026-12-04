# System Architecture

**File:** `docs/architecture/01-system-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define the complete technical structure of the Autonomous AI-Powered School Management System.

---

## 2. Architectural Style

The initial architecture shall use a **Modular Monolith**.

The backend will operate as one deployable application containing independently organized business modules.

This approach provides:
- Clear separation of responsibilities.
- Easier development and deployment.
- Centralized transaction management.
- Simpler operational monitoring.
- Future extraction opportunities if justified.

Microservices are not part of the initial implementation.

---

## 3. High-Level Architecture

```mermaid
flowchart TB
    U[Users]
    U --> F[Flutter Applications]

    F --> API[REST API / WebSocket]

    API --> B[NestJS Modular Backend]

    B --> AUTH[Identity and RBAC]
    B --> ADM[Administration]
    B --> STD[Student Management]
    B --> HR[Staff and HR]
    B --> ATT[Attendance]
    B --> ACD[Academic Management]
    B --> FIN[Finance]
    B --> LIB[Library]
    B --> TRN[Transport]
    B --> EXM[Examinations]
    B --> AI[AI Services]

    B --> DB[(PostgreSQL)]
    B --> REDIS[(Redis)]
    B --> OBJ[Private Object Storage]

    REDIS --> JOB[Background Workers]
    B --> EXT[External Integrations]
```

---

## 4. Application Layers

### 4.1 Presentation Layer
Flutter applications provide:
- Web interface.
- Windows desktop interface.
- Android interface.
- iOS interface.

The presentation layer handles:
- Navigation.
- UI rendering.
- Form input.
- Client-side validation.
- State management.
- API communication.
- User feedback.

It must not make final authorization decisions.

### 4.2 API Layer
NestJS controllers expose versioned endpoints.

Responsibilities:
- Request validation.
- Authentication checks.
- Authorization checks.
- Request handling.
- Response formatting.
- API documentation.

### 4.3 Application Layer
Application services coordinate use cases.

Examples:
- Enrolling a student.
- Publishing a timetable.
- Recording attendance.
- Generating examination results.
- Recording fee payments.
- Processing approval requests.

### 4.4 Domain Layer
Contains institutional business rules.

Examples:
- Student enrollment rules.
- Attendance correction rules.
- Financial approval rules.
- Examination result finalization rules.
- Library circulation rules.
- Transport allocation rules.

### 4.5 Infrastructure Layer
Contains:
- Database access.
- Redis.
- Queue processing.
- File storage.
- External APIs.
- Email and messaging providers.
- Logging and monitoring.

---

## 5. Core Business Modules

The backend should be organized into modules such as:
1. Identity and Access Management.
2. School Configuration.
3. User and Account Management.
4. Student Information.
5. Admissions and Enrollment.
6. Staff and Human Resources.
7. Attendance.
8. Academic Management.
9. Timetable and Scheduling.
10. Examination Management.
11. Finance and Fee Management.
12. Payroll.
13. Library Management.
14. Transport Management.
15. Notifications.
16. Documents and Records.
17. Approvals and Workflow.
18. Reporting and Analytics.
19. AI Assistant.
20. Audit and Compliance.

Each module owns its business logic and data-access responsibilities.

---

## 6. Module Communication

Modules should communicate through:
- Application service interfaces.
- Explicit domain events.
- Controlled internal contracts.

Avoid:
- Circular dependencies.
- Direct access to another module's internal repositories.
- Duplicate business logic.
- Uncontrolled shared database operations.

---

## 7. Data Ownership

Each module must have documented ownership of its entities.

For example:
- Student module owns student profiles.
- Attendance module owns attendance records.
- Finance module owns financial transactions.
- Examination module owns examination records and finalized results.
- Library module owns catalogue and circulation records.

Other modules may access required information through documented interfaces.

---

## 8. Transaction Management

Use database transactions for operations requiring atomic changes.

Examples:
- Enrollment and class allocation.
- Fee payment and ledger posting.
- Final examination result publication.
- Approval and execution of controlled operations.

External services must not be assumed to participate in PostgreSQL transactions.

Use reliable event/outbox patterns where database changes must trigger external processing.

---

## 9. Cross-Cutting Services

Implement shared services for:
- Authentication.
- Authorization.
- Audit logging.
- Validation.
- Error handling.
- Notifications.
- File management.
- Approval workflows.
- Search.
- Configuration.
- Observability.

---

## 10. Reliability

The system should support:
- Health checks.
- Graceful shutdown.
- Database connection management.
- Retry policies.
- Queue failure handling.
- Backup and restoration.
- Error monitoring.
- Operational alerts.

---

## 11. Scalability

Initial planning should accommodate:
- 500–2,000 students.
- Approximately 200 concurrent users as an initial capacity target.
- Future growth without redesigning the entire system.

These are planning targets and must be validated through load testing.

---

## 12. Architecture Restrictions

- No direct Flutter-to-database connections.
- No secrets inside source code.
- No authorization based only on hidden frontend buttons.
- No uncontrolled cross-module database access.
- No AI-generated direct database mutations.
- No automatic approval of restricted operations.

---

## 13. Acceptance Criteria

The architecture is accepted when:
- Module boundaries are documented.
- Layer responsibilities are clear.
- Data ownership is defined.
- Internal communication rules are established.
- Cross-cutting services are identified.
- Security and reliability requirements are addressed.
