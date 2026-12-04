# School Staff Payroll, Salary Management and Employee Compensation Package (Batch 44)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & payroll governance baseline  

---

## 1. Purpose

This directory defines the complete school staff payroll and compensation system: salary structures, pay scales, effective-dated employee salary profiles, monthly payroll calendars, attendance & leave input snapshots, basic salary & allowances, deductions & recoveries, overtime calculations, bonuses, calculation engine rules, multi-level review approvals, Finance ledger posting, payslip generation, payment batch reconciliation, off-cycle payroll corrections, tax records, and non-autonomous AI guardrails for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [01-payroll-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/architecture/01-payroll-architecture.md) — Payroll Architecture & Module Boundaries (PAY-ARCH-001)
2. [02-roles-and-permissions.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/governance/02-roles-and-permissions.md) — Governance, Roles & Segregation of Duties (PAY-GOV-002)
3. [03-salary-structures.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/salary-structures/03-salary-structures.md) — Salary Structures, Grades & Pay Scales (PAY-STRUC-003)
4. [04-employee-salary-profiles.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/employee-salary-profiles/04-employee-salary-profiles.md) — Effective-Dated Salary Profiles & Compensation History (PAY-PROF-004)
5. [05-payroll-periods.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/payroll-periods/05-payroll-periods.md) — Monthly Payroll Calendar & Processing Cycles (PAY-PER-005)
6. [06-attendance-and-leave-inputs.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/attendance-and-leave-inputs/06-attendance-and-leave-inputs.md) — Attendance & Leave Input Snapshots (PAY-INP-006)
7. [07-earnings-and-allowances.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/earnings-and-allowances/07-earnings-and-allowances.md) — Basic Salary & Approved Allowances Catalogue (PAY-EARN-007)
8. [08-deductions-and-recoveries.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/deductions-and-recoveries/08-deductions-and-recoveries.md) — Deductions, Recoveries & Unpaid Leave Adjustments (PAY-DED-008)
9. [09-overtime-and-additional-duties.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/overtime-and-additional-duties/09-overtime-and-additional-duties.md) — Overtime Claims & Additional Duty Compensation (PAY-OT-009)
10. [10-bonuses-and-incentives.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/bonuses-and-incentives/10-bonuses-and-incentives.md) — Approved Bonuses, Incentives & Awards (PAY-BONUS-010)
11. [11-calculation-engine.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/calculation-engine/11-calculation-engine.md) — Deterministic Calculation Engine & Validation (PAY-ENG-011)
12. [12-payroll-approvals.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/approvals/12-payroll-approvals.md) — Multi-Level Review, Authorization & Variances (PAY-APP-012)
13. [13-finance-integration.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/finance-integration/13-finance-integration.md) — Journal Posting & Finance Ledger Integration (PAY-FIN-013)
14. [14-payslip-generation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/payslips/14-payslip-generation.md) — Payslip Generation & Employee Self-Service (PAY-SLIP-014)
15. [15-payments-and-reconciliation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/payments-and-reconciliation/15-payments-and-reconciliation.md) — Salary Payment Batches & Bank Reconciliation (PAY-BANK-015)
16. [16-corrections-and-off-cycle.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/corrections-and-off-cycle/16-corrections-and-off-cycle.md) — Payroll Reversals, Corrections & Off-Cycle Runs (PAY-CORR-016)
17. [17-employee-lifecycle-events.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/employee-lifecycle/17-employee-lifecycle-events.md) — HR Lifecycle Events & Final Settlement (PAY-LIFE-017)
18. [18-tax-and-statutory-records.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/tax-and-statutory-records/18-tax-and-statutory-records.md) — Configurable Tax Rules & Statutory Records (PAY-TAX-018)
19. [19-advances-and-loans.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/employee-portal/19-advances-and-loans.md) — Employee Advances, Loans & Recovery Schedules (PAY-LOAN-019)
20. [20-reports-and-analytics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/reports-and-analytics/20-reports-and-analytics.md) — Payroll Registers, Analytics & Executive Dashboards (PAY-ANL-020)
21. [21-employee-portal.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/employee-portal/21-employee-portal.md) — Employee Self-Service Payroll Portal (PAY-PORTAL-021)
22. [22-payroll-notifications.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/notifications/22-payroll-notifications.md) — Privacy-Safe Notifications & Payslip Alerts (PAY-COMM-022)
23. [23-ai-payroll-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/ai-governance/23-ai-payroll-governance.md) — Non-Autonomous AI Administrative Guardrails (PAY-AI-023)
24. [24-payroll-security-and-privacy.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/security-and-privacy/24-payroll-security-and-privacy.md) — Security Controls, Bank Privacy & Audit Logs (PAY-SEC-024)
25. [25-payroll-ux.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/architecture/25-payroll-ux.md) — Liquid Glass Workspaces & WCAG 2.2 AA Accessibility (PAY-UX-025)
26. [26-database-api-events.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/database-and-api/26-database-api-events.md) — Database Schema, REST APIs (`/api/v1/payroll/`) & Events (PAY-INT-026)
27. [27-testing-and-acceptance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/testing-and-acceptance/27-testing-and-acceptance.md) — Master Registers, Operational Templates & UAT (PAY-QA-027)
28. [28-antigravity-payroll-implementation-prompt.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-payroll-and-compensation/prompts/28-antigravity-payroll-implementation-prompt.md) — Antigravity Master Execution Prompt
