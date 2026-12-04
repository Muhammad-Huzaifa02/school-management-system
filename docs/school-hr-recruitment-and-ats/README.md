# School HR Recruitment and Applicant Tracking System (ATS) Package (Batch 41)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & recruitment governance baseline  

---

## 1. Purpose

This directory defines the school recruitment lifecycle: workforce staffing requests, job descriptions, vacancy approvals, candidate registration, CV parsing, applicant tracking pipelines, screening, skill assessments, interview scheduling, interview panels, scorecards, reference verification, hiring approvals, offer management, and onboarding handovers to HR Management for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [01-recruitment-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/architecture/01-recruitment-architecture.md) — Recruitment & ATS Architecture (ATS-ARCH-001)
2. [02-roles-and-permissions.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/governance/02-roles-and-permissions.md) — Governance, Roles & Approval Authority (ATS-GOV-002)
3. [03-workforce-planning.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/governance/03-workforce-planning.md) — Workforce Planning & Staffing Requests (ATS-PLAN-003)
4. [04-job-descriptions.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/governance/04-job-descriptions.md) — Job Descriptions & Eligibility Requirements (ATS-JOB-004)
5. [05-vacancy-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/vacancies/05-vacancy-management.md) — Job Vacancy Creation, Approvals & Publishing (ATS-VAC-005)
6. [06-candidate-registration.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/candidates/06-candidate-registration.md) — Candidate Registration & Profile Management (ATS-CAND-006)
7. [07-application-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/candidates/07-application-management.md) — Job Application Submission & Validation (ATS-APP-007)
8. [08-document-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/candidates/08-document-management.md) — CV, Résumé, Certificates & Private S3 Storage (ATS-DOC-008)
9. [09-recruitment-pipeline.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/applicant-tracking/09-recruitment-pipeline.md) — Applicant Tracking Pipeline & Status Transitions (ATS-PIPE-009)
10. [10-screening-and-shortlisting.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/applicant-tracking/10-screening-and-shortlisting.md) — Applicant Screening & Shortlisting (ATS-SCR-010)
11. [11-assessments.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/applicant-tracking/11-assessments.md) — Practical Assessments & Teaching Demos (ATS-ASSESS-011)
12. [12-interview-scheduling.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/interviews/12-interview-scheduling.md) — Interview Scheduling & Calendar Integration (ATS-SCHED-012)
13. [13-interview-panels.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/interviews/13-interview-panels.md) — Interview Panels & Conflict-of-Interest Management (ATS-PANEL-013)
14. [14-candidate-evaluation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/interviews/14-candidate-evaluation.md) — Candidate Evaluation & Structured Scorecards (ATS-EVAL-014)
15. [15-candidate-verification.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/verification-and-selection/15-candidate-verification.md) — Qualification, Experience & Reference Verification (ATS-VER-015)
16. [16-hiring-approval.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/verification-and-selection/16-hiring-approval.md) — Selection Recommendations & Hiring Approvals (ATS-DEC-016)
17. [17-employment-offers.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/offers-and-onboarding/17-employment-offers.md) — Employment Offer Letters & Candidate Acceptance (ATS-OFFER-017)
18. [18-recruitment-communication.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/offers-and-onboarding/18-recruitment-communication.md) — Candidate Correspondence & Notification Templates (ATS-COMM-018)
19. [19-hr-handover.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/offers-and-onboarding/19-hr-handover.md) — Pre-Employment Checks & HR Employee Creation Handover (ATS-HO-019)
20. [20-employee-onboarding.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/offers-and-onboarding/20-employee-onboarding.md) — Orientation, Induction & Onboarding Task Roster (ATS-ONB-020)
21. [21-data-retention.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/records-and-analytics/21-data-retention.md) — Candidate Data Retention & Disposal (ATS-RET-021)
22. [22-recruitment-analytics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/records-and-analytics/22-recruitment-analytics.md) — Recruitment Dashboards, Pipeline KPIs & Time-to-Fill Analytics (ATS-ANL-022)
23. [23-ai-recruitment-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/ai-governance/23-ai-recruitment-governance.md) — Non-Autonomous AI Assistance & CV Parsing Limits (ATS-AI-023)
24. [24-recruitment-security.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/security-and-privacy/24-recruitment-security.md) — Security Controls, Candidate Privacy & Audit Logging (ATS-SEC-024)
25. [25-recruitment-ux.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/user-experience/25-recruitment-ux.md) — Liquid Glass Workspaces, Candidate Portal & Accessibility (ATS-UX-025)
26. [26-database-api-events.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/database-and-api/26-database-api-events.md) — Database Schema, REST APIs (`/api/v1/recruitment/`) & Events (ATS-INT-026)
27. [27-testing-and-acceptance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/testing/27-testing-and-acceptance.md) — Master Registers, Operational Templates & UAT Framework (ATS-QA-027)
28. [28-antigravity-implementation-prompt.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-hr-recruitment-and-ats/prompts/28-antigravity-implementation-prompt.md) — Antigravity Master Execution Prompt
