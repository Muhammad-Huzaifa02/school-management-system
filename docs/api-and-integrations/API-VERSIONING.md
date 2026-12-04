# API Versioning, Compatibility and Deprecation

**File:** `docs/api-and-integrations/API-VERSIONING.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Versioning Strategy

Use URL-based major versioning: `/api/v1/...`

A new major version is required when an incompatible contract change is necessary.

---

## 2. Compatible vs Breaking Changes

### Compatible Changes:
- Adding an optional request field or new query parameter.
- Adding a new endpoint or new response field.
- Improving error messages without changing machine-readable codes.

### Breaking Changes:
- Removing or renaming an existing request/response field.
- Changing a field's data type or semantic meaning.
- Making an optional field mandatory.
- Changing authentication/authorization rules incompatibly.

---

## 3. Deprecation Process

1. Identify affected endpoints and clients.
2. Document deprecation reason and replacement endpoint.
3. Add deprecation headers (`Sunset`, `Deprecation`) to API responses and OpenAPI docs.
4. Monitor old endpoint usage before retirement.
