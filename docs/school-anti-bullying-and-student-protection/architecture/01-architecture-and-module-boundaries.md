# Anti-Bullying and Student Protection Architecture (PROT-ARCH-001)

**File:** `docs/school-anti-bullying-and-student-protection/architecture/01-architecture-and-module-boundaries.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** PROT-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the architecture, privacy boundaries, and integration contracts for the Student Protection, Anti-Bullying, Harassment Prevention, and Peer Conflict Resolution module (`student-protection`).

---

## 2. Student Protection Architecture Diagram

```mermaid
flowchart TD
    A[Student Protection Lead & Student Disclosure Portal] --> B[NestJS Protection REST APIs /api/v1/student-protection/]
    B --> C[Central Identity & Highly Restricted RBAC]
    C --> D[Student Protection Domain Services]
    D --> E[Prisma ORM & PostgreSQL Database - Restricted Schema]
    D --> F[Private S3 Storage - Restricted Evidence & Statements]
    D --> G[Anti-Retaliation & Protection Action Engine]
    D --> H[Transactional Outbox - Protection Domain Events]
    H --> I[Safeguarding, Behaviour & Communication Integration Services]
```

---

## 3. Core Architecture Rules

1. **Category Distinction:** Peer conflict, bullying, harassment, and child safeguarding are distinct categories requiring distinct, human-led workflows.
2. **Confidential Case Isolation:** Case notes, witness statements, and evidence files use record-level access control and private storage.
3. **No Automatic Guilt or Threat Scoring:** Software assists with administrative tracking; it does not determine guilt or issue automated risk scores.
