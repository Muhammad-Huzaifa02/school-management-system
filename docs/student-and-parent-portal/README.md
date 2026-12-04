# Student and Parent Portal, Self-Service and Digital Engagement Package (Batch 21)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification baseline  

---

## 1. Purpose

This directory defines the digital self-service experiences for students and parents/guardians across Flutter Web, Android, iOS, and Windows. It covers dashboards, profile management, academic progress, attendance visibility, timetables, homework, result access, fee transparency, online payments, leave requests, parent-school messaging, library/transport self-service, and AI digital assistants for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [STUDENT-PARENT-PORTAL-ARCHITECTURE.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/architecture/STUDENT-PARENT-PORTAL-ARCHITECTURE.md) — Student and Parent Portal Architecture (SPP-ARCH-001)
2. [STUDENT-PARENT-IDENTITY-AND-ACCESS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/architecture/STUDENT-PARENT-IDENTITY-AND-ACCESS.md) — Student & Parent Identity, Roles & Access Control (SPP-IAM-002)
3. [STUDENT-PORTAL-REQUIREMENTS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/student/STUDENT-PORTAL-REQUIREMENTS.md) — Student Portal Functional Requirements (SPP-STU-003)
4. [PARENT-PORTAL-REQUIREMENTS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/parent/PARENT-PORTAL-REQUIREMENTS.md) — Parent/Guardian Portal Functional Requirements (SPP-PAR-004)
5. [PORTAL-DASHBOARD-AND-NAVIGATION.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/ux/PORTAL-DASHBOARD-AND-NAVIGATION.md) — Dashboard & Liquid Glass Navigation (SPP-UX-005)
6. [PORTAL-UX-ACCESSIBILITY-AND-OFFLINE.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/ux/PORTAL-UX-ACCESSIBILITY-AND-OFFLINE.md) — Portal UX, WCAG 2.2 AA Accessibility & Offline Caching (SPP-UX-024)
7. [STUDENT-PROFILE-MANAGEMENT.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/profiles/STUDENT-PROFILE-MANAGEMENT.md) — Student Profile & Personal Info Management (SPP-PROFILE-006)
8. [PARENT-GUARDIAN-RELATIONSHIPS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/profiles/PARENT-GUARDIAN-RELATIONSHIPS.md) — Parent/Guardian Profile & Family Relationships (SPP-REL-007)
9. [ACADEMIC-PROGRESS-AND-GRADES.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/academics/ACADEMIC-PROGRESS-AND-GRADES.md) — Academic Progress, Grades & Performance Transparency (SPP-ACA-008)
10. [ATTENDANCE-VISIBILITY-AND-NOTIFICATIONS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/academics/ATTENDANCE-VISIBILITY-AND-NOTIFICATIONS.md) — Attendance Visibility & Absence Alerts (SPP-ATT-009)
11. [TIMETABLE-AND-SCHOOL-CALENDAR.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/academics/TIMETABLE-AND-SCHOOL-CALENDAR.md) — Timetable, School Calendar & Exam Schedules (SPP-CAL-010)
12. [HOMEWORK-AND-LEARNING-RESOURCES.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/academics/HOMEWORK-AND-LEARNING-RESOURCES.md) — Homework, Assignments & Learning Resources (SPP-LRN-011)
13. [RESULTS-AND-REPORT-CARD-ACCESS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/academics/RESULTS-AND-REPORT-CARD-ACCESS.md) — Examination Results & PDF Report Card Access (SPP-EXAM-012)
14. [FEE-TRANSPARENCY-AND-ACCOUNT-STATEMENTS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/finance/FEE-TRANSPARENCY-AND-ACCOUNT-STATEMENTS.md) — Fee Transparency, Challans & Account Statements (SPP-FIN-013)
15. [ONLINE-PAYMENTS-AND-RECEIPTS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/finance/ONLINE-PAYMENTS-AND-RECEIPTS.md) — Online Payments, Provider Webhooks & Receipts (SPP-PAY-014)
16. [LEAVE-AND-ONLINE-REQUESTS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/requests/LEAVE-AND-ONLINE-REQUESTS.md) — Student Leave Applications & Online Requests (SPP-REQ-015)
17. [PARENT-SCHOOL-COMMUNICATION.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/communication/PARENT-SCHOOL-COMMUNICATION.md) — Parent-School Communication & Department Messaging (SPP-COM-016)
18. [ANNOUNCEMENTS-AND-CIRCULARS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/communication/ANNOUNCEMENTS-AND-CIRCULARS.md) — Official Announcements, Notices & Circulars (SPP-NEWS-017)
19. [PORTAL-NOTIFICATION-MANAGEMENT.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/communication/PORTAL-NOTIFICATION-MANAGEMENT.md) — Push, Email & WhatsApp Notification Management (SPP-NOTIF-018)
20. [LIBRARY-SELF-SERVICE.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/services/LIBRARY-SELF-SERVICE.md) — Library Self-Service, Search & Circulation Status (SPP-LIB-019)
21. [TRANSPORT-PORTAL-AND-SAFETY-UPDATES.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/services/TRANSPORT-PORTAL-AND-SAFETY-UPDATES.md) — Student Transport Information & Safety Notices (SPP-TRN-020)
22. [EVENTS-AND-PARENT-APPOINTMENTS.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/services/EVENTS-AND-PARENT-APPOINTMENTS.md) — School Events & Parent Meeting Appointment Requests (SPP-EVENT-021)
23. [STUDENT-PARENT-AI-ASSISTANT.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/ai/STUDENT-PARENT-AI-ASSISTANT.md) — Student/Parent AI Assistant & Help Center (SPP-AI-022)
24. [PORTAL-SECURITY-AND-CHILD-SAFETY.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/security/PORTAL-SECURITY-AND-CHILD-SAFETY.md) — Portal Security, Child Safeguarding & Privacy (SPP-SEC-023)
25. [PORTAL-REGISTERS-AND-ACCEPTANCE.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/registers/PORTAL-REGISTERS-AND-ACCEPTANCE.md) — Portal Registers, Templates & Acceptance Tests (SPP-REG-025)
26. [ANTIGRAVITY-STUDENT-PARENT-PORTAL-PROMPT.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/student-and-parent-portal/prompts/ANTIGRAVITY-STUDENT-PARENT-PORTAL-PROMPT.md) — Antigravity Master Execution Prompt
