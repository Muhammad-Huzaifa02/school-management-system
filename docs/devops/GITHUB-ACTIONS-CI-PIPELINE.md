# GitHub Actions CI Pipeline

**File:** `docs/devops/GITHUB-ACTIONS-CI-PIPELINE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Automated CI Workflows

- **Backend CI (`backend-ci.yml`):** Runs ESLint, TypeScript `tsc`, Jest unit tests, Supertest API tests, Prisma schema validation, and Docker image build test.
- **Flutter CI (`flutter-ci.yml`):** Runs `flutter format --set-exit-if-changed`, `flutter analyze`, `flutter test`, and Web build check.
