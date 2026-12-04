# Integration and Messaging Architecture

**File:** `docs/architecture/07-integration-and-messaging-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define how the system communicates with external services and processes asynchronous operations.

---

## 2. Integration Principles

- Integrations must use controlled adapters.
- External failures must not corrupt internal records.
- Credentials must be stored securely.
- External callbacks must be verified.
- Retriable operations must be idempotent.
- Integration activity must be monitored.
- Personal data must be shared only when necessary and authorized.

---

## 3. Integration Categories

Potential integrations include:

| Category | Purpose |
| :--- | :--- |
| **WhatsApp Business Cloud API** | Approved school communications |
| **Email provider** | Notices and institutional emails |
| **Firebase Cloud Messaging** | Mobile push notifications |
| **Payment provider** | Online fee payments |
| **Maps provider** | Transport mapping |
| **Object storage** | Documents and attachments |
| **AI provider** | Authorized AI functionality |
| **PDF/Excel libraries** | Report generation |

Availability, pricing, legal requirements and technical compatibility must be verified before selection.

---

## 4. Integration Architecture

Create provider-independent service interfaces.

For example:
```
NotificationModule
    |
NotificationProviderInterface
    |
    ├── WhatsAppAdapter
    ├── EmailAdapter
    └── PushNotificationAdapter
```

Business modules should not directly depend on a specific provider's SDK.

---

## 5. Background Processing

Use Redis and BullMQ for asynchronous jobs.

Example queues:
- `notifications`
- `report-generation`
- `document-processing`
- `imports`
- `scheduled-reminders`
- `ai-tasks`

---

## 6. Job Requirements

Every job must define:
- Job name.
- Input schema.
- Owner module.
- Retry strategy.
- Timeout.
- Failure handling.
- Idempotency behavior.
- Logging.
- Monitoring.

---

## 7. Event-Driven Communication

Use explicit internal events.

Examples:
- `StudentAdmitted`
- `StudentEnrolled`
- `AttendanceMarked`
- `FeePaymentRecorded`
- `ApprovalCompleted`
- `TimetablePublished`
- `ExaminationResultsPublished`

Use a transactional outbox pattern for critical events that must not be lost between database commits and message processing.

---

## 8. Notification Flow

```mermaid
flowchart TD
    A[Business Event] --> B[Notification Module]
    B --> C[Notification Policy]
    C --> D[Recipient and Permission Check]
    D --> E[Queue Job]
    E --> F[Provider Adapter]
    F --> G[Delivery Result]
    G --> H[Delivery Status Record]
```

---

## 9. WhatsApp and Email

Messages must:
- Use approved templates where required.
- Follow provider policies.
- Respect communication preferences and consent.
- Avoid unnecessary sensitive information.
- Record delivery status.
- Handle failed delivery safely.

---

## 10. Payment Integrations

Payment callbacks must:
- Verify provider authenticity.
- Validate transaction references.
- Prevent duplicate posting.
- Reconcile amounts and currency.
- Record provider responses.
- Use controlled ledger operations.

Never treat a browser redirect alone as proof of payment.

---

## 11. Webhooks

Webhook endpoints must:
- Verify signatures where supported.
- Validate payloads.
- Reject invalid events.
- Prevent replay where feasible.
- Log processing outcomes.
- Avoid exposing internal system data.

---

## 12. Failure Handling

Implement:
- Bounded retries.
- Exponential backoff where suitable.
- Dead-letter handling.
- Manual review for unresolved critical jobs.
- Monitoring and alerts.

Do not retry operations indefinitely.

---

## 13. Integration Configuration

Store:
- Provider name.
- Environment.
- Enabled status.
- Credential reference.
- Configuration version.
- Last successful communication.
- Last error status.

Never store raw secrets in ordinary configuration records.

---

## 14. Acceptance Criteria

The architecture is accepted when:
- Provider adapters are defined.
- Queue responsibilities are documented.
- Critical event delivery is reliable.
- Webhook security is established.
- Duplicate processing is prevented.
- Failure handling is testable.
- Integration health can be monitored.
