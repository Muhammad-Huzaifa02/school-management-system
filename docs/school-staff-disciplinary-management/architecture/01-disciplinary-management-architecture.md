# Staff Disciplinary Management Architecture and Module Boundaries (DISC-ARCH-001)

**File:** `docs/school-staff-disciplinary-management/architecture/01-disciplinary-management-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** DISC-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the technical architecture, component boundaries, and module integrations for the Staff Disciplinary Management System (`StaffDisciplinaryModule`).

---

## 2. Disciplinary Architecture Diagram

```mermaid
flowchart TD
    A[HR Disciplinary Lead & Employee Portal UI] --> B[NestJS Disciplinary REST APIs /api/v1/staff-disciplinary/]
    B --> C[Central Identity & Case-Level RBAC Authorization]
    C --> D[Staff Disciplinary Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Disciplinary Case Schema]
    D --> F[Private S3 Storage - Restricted Evidence & Show-Cause Docs]
    D --> G[Conflict Check & Investigation Milestone Tracker]
    D --> H[Transactional Outbox - Disciplinary Domain Events]
    H --> I[HR Status Updates & Employment Separation Integration Services]
```

---

## 3. Core Architecture Rules

1. **Separation of Investigation & Decision Authority:** The investigator compiles factual findings and evidence; the authorized decision-maker independently evaluates recommendations and renders final decisions.
2. **Grievance & Safeguarding Boundaries:** Employee grievances route to Staff Grievance; student safety concerns route to Student Protection.
3. **No Autonomous AI Disciplinary Outcomes:** AI tools assist exclusively with drafting notice templates and formatting agendas. AI is strictly prohibited from determining guilt, scoring credibility, or assigning sanctions.
