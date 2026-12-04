# Pagination, Filtering, Sorting and Search Contracts

**File:** `docs/api-and-integrations/API-QUERY-CONTRACTS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Offset Pagination

- `GET /api/v1/students?page=1&pageSize=20`
- Default page size: 20; Maximum page size: 100.

---

## 2. Filtering & Sorting Standards

- Filtering: Whitelisted query parameters (e.g. `status=active&classId=...&dateFrom=2025-04-01`).
- Sorting: `sortBy=fullName&sortOrder=asc` with deterministic tie-breaker sorting.

---

## 3. Global Search Contract (`GET /api/v1/search?q=...`)

Returns RBAC-filtered entity summaries without leaking unauthorized records.
