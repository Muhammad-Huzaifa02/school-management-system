# Software Requirements Specification (SRS)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Version:** 1.0.0  
**Status:** Approved Requirements Baseline  

---

## 1. Introduction

### 1.1 Purpose
This Software Requirements Specification (SRS) defines the functional, non-functional, security, compliance, and governance requirements for the Autonomous AI-Powered School Management System for Govt. Central Model School, Lahore.

### 1.2 Scope
The system is a multi-platform (Web, Windows, Android, iOS) Modular Monolith application designed to automate school operations across 11 distinct user roles while enforcing strict role-based authority, separation of duties, financial controls, and governed AI integration.

### 1.3 Key Architectural Principles
- **Correctness & Compliance:** Strict enforcement of institutional rules, BISE grading standards, and PKR financial limits.
- **Security & RBAC:** Multi-tenant isolation, Argon2id password hashing, JWT token rotation, and record-level authorization.
- **Governed AI:** AI acts as a supervised assistant with zero bypass of human approval controls or administrative permissions.
- **Liquid Glass UX:** Cohesive, accessible, and high-performance glassmorphic UI across all platforms.

---

## 2. Requirement Specification Modules

The complete requirement specification is partitioned into the following formal specification documents:

1. [User Roles and Actors](file:///docs/requirements/user-roles-and-actors.md) — Definitions, permissions, and boundaries for 11 user portals.
2. [Functional Requirements](file:///docs/requirements/functional-requirements.md) — Module-by-module functional specifications.
3. [Non-Functional Requirements](file:///docs/requirements/non-functional-requirements.md) — Performance, scalability, security, and availability targets.
4. [System-Wide Requirements](file:///docs/requirements/system-wide-requirements.md) — Global constraints, audit logging, and correlation tracking.
5. [Business Rules](file:///docs/requirements/business-rules.md) — Institutional policies, financial thresholds (> PKR 50,000 approvals), and grading rules.
6. [Use Cases](file:///docs/requirements/use-cases.md) — Detailed actor interaction flows.
7. [Assumptions and Constraints](file:///docs/requirements/assumptions-and-constraints.md) — Infrastructure and institutional baseline assumptions.
8. [Acceptance Criteria](file:///docs/requirements/acceptance-criteria.md) — Verification criteria for phase progression.
9. [Requirements Traceability Matrix](file:///docs/requirements/requirements-traceability-matrix.md) — Mapping requirements to implementation modules and tests.
10. [Pending Decisions Log](file:///docs/requirements/pending-decisions.md) — Log of institutional open questions and decision tracking.

---

## 3. Verification & Compliance Sign-Off

- **Phase 0 Requirement Baseline:** Approved and synchronized across all project documentation.
- **Traceability:** Requirements map to NestJS backend endpoints, Prisma database schemas, and Flutter Liquid Glass UI screens.
