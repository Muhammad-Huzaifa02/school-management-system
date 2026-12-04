# External Provider Integration Contracts

**File:** `docs/api-and-integrations/EXTERNAL-INTEGRATIONS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Provider Adapter Architecture

All third-party services are accessed strictly through provider-agnostic adapter interfaces:
- **WhatsApp Cloud API:** Attendance alerts & fee reminders via approved templates.
- **Email Provider:** SMTP / Nodemailer adapter for official notices.
- **Firebase Cloud Messaging:** Mobile push notification dispatch.
- **Payment Providers (1Link / JazzCash / EasyPaisa):** Webhook signature validation & ledger reconciliation.
- **AI Model Provider:** Governed AI Gateway with PII redaction and prompt-injection defenses.

---

## 2. Webhook Security Rules

- Signature verification on incoming webhooks (`X-Webhook-Signature`).
- Idempotency key tracking to reject duplicate callback processing.
