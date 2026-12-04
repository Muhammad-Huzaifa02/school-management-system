# School Staff Leave and Workforce Availability Management Package (Batch 43)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & leave/workforce governance baseline  

---

## 1. Purpose

This directory defines the staff leave and workforce availability system: leave policies, leave type entitlements, accrual ledgers, employee self-service applications, approval workflows, leave duration calculations, holiday calendars, supporting documents, unplanned absence tracking, workforce availability dashboards, substitute teacher coverage allocation, return-to-work coordination, and AI guardrails for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [01-leave-management-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/architecture/01-leave-management-architecture.md) — Staff Leave Architecture & Boundaries (LEV-ARCH-001)
2. [02-leave-governance-and-roles.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/governance/02-leave-governance-and-roles.md) — Governance, Roles & Delegated Approvals (LEV-GOV-002)
3. [03-leave-policies-and-types.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/governance/03-leave-policies-and-types.md) — Leave Policies, Types & Versioned Eligibility Rules (LEV-POL-003)
4. [04-leave-entitlement-and-balances.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/leave-balances/04-leave-entitlement-and-balances.md) — Entitlements, Accruals & Transaction Ledger (LEV-BAL-004)
5. [05-leave-application-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/applications/05-leave-application-management.md) — Leave Submissions & Employee Self-Service (LEV-APP-005)
6. [06-leave-approval-workflows.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/approvals/06-leave-approval-workflows.md) — Approval Workflows & Escalations (LEV-APP-006)
7. [07-leave-amendments-and-cancellations.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/applications/07-leave-amendments-and-cancellations.md) — Amendments, Cancellations & Balance Reversals (LEV-CHG-007)
8. [08-leave-duration-calculation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/leave-balances/08-leave-duration-calculation.md) — Working-Day & Partial-Day Calculation Engine (LEV-CALC-008)
9. [09-holiday-calendar-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/calendar/09-holiday-calendar-management.md) — School Holiday Calendars & Working-Day Schedules (LEV-HOL-009)
10. [10-leave-document-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/documents/10-leave-document-management.md) — Supporting Documents & Restricted Evidence Storage (LEV-DOC-010)
11. [11-absence-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/absence/11-absence-management.md) — Unplanned Absence Tracking & Attendance Reconciliation (LEV-ABS-011)
12. [12-emergency-leave-and-absence-escalation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/absence/12-emergency-leave-and-absence-escalation.md) — Emergency Leave & Urgent Notifications (LEV-EMG-012)
13. [13-workforce-availability-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/workforce/13-workforce-availability-management.md) — Workforce Availability & Conflict Detection (LEV-AVAIL-013)
14. [14-substitute-coverage-requests.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/substitute-teachers/14-substitute-coverage-requests.md) — Substitute Teacher Coverage Requests (LEV-SUB-014)
15. [15-substitute-eligibility-and-suitability.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/substitute-teachers/15-substitute-eligibility-and-suitability.md) — Substitute Teacher Eligibility & Subject Suitability (LEV-QUAL-015)
16. [16-substitute-matching-and-allocation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/substitute-teachers/16-substitute-matching-and-allocation.md) — Substitute Matching & Allocation Workflows (LEV-MATCH-016)
17. [17-substitute-workload-and-conflict-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/substitute-teachers/17-substitute-workload-and-conflict-management.md) — Timetable Conflict Checks & Substitute Workload Limits (LEV-WORK-017)
18. [18-substitute-assignment-handover.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/substitute-teachers/18-substitute-assignment-handover.md) — Substitute Confirmation & Lesson Plan Handover (LEV-HO-018)
19. [19-non-teaching-staff-coverage.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/workforce/19-non-teaching-staff-coverage.md) — Non-Teaching Staff Temporary Duty Coverage (LEV-NONTEACH-019)
20. [20-return-to-work-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/return-to-work/20-return-to-work-management.md) — Return-to-Work Administration & Extension Tracking (LEV-RET-020)
21. [21-leave-and-availability-calendar.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/portals/21-leave-and-availability-calendar.md) — Privacy-Preserving Team Availability Calendar (LEV-CAL-021)
22. [22-leave-notifications.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/notifications/22-leave-notifications.md) — Leave Notifications & Privacy-Safe Previews (LEV-COMM-022)
23. [23-leave-reports-and-analytics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/analytics/23-leave-reports-and-analytics.md) — Leave Reports & Workforce Analytics (LEV-ANL-023)
24. [24-leave-and-workforce-ai-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/ai-governance/24-leave-and-workforce-ai-governance.md) — Non-Autonomous AI Administrative Guardrails (LEV-AI-024)
25. [25-leave-security-and-privacy.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/security-and-privacy/25-leave-security-and-privacy.md) — Security Controls, Privacy & Transactional Audit Logs (LEV-SEC-025)
26. [26-leave-database-api-events.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/database/26-leave-database-api-events.md) — Database Schema, REST APIs (`/api/v1/leave/`) & Domain Events (LEV-INT-026)
27. [27-leave-qa-and-acceptance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/testing/27-leave-qa-and-acceptance.md) — Master Registers, Operational Templates & UAT Framework (LEV-QA-027)
28. [28-antigravity-implementation-prompt.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-leave-and-workforce-availability/prompts/28-antigravity-implementation-prompt.md) — Antigravity Master Execution Prompt
