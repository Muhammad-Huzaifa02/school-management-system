# Development Master Plan

**Project:** Autonomous AI-Powered School Management System  
**Date:** 2026-12-04  
**Status:** Phase 0 Complete — Awaiting Blocking Governance Decisions (SaaS Multi-Tenancy, Institution Branding, Provider vs. Riverpod, Argon2id)

---

## 1. Execution Roadmap (Phases 0–18)

| Phase | Scope | Key Dependencies | Exit Criteria |
|---|---|---|---|
| **0** | Repository & Documentation Audit | — | Audit, Coverage, Dependency Map, Pending Decisions, Master Plan created; blocking ADRs resolved. |
| **1** | Dev Environment & Project Initialization | Phase 0 | Git initialized; NestJS + Flutter + PostgreSQL + Redis + Docker verified; lint/format/CI active. |
| **2** | Core System Foundation | Phase 1 | Tenant/Config foundation, Prisma baseline migration, Decimal precision, Outbox, Health, Swagger, Liquid Glass design system. |
| **3** | Auth & Centralized Access Control | Phase 2 | Argon2id hashing, JWT access + rotating refresh tokens, logout/revocation, RBAC + permission matrix, self-approval block, security tests. |
| **4** | Central Administration & Configuration | Phase 3 | School/Tenant profile, Academic Years/Terms, Classes/Sections/Subjects, Org Units/Departments, Approval Policies. |
| **5** | Centralized Dashboard & Navigation | Phase 4 | Role-scoped `PortalShell`, live backend KPIs (no hardcoded mocks), responsive Liquid Glass dashboards, global search, notifications UI. |
| **6** | Student Information & Admissions | Phase 4–5 | Inquiry → Application → Document Verification → Principal Approval → Enrollment lifecycle, Guardian links, promotion/transfer/withdrawal. |
| **7** | Staff & HR Foundation (incl. Org & Positions) | Phase 4–5 | Staff master records, Departments/Designations, Positions & Establishment baseline, Qualifications, Transfers/Separations, Recruitment handover. |
| **8** | Attendance & Workforce Foundation | Phase 6–7 | Student & Staff attendance, Leave balances/approvals, Duty rosters, Time tracking, Corrections & Reconciliation. |
| **9** | Academic Management & Timetable | Phase 6–8 | Syllabus, Lesson plans, Homework, Conflict-checked Timetable publication, Teacher workload checks. |
| **10** | Examination & Results | Phase 9 | Exam sessions, Date sheets, Eligibility, Marks entry & verification, Configurable grading, Report cards, Result locking & correction workflow. |
| **11** | Finance & Payroll | Phase 6–8, 10 | Fee structures, PKR Challans (`Decimal`), Payments/Receipts, Concessions, Expenses with configurable thresholds, Payroll calculation & GL posting. |
| **12** | Operational Modules | Phase 4–11 | Library, Transport, Inventory/Procurement, Facilities, Health/First Aid, Cafeteria, Events, Security/Visitors, Public Website, Document Management (S3). |
| **13** | Student Support & Institutional Management | Phase 6–11 | Complaints/Grievances, Discipline, Anti-Bullying, Counselling, Inclusive Ed, Clubs, Alumni, Performance, Benefits, Training, Rewards, Offboarding, Workforce Planning (Batch 55). |
| **14** | Notifications & External Integrations | Phase 2–13 | BullMQ workers, Transactional Outbox consumers, WebSockets, Email, WhatsApp Cloud API, FCM, Maps, PDF/Excel exports. |
| **15** | Reporting & Analytics | Phase 6–14 | Live permission-filtered analytical reports across all modules distinguishing actuals vs. forecasts. |
| **16** | AI Assistant & Governed Workflows | Phase 3–15 | Permission-aware tool registry, real DB queries via services, English/Urdu support, confirmation tokens, full AI audit logs. |
| **17** | QA & Security Verification | Phase 1–16 | Jest, Supertest, Flutter Test, Playwright, k6 load tests, RBAC/IDOR penetration tests, backup/restore drills. |
| **18** | Deployment & Production Readiness | Phase 17 | Production Docker/IaC, secrets, Prometheus/Grafana/Loki/Sentry/OTel, runbooks, formal sign-off. |
