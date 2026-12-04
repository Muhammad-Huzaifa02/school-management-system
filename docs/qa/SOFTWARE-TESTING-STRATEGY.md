# Software Testing Strategy and Test Pyramid

**File:** `docs/qa/SOFTWARE-TESTING-STRATEGY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Test Pyramid & Scope Allocation

- **Unit Tests (Fast, High Volume):** Jest (Backend services/utilities) & Flutter Test (State providers/view models).
- **Integration Tests (Medium Volume):** Supertest (API endpoints with PostgreSQL/Prisma DB) & Flutter Widget Tests.
- **End-to-End Tests (Targeted, High Impact):** Playwright (Web user journeys across 11 portals).
