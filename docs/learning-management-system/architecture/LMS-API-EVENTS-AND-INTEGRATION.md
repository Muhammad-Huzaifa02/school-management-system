# LMS Integration, APIs, Events and Data Management (LMS-INT-026)

**File:** `docs/learning-management-system/architecture/LMS-API-EVENTS-AND-INTEGRATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** LMS-INT-026  
**Version:** 1.0  

---

## 1. LMS API Standards & Domain Events

- API prefix: `/api/v1/lms/` (`/courses`, `/curriculum`, `/lesson-plans`, `/assignments`, `/submissions`).
- Domain Events: `lms.lesson.published.v1`, `lms.assignment.published.v1`, `lms.submission.received.v1`, `lms.feedback.released.v1`.
