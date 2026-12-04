# REST API Design and Naming Conventions

**File:** `docs/api-and-integrations/REST-API-STANDARDS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. General Rules

- **Protocol:** HTTPS in production.
- **Data Format:** JSON.
- **API Style:** REST.
- **API Prefix:** `/api/v1`.
- **Encoding:** UTF-8.
- **Field Naming:** `camelCase`.
- **Resource Paths:** Plural, lowercase, `kebab-case`.
- **Dates:** ISO 8601 (`YYYY-MM-DD` for dates, `TIMESTAMPTZ` UTC for moments).
- **IDs:** Opaque UUID strings.

---

## 2. Resource Naming & HTTP Methods

Use nouns rather than action names:
- `GET /api/v1/students`
- `GET /api/v1/students/{studentId}`
- `POST /api/v1/students`
- `PATCH /api/v1/students/{studentId}`

| Method | Purpose |
| :--- | :--- |
| **GET** | Retrieve data |
| **POST** | Create resource or execute command |
| **PUT** | Replace resource representation where applicable |
| **PATCH** | Partially update a resource |
| **DELETE** | Delete only where policy permits (never use to bypass retention) |

---

## 3. Explicit Action Endpoints

For commands that represent business transitions:
- `POST /api/v1/admissions/applications/{id}/submit`
- `POST /api/v1/approvals/requests/{id}/approve`
- `POST /api/v1/approvals/requests/{id}/reject`
- `POST /api/v1/examinations/{id}/publish-results`

---

## 4. HTTP Status Codes

- **200 OK:** Successful retrieval or update.
- **201 Created:** Resource created.
- **202 Accepted:** Asynchronous operation queued.
- **204 No Content:** Successful operation with no body.
- **400 Bad Request:** Malformed or invalid request payload.
- **401 Unauthorized:** Missing or invalid authentication token.
- **403 Forbidden:** Authenticated user lacks permission.
- **404 Not Found:** Resource unavailable or access-restricted.
- **409 Conflict:** State conflict or duplicate operation.
- **422 Unprocessable Content:** Business logic or field validation failure.
- **429 Too Many Requests:** Rate limit exceeded.
- **500 Internal Server Error:** Unexpected server failure.
- **503 Service Unavailable:** Temporarily unavailable dependency.
