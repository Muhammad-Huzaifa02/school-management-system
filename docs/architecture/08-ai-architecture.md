# AI Architecture

**File:** `docs/architecture/08-ai-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define the architecture and governance of the AI capabilities in the Autonomous AI-Powered School Management System.

---

## 2. AI Design Principles

The AI system must be:
- Permission-aware.
- Auditable.
- Explainable where practical.
- Human-supervised for consequential decisions.
- Secure.
- Privacy-conscious.
- Restricted to approved school data.
- Separated from core business authorization.

---

## 3. AI Architecture

```mermaid
flowchart TD
    U[Authorized User] --> UI[AI Assistant Interface]
    UI --> G[AI Gateway]
    G --> AUTH[Identity and Permission Check]
    AUTH --> C[Context and Data Retrieval]
    C --> R[AI Request Orchestrator]
    R --> P[Approved AI Provider]
    P --> V[Output Validation]
    V --> H[Response or Proposed Action]
    H --> A[Human Confirmation if Required]
    A --> W[Authorized Business Workflow]
    W --> AUD[Audit Record]
```

---

## 4. AI Gateway

All AI requests must pass through a centralized AI gateway.

Responsibilities:
- User identity verification.
- Permission checking.
- Request validation.
- Context selection.
- Data minimization.
- Provider selection.
- Usage controls.
- Output validation.
- Audit logging.

---

## 5. Natural Language Queries

Authorized users may ask questions such as:
- How many students are absent today?
- Which classes have incomplete attendance?
- Show outstanding fee summaries.
- Which subjects have incomplete marks?
- Summarize pending approvals.
- Show transport incidents requiring attention.

The AI must retrieve only information the requesting user is authorized to access.

---

## 6. Permission-Aware Retrieval

AI data retrieval must use the same access rules as ordinary application requests.

Do not give the AI unrestricted database access.

Never rely on prompt instructions alone to enforce permissions.

---

## 7. AI Actions

Separate AI suggestions from actual system operations.

Examples of proposed actions:
- Draft a notification.
- Prepare a report.
- Suggest timetable adjustments.
- Identify attendance anomalies.
- Recommend a follow-up task.

The AI must not independently:
- Approve expenses.
- Approve admissions.
- Change salary amounts.
- Finalize examination results.
- Delete protected records.
- Publish consequential changes.
- Override role permissions.

---

## 8. Human Confirmation

Where AI proposes a permitted record-affecting operation:
1. Display the proposed action.
2. Show affected records.
3. Explain relevant consequences.
4. Validate the user's permissions.
5. Request explicit confirmation.
6. Execute through the normal business service.
7. Record the outcome.

High-impact operations must also follow the normal approval workflow.

---

## 9. AI Tools

AI tools must be individually registered.

Each tool must define:
- Name.
- Description.
- Input schema.
- Output schema.
- Required permission.
- Allowed data scope.
- Whether it is read-only or action-capable.
- Confirmation requirements.
- Audit requirements.

---

## 10. AI Memory and Context

The system may retain approved institutional context where justified.

Do not automatically retain:
- Sensitive student information.
- Private staff information.
- Credentials.
- Unnecessary personal details.

Define retention and deletion policies before enabling persistent AI context.

---

## 11. AI Safety and Reliability

Implement:
- Input validation.
- Output validation.
- Prompt-injection defenses.
- Tool permission checks.
- Data leakage prevention.
- Provider failure handling.
- Usage limits.
- Human review.
- Audit trails.

Treat retrieved documents and user-uploaded content as untrusted input.

---

## 12. AI Provider Independence

Use an abstraction layer so the school can change AI providers without rewriting business modules.

Provider selection must consider:
- Data handling.
- Privacy.
- Cost.
- Reliability.
- Supported features.
- Regional availability.
- Contractual terms.

---

## 13. AI Monitoring

Track:
- Request volume.
- Latency.
- Errors.
- Token or usage consumption.
- Provider availability.
- Tool calls.
- Authorization denials.
- User feedback.

Avoid logging full sensitive prompts or responses unless explicitly justified and protected.

---

## 14. AI Testing

Test:
- Permission isolation.
- Unauthorized data requests.
- Prompt injection.
- Incorrect tool arguments.
- Hallucinated data.
- Failed provider responses.
- Duplicate actions.
- Human confirmation.
- Audit generation.

---

## 15. Acceptance Criteria

The AI architecture is accepted when:
- AI requests pass through a centralized gateway.
- Data retrieval respects permissions.
- Tools have explicit access definitions.
- Consequential actions require normal authorization.
- AI cannot bypass approval workflows.
- Privacy controls are documented.
- Monitoring and testing are established.
