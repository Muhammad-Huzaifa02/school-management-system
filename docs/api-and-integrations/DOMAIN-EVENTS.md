# Domain Events and Internal Event Bus Architecture

**File:** `docs/api-and-integrations/DOMAIN-EVENTS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Event Bus Architecture

Use a **Transactional Outbox Pattern**:
1. Business transaction commits DB state mutation and `outbox_events` record together in single PostgreSQL transaction.
2. Background publisher reads `outbox_events` and dispatches to BullMQ / Redis queues.
3. Event consumers execute asynchronously with guaranteed idempotency.

---

## 2. Catalogue of Domain Events

- **Identity:** `identity.user.created`, `identity.session.revoked`
- **Students:** `student.created`, `student.enrollment.created`
- **Attendance:** `attendance.session.completed`, `attendance.record.corrected`
- **Exams:** `examination.results.published`, `examination.result.correction.approved`
- **Finance:** `finance.challan.generated`, `finance.payment.recorded`, `finance.expense.approved`
- **Approvals:** `approval.request.submitted`, `approval.request.approved`
