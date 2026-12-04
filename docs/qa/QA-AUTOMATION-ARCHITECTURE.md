# QA Automation Architecture & CI Pipeline Integration

**File:** `docs/qa/QA-AUTOMATION-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. GitHub Actions Test Automation Integration

Integrated automated test jobs in `.github/workflows/`:
- `backend-ci.yml` (Jest & Supertest)
- `flutter-ci.yml` (Flutter unit & widget tests)
- `e2e-tests.yml` (Playwright E2E)
- `security-tests.yml` (OWASP dependency & RBAC tests)
