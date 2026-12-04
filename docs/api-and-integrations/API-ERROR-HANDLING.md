# Error Handling, Validation and Status Codes

**File:** `docs/api-and-integrations/API-ERROR-HANDLING.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Machine-Readable Error Codes

| Category | Example Code |
| :--- | :--- |
| **Authentication** | `AUTHENTICATION_REQUIRED`, `INVALID_CREDENTIALS` |
| **Permission** | `PERMISSION_DENIED`, `RESOURCE_SCOPE_VIOLATION` |
| **Validation** | `VALIDATION_ERROR`, `INVALID_DATE_RANGE` |
| **Resource** | `RESOURCE_NOT_FOUND`, `DUPLICATE_RESOURCE` |
| **State Conflict** | `INVALID_STATE_TRANSITION`, `VERSION_CONFLICT` |
| **Approval** | `APPROVAL_REQUIRED`, `SELF_APPROVAL_PROHIBITED` |
| **Financial** | `INSUFFICIENT_FUNDS`, `DUPLICATE_PAYMENT_REFERENCE` |
| **Rate Limit** | `RATE_LIMIT_EXCEEDED` |
| **System** | `INTERNAL_ERROR`, `INTEGRATION_UNAVAILABLE` |

---

## 2. Privacy-Conscious Error Handling

- Never leak raw stack traces, database SQL, or internal secrets to client apps.
- Password recovery endpoints return generic responses to prevent user existence enumeration.
