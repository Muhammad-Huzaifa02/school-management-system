# School Website, Public Information Portal, CMS and Online Admissions Package (Batch 26)

**Project:** Autonomous AI-Powered School Management System  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  
**Status:** Technical specification & public portal governance baseline  

---

## 1. Purpose

This directory defines the public-facing school website, Content Management System (CMS), information architecture, public school profile, academic program pages, online admissions inquiry & application handoff, news & circulars, event calendar, downloadable forms, media gallery, SEO metadata, WCAG 2.2 AA accessibility, and security controls for Govt. Central Model School, Lahore.

---

## 2. Document Package Index

1. [website-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/architecture/website-architecture.md) — School Website & Public Portal Architecture (WEB-ARCH-001)
2. [content-governance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/governance/content-governance.md) — Public Website Roles, Permissions & Content Governance (WEB-GOV-002)
3. [sitemap-and-navigation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/information-architecture/sitemap-and-navigation.md) — Website Information Architecture & Sitemap (WEB-NAV-003)
4. [cms-architecture.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/cms/cms-architecture.md) — Content Management System Architecture & Content Types (WEB-CMS-004)
5. [homepage-layout.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/school-information/homepage-layout.md) — Homepage Management, Layout & Content Sections (WEB-HOME-005)
6. [school-profile-and-leadership.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/school-information/school-profile-and-leadership.md) — School Profile, History, Vision & Leadership (WEB-PROF-006)
7. [academic-programs-info.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/school-information/academic-programs-info.md) — Academic Programs, Curriculum & Educational Info Pages (WEB-ACA-007)
8. [public-admissions-info.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/admissions/public-admissions-info.md) — Online Admissions Information & Public Journey (WEB-ADM-008)
9. [online-inquiry-and-leads.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/admissions/online-inquiry-and-leads.md) — Online Admission Inquiry & Lead Management (WEB-INQ-009)
10. [online-application-forms.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/admissions/online-application-forms.md) — Online Admission Application Forms & Secure Handoff (WEB-APP-010)
11. [news-and-achievements.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/news-and-announcements/news-and-achievements.md) — News, Articles & School Achievements (WEB-NEWS-011)
12. [public-notices-and-circulars.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/news-and-announcements/public-notices-and-circulars.md) — Announcements, Circulars & Public Notices (WEB-NOT-012)
13. [events-and-public-calendar.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/events-and-calendar/events-and-public-calendar.md) — Events, Activities & Public School Calendar (WEB-EVT-013)
14. [public-forms-and-downloads.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/forms-and-downloads/public-forms-and-downloads.md) — Digital Forms & Public Download Library (WEB-DOC-014)
15. [image-gallery-and-media.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/media-management/image-gallery-and-media.md) — Image Gallery, Video & Media Asset Management (WEB-MED-015)
16. [public-contact-forms.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/communication/public-contact-forms.md) — Public Contact Forms & Inquiries (WEB-CON-016)
17. [seo-and-structured-data.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/seo/seo-and-structured-data.md) — Search Engine Optimization & Structured Data (WEB-SEO-017)
18. [public-search-discovery.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/seo/public-search-discovery.md) — Public Website Search & Information Discovery (WEB-SRCH-018)
19. [website-analytics-reporting.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/analytics/website-analytics-reporting.md) — Privacy-Conscious Website Analytics & Insights (WEB-ANL-019)
20. [accessibility-and-responsive-design.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/accessibility/accessibility-and-responsive-design.md) — Website Accessibility (WCAG 2.2 AA) & Responsive Design (WEB-ACC-020)
21. [performance-and-reliability.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/architecture/performance-and-reliability.md) — Performance, CDN Caching & Reliability (WEB-PERF-021)
22. [website-security-and-abuse-prevention.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/security-and-privacy/website-security-and-abuse-prevention.md) — Website Security & Rate-Limiting Abuse Prevention (WEB-SEC-022)
23. [legal-notices-and-privacy-policy.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/security-and-privacy/legal-notices-and-privacy-policy.md) — Public Legal Notices, Privacy Policy & Cookie Rules (WEB-LEGAL-023)
24. [website-apis-and-database.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/integration/website-apis-and-database.md) — Public/CMS REST APIs & Module Integration Contracts (WEB-INT-024)
25. [cms-administration-and-maintenance.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/cms/cms-administration-and-maintenance.md) — CMS Content Operations & Maintenance Runbooks (WEB-OPS-025)
26. [website-testing-and-qa.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/testing/website-testing-and-qa.md) — Website QA, SEO & Security Testing Framework (WEB-QA-026)
27. [website-registers-and-launch.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/registers/website-registers-and-launch.md) — Master Website Registers, Templates & Launch Checklist (WEB-REG-027)
28. [antigravity-website-implementation.md](file:///C:/Users/seith/StudioProjects/school_management_system/docs/school-website-and-public-portal/prompts/antigravity-website-implementation.md) — Antigravity Master Execution Prompt for Website & CMS
