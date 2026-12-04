# Background Jobs, Queues and Scheduled Tasks

**File:** `docs/api-and-integrations/BACKGROUND-JOBS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Queue Architecture (Redis + BullMQ)

Queues:
- `notifications`: Email, WhatsApp, Push dispatch.
- `documents`: Malware scanning, PDF rendering.
- `reports`: Async PDF/Excel generation.
- `exports`: Large data export processing.
- `finance`: Transaction reconciliation.
- `maintenance`: Daily DB backup reminders & session cleanup.

---

## 2. Job Retry Policy

- Exponential backoff with jitter (max 5 retries).
- Failed jobs sent to `dead_letter` queue for administrative review.
- Operations enforce idempotency keys to prevent duplicate execution.
