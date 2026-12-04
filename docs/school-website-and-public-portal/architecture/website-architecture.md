# School Website and Public Information Portal Architecture (WEB-ARCH-001)

**File:** `docs/school-website-and-public-portal/architecture/website-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** WEB-ARCH-001  
**Version:** 1.0  
**Status:** Technical Specification Baseline  

---

## 1. Purpose

Define the presentation architecture, component boundaries, and security isolation for the school's public website and information portal.

---

## 2. Public Portal Architecture Diagram

```mermaid
flowchart TD
    A[Public Visitors - Crawlable Web Surface] --> B[Server-Side Rendered / SSG Presentation Layer]
    B --> C[Public REST API Gateway /api/v1/public/]
    C --> D[NestJS CMS & Public Content Services]
    D --> E[Prisma ORM & PostgreSQL Database - CMS Schema]
    D --> F[Public Asset CDN / S3 Storage]
    C --> G[Authoritative Module Integrations]
    G --> H1[Admissions Inquiry & Application Engine]
    G --> H2[Central Communication Service]
```

---

## 3. Core Architectural Rules

1. **SEO-Capable Rendering:** The public website utilizes server-side rendering or static site generation for crawlable HTML, Open Graph tags, and structured JSON-LD data.
2. **Strict Public Isolation:** Public visitors access only `/api/v1/public/` endpoints. Internal administrative dashboards and student records are never exposed.
3. **Module Ownership:** CMS owns public content pages; Admissions owns official applications; Communication handles automated acknowledgements.
