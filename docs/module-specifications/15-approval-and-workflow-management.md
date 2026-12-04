# 15 — Centralized Approval and Workflow Management

**File:** `docs/module-specifications/15-approval-and-workflow-management.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Provide one centralized workflow engine for approval requests across all modules.

---

## 2. Workflow Categories

- Financial expenses.
- Purchases.
- Staff hiring.
- Staff termination.
- Salary changes.
- Fee concessions.
- Admissions decisions where approval is required.
- Academic policy changes.
- Examination result corrections.
- Configuration changes.
- Leave requests.
- Operational requests.
- Escalated complaints.

---

## 3. Core Functionality

- Create approval request.
- Assign approver.
- Determine approval route.
- Set priority.
- Attach supporting documents.
- Review request.
- Approve.
- Reject.
- Request additional information.
- Delegate approval within policy.
- Escalate overdue requests.
- Track request history.
- Notify participants.

---

## 4. Approval Hierarchy

The default institutional authority model is:

- **Owner:** Highest institutional authority. Handles Owner-reserved decisions. Approves requests within reserved authority.
- **Principal:** Handles routine institutional decisions within delegated authority. Escalates decisions beyond delegated limits.
- **Vice Principal:** Handles explicitly delegated responsibilities. Cannot exceed the Principal's delegation.
- **Other Users:** Submit requests or review items only within assigned authority.

---

## 5. Configurable Approval Limits

Approval rules must be configurable.

Examples:
- Maximum approval amount.
- Expense category.
- Purchase category.
- Staff action type.
- Academic decision type.
- Risk level.
- Department.
- Required approval stages.

Do not hardcode monetary approval thresholds. Obtain and validate the school's approved policy.

---

## 6. Approval Lifecycle

```mermaid
flowchart TD
    A[User Submits Request] --> B[Validate Required Information]
    B --> C[Workflow Engine Identifies Applicable Policy]
    C --> D[Approver Assigned]
    D --> E[Notification Generated]
    E --> F[Approver Reviews Request]
    F --> G{Decision}
    G -->|Approve| H[Authorized Action Executed]
    G -->|Reject| I[Record Rejection]
    G -->|Return| J[Request Clarification]
    H --> K[Close Request & Audit History]
    I --> K
    J --> K
```

---

## 7. Important Rules

- Users cannot approve their own requests where separation of duties is required.
- Delegation must be scoped, time-limited and revocable.
- Requests must retain the policy route applicable at submission, unless an explicit policy migration is authorized.
- Rejected requests must include a reason.
- Approved requests must not automatically grant unrelated permissions.
- Workflow actions must be idempotent.
- Approval history must not be silently deleted.
- Finalized records require a separate correction process.

---

## 8. Integration Requirements

The workflow engine must integrate with:
- Finance.
- Payroll.
- Admissions.
- HR.
- Academic management.
- Examination management.
- School configuration.
- Notifications.
- Audit logging.
- AI assistant.

---

## 9. AI Restrictions

### AI May
- Summarize requests.
- Identify missing information.
- Explain policy requirements.
- Recommend routing based on configured rules.
- Prepare draft responses.

### AI May Not
- Approve requests independently.
- Change approval limits.
- Override an approver.
- Execute restricted financial actions.
- Bypass required human confirmation.

---

## 10. UI Screens

- My pending approvals.
- Approval inbox.
- Submitted requests.
- Request details.
- Approval history.
- Workflow configuration.
- Delegation management.
- Escalation dashboard.

---

## 11. Acceptance Criteria

- Every approval follows configured authority.
- Unauthorized approval attempts are rejected.
- Approval decisions are auditable.
- Delegation is enforced.
- Integrated modules receive only authorized decisions.
- AI cannot bypass the workflow engine.
