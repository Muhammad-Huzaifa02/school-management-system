# OpenAPI, Contract Testing and API Acceptance Plan

**File:** `docs/api-and-integrations/API-TESTING-AND-OPENAPI.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. OpenAPI & Swagger Generation

- Generated directly from NestJS DTO decorators via `@nestjs/swagger`.
- Exported as `docs/api-and-integrations/openapi/openapi.yaml`.

---

## 2. Testing Layers & Acceptance Gates

1. **Unit Tests (Jest):** DTO validation, controller unit tests, service logic.
2. **Integration Tests (Supertest):** API endpoint tests against test PostgreSQL DB.
3. **RBAC Security Tests:** Verify unauthorized roles receive 403 Forbidden across all endpoints.
4. **Idempotency Tests:** Confirm duplicate payment/approval calls are rejected cleanly.
5. **Performance Load Tests (k6):** Validate 200 concurrent users with p95 < 500ms.
