# School Staff Benefits, Insurance, Provident Fund, Pension, Gratuity and Retirement Package (Batch 45)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & benefits governance baseline  

---

## 1. Purpose

This directory defines the school staff benefits and retirement system: employee benefits policy categories, eligibility frameworks, entitlement records, scheme enrollments, employer & employee contribution management, provident fund accounts, pension scheme administration, gratuity calculation & settlement, group life & health insurance, claim reimbursements, employee welfare programs, financial assistance, retirement planning, final benefit assessments, Finance/Payroll integrations, and non-autonomous AI guardrails for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [01-staff-benefits-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/architecture/01-staff-benefits-architecture.md) — Staff Benefits Architecture & Module Boundaries (BEN-ARCH-001)
2. [02-benefits-governance-and-roles.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/governance/02-benefits-governance-and-roles.md) — Governance, Roles & Segregation of Duties (BEN-GOV-002)
3. [03-benefit-policies-and-categories.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/benefit-policies/03-benefit-policies-and-categories.md) — Benefit Policy Categories & Eligibility Framework (BEN-POL-003)
4. [04-employee-benefits-profiles.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/employee-profiles/04-employee-benefits-profiles.md) — Employee Benefit Profiles & Entitlement Records (BEN-PROF-004)
5. [05-benefits-enrollment-and-elections.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/enrollment/05-benefits-enrollment-and-elections.md) — Benefits Enrollment & Employee Elections (BEN-ENR-005)
6. [06-contributions-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/contributions/06-contributions-management.md) — Employer & Employee Contributions Management (BEN-CONTR-006)
7. [07-provident-fund-administration.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/provident-fund/07-provident-fund-administration.md) — Provident Fund Administration & Member Ledgers (BEN-PF-007)
8. [08-pension-scheme-administration.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/pension/08-pension-scheme-administration.md) — Pension Scheme Administration & Retirement Benefits (BEN-PEN-008)
9. [09-gratuity-calculation-and-settlement.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/gratuity/09-gratuity-calculation-and-settlement.md) — Gratuity Eligibility, Calculations & Settlement (BEN-GRAT-009)
10. [10-insurance-and-group-coverage.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/insurance/10-insurance-and-group-coverage.md) — Employee Group Health & Life Insurance (BEN-INS-010)
11. [11-insurance-enrollment-and-beneficiaries.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/insurance/11-insurance-enrollment-and-beneficiaries.md) — Dependant Enrollment & Beneficiary Nominations (BEN-BENEF-011)
12. [12-insurance-claims-and-reimbursements.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/insurance-claims/12-insurance-claims-and-reimbursements.md) — Insurance Claims & Reimbursement Tracking (BEN-CLAIM-012)
13. [13-employee-welfare-programmes.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/employee-welfare/13-employee-welfare-programmes.md) — Employee Welfare Programmes & Assistance (BEN-WEL-013)
14. [14-employee-financial-assistance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/financial-assistance/14-employee-financial-assistance.md) — Emergency Support & Financial Grants (BEN-FIN-014)
15. [15-retirement-planning-and-eligibility.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/retirement-planning/15-retirement-planning-and-eligibility.md) — Retirement Planning, Eligibility & Milestones (BEN-RET-015)
16. [16-retirement-applications-and-exit.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/retirement-applications/16-retirement-applications-and-exit.md) — Retirement Applications & Exit Clearance (BEN-EXIT-016)
17. [17-final-benefits-settlement.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/final-settlement/17-final-benefits-settlement.md) — Final Benefits Assessment & Retirement Settlement (BEN-SETTL-017)
18. [18-separation-benefit-events.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/final-settlement/18-separation-benefit-events.md) — Separation Events (Resignation, Termination, Death) (BEN-SEP-018)
19. [19-benefit-calculations-engine.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/calculations/19-benefit-calculations-engine.md) — Benefit Valuation & Calculation Rule Engine (BEN-CALC-019)
20. [20-finance-and-payroll-integration.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/finance-and-payroll-integration/20-finance-and-payroll-integration.md) — Finance Ledger & Payroll Deduction Integration (BEN-INT-020)
21. [21-employee-benefits-portal.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/employee-portal/21-employee-benefits-portal.md) — Employee Benefits Self-Service Portal (BEN-PORTAL-021)
22. [22-benefits-notifications-and-statements.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/notifications/22-benefits-notifications-and-statements.md) — Benefits Statements & Privacy Notifications (BEN-COMM-022)
23. [23-benefits-reports-and-analytics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/analytics/23-benefits-reports-and-analytics.md) — Benefits Dashboards, KPIs & Executive Reports (BEN-ANL-023)
24. [24-ai-benefits-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/ai-governance/24-ai-benefits-governance.md) — Non-Autonomous AI Administrative Guardrails (BEN-AI-024)
25. [25-benefits-security-and-privacy.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/security-and-privacy/25-benefits-security-and-privacy.md) — Record-Level Security, Privacy & Audit Logs (BEN-SEC-025)
26. [26-database-api-and-events.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/database-and-api/26-database-api-and-events.md) — Database Schema, REST APIs (`/api/v1/benefits/`) & Events (BEN-DB-026)
27. [27-testing-and-acceptance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/testing-and-acceptance/27-testing-and-acceptance.md) — Master Registers, Operational Templates & UAT (BEN-QA-027)
28. [28-antigravity-implementation-prompt.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-staff-benefits-and-retirement/prompts/28-antigravity-implementation-prompt.md) — Antigravity Master Execution Prompt
