# Student Counselling, Guidance, Mentoring and Wellbeing Support Package (Batch 36)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & student wellbeing governance baseline  

---

## 1. Purpose

This directory defines the school-based student counselling, guidance, mentoring, career pathway advice, wellbeing activity programmes, confidential session administration, external specialist referrals, and non-clinical AI guardrails for Govt. Central Model School, Lahore.

**Non-Clinical Boundary:** The Wellbeing module is an administrative and support-coordination platform, not a medical or mental-health treatment system. It does not diagnose students, generate mental-health risk scores, or replace qualified professional human care.

---

## 2. Document Package Index

1. [01-architecture-and-module-boundaries.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/architecture/01-architecture-and-module-boundaries.md) — Architecture & Module Boundaries (WEL-ARCH-001)
2. [02-governance-roles-and-responsibilities.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/governance/02-governance-roles-and-responsibilities.md) — Governance, Roles & Confidentiality Boundaries (WEL-GOV-002)
3. [03-service-policy-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/service-policies/03-service-policy-management.md) — Service Policy Management & Version Control (WEL-POL-003)
4. [04-support-needs-and-referral-categories.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/support-categories/04-support-needs-and-referral-categories.md) — Support Needs & Neutral Referral Categories (WEL-CAT-004)
5. [05-student-support-requests.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/support-requests/05-student-support-requests.md) — Student Self-Referrals & Support Requests (WEL-REQ-005)
6. [06-referral-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/referrals/06-referral-management.md) — Teacher, Staff & Parent Referral Workflows (WEL-REF-006)
7. [07-intake-and-support-planning.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/intake-and-planning/07-intake-and-support-planning.md) — Intake Triage & Student Support Planning (WEL-PLAN-007)
8. [08-appointment-and-session-scheduling.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/appointments/08-appointment-and-session-scheduling.md) — Discrete Appointment Scheduling & Calendar Rules (WEL-SCHED-008)
9. [09-confidential-session-administration.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/confidential-sessions/09-confidential-session-administration.md) — Confidential Session Administration & Privacy Limits (WEL-SESS-009)
10. [10-student-guidance-and-educational-counselling.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/educational-guidance/10-student-guidance-and-educational-counselling.md) — Student Educational Guidance & Study Skills (WEL-GUIDE-010)
11. [11-career-and-pathway-guidance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/career-guidance/11-career-and-pathway-guidance.md) — Career Awareness & Educational Pathway Guidance (WEL-PATH-011)
12. [12-mentoring-programme-management.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/mentoring/12-mentoring-programme-management.md) — Mentoring Programme Management & Enrollment (WEL-MENT-012)
13. [13-mentor-assignment-and-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/mentoring/13-mentor-assignment-and-governance.md) — Mentor Eligibility & Relationship Governance (WEL-MGOV-013)
14. [14-wellbeing-programmes-and-activities.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/wellbeing-programmes/14-wellbeing-programmes-and-activities.md) — Student Wellbeing Programmes & Workshops (WEL-PROG-014)
15. [15-parent-and-guardian-coordination.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/parent-coordination/15-parent-and-guardian-coordination.md) — Parent Coordination & Verified Relationship Scope (WEL-PAR-015)
16. [16-external-professional-referrals.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/external-referrals/16-external-professional-referrals.md) — External Specialist Referrals & Consent Tracking (WEL-EXT-016)
17. [17-support-plans-and-follow-up.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/support-plans/17-support-plans-and-follow-up.md) — Support Plan Monitoring & Administrative Follow-up (WEL-FOL-017)
18. [18-safeguarding-and-urgent-support.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/safeguarding/18-safeguarding-and-urgent-support.md) — Safeguarding Escalation & Urgent Support Coordination (WEL-SAFE-018)
19. [19-confidential-records-and-documents.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/confidential-records/19-confidential-records-and-documents.md) — Confidential Records & Private S3 Storage (WEL-DOC-019)
20. [20-wellbeing-dashboards-and-analytics.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/analytics/20-wellbeing-dashboards-and-analytics.md) — Privacy-Preserving Dashboards & Aggregate Analytics (WEL-ANL-020)
21. [21-ai-assistance-and-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/ai-governance/21-ai-assistance-and-governance.md) — AI Assistance Guardrails & Non-Diagnostic Limits (WEL-AI-021)
22. [22-notifications-and-communication.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/notifications/22-notifications-and-communication.md) — Discreet Notifications & Neutral Preview Wording (WEL-COMM-022)
23. [23-privacy-security-and-audit.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/security-and-privacy/23-privacy-security-and-audit.md) — Record-Level Access Control, Security & Audit Logging (WEL-SEC-023)
24. [24-user-experience-and-student-portal.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/ui-ux/24-user-experience-and-student-portal.md) — Liquid Glass UI, Accessibility & Student Self-Service (WEL-UX-024)
25. [25-database-schema-and-data-dictionary.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/database/25-database-schema-and-data-dictionary.md) — Database Schema & Prisma Entity Dictionary (WEL-DB-025)
26. [26-apis-events-and-integrations.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/api/26-apis-events-and-integrations.md) — REST APIs (`/api/v1/wellbeing/`) & Domain Events (WEL-INT-026)
27. [27-testing-registers-and-acceptance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/testing/27-testing-registers-and-acceptance.md) — Master Registers, Operational Templates & QA Scenarios (WEL-QA-027)
28. [28-antigravity-master-implementation-prompt.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-counselling-and-wellbeing/prompts/28-antigravity-master-implementation-prompt.md) — Antigravity Master Execution Prompt
