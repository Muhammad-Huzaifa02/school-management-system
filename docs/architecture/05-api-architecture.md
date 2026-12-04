# API Architecture

**File:** `docs/architecture/05-api-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define the API communication standards between Flutter clients, backend modules and approved external integrations.

---

## 2. API Technology

- REST.
- JSON.
- HTTPS.
- NestJS.
- Swagger/OpenAPI.
- Versioned endpoints.

---

## 3. Base Path

All application APIs should use:

`/api/v1/`

Example:

`GET /api/v1/students`

---

## 4. HTTP Methods

| Method | Purpose |
| :--- | :--- |
| `GET` | Retrieve data |
| `POST` | Create or execute an operation |
| `PUT` | Replace a resource where appropriate |
| `PATCH` | Partially update a resource |
| `DELETE` | Delete only where policy permits |

Financial and finalized academic records should use controlled business operations rather than unrestricted generic update endpoints.

---

## 5. Response Format

Use a consistent response structure.

Example:
```json
{
  "success": true,
  "data": {
    "id": "resource-id"
  },
  "meta": {
    "requestId": "request-id"
  }
}
```

Error example:
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The submitted information is invalid.",
    "details": []
  },
  "meta": {
    "requestId": "request-id"
  }
}
```

Do not expose internal stack traces or sensitive implementation details.

---

## 6. API Naming

Use:
- Plural resource names.
- Lowercase paths.
- Consistent nesting.
- Clear action endpoints for business operations.

Examples:
```
GET    /api/v1/students
POST   /api/v1/students
GET    /api/v1/students/{id}
PATCH  /api/v1/students/{id}

POST   /api/v1/students/{id}/enroll
POST   /api/v1/attendance/records
POST   /api/v1/timetables/{id}/publish
POST   /api/v1/examinations/{id}/finalize-results
POST   /api/v1/approvals/{id}/decisions
```
These are examples, not a final endpoint inventory.

---

## 7. Validation

Every endpoint must validate:
- Required fields.
- Data types.
- Length limits.
- Formats.
- Allowed values.
- Business constraints.
- User authorization.

---

## 8. Pagination

List endpoints should support consistent pagination.

Example:

`GET /api/v1/students?page=1&limit=20`

Set safe maximum page sizes.

---

## 9. Filtering and Sorting

Use documented filters and allowlisted sort fields.

Never pass arbitrary client-supplied database field names directly into query construction.

---

## 10. Authentication

Protected endpoints must require valid authentication.

Sensitive endpoints must also enforce:
- Permission checks.
- Record-level access.
- Separation of duties.
- Approval requirements.
- Reauthentication where required.

---

## 11. Idempotency

Operations that may be retried must have an appropriate duplicate-prevention strategy.

Especially important:
- Fee payments.
- Financial postings.
- External payment callbacks.
- Bulk imports.
- Approval execution.
- Notification processing.

---

## 12. Rate Limiting

Apply appropriate rate limits to:
- Login.
- Password recovery.
- MFA verification.
- Search.
- Bulk operations.
- AI requests.
- Public endpoints.

---

## 13. API Documentation

Swagger/OpenAPI must document:
- Endpoint.
- Purpose.
- Request parameters.
- Request body.
- Response schema.
- Error responses.
- Authentication.
- Required permissions.
- Example requests.

---

## 14. WebSocket Communication

Use WebSockets for appropriate real-time events:
- Notifications.
- Dashboard updates.
- Approval status changes.
- Attendance updates.
- Timetable publication events.

WebSocket connections must be authenticated and authorized.

---

## 15. API Security

- HTTPS only in deployed environments.
- Strict input validation.
- Output filtering.
- Safe CORS configuration.
- Rate limiting.
- Secure authentication.
- Audit sensitive operations.
- Avoid exposing internal identifiers unnecessarily.

---

## 16. Acceptance Criteria

The API architecture is accepted when:
- Versioning is defined.
- Response formats are standardized.
- Validation rules are documented.
- Authorization requirements are clear.
- Pagination and filtering are consistent.
- OpenAPI documentation is generated.
- Sensitive operations are protected.
