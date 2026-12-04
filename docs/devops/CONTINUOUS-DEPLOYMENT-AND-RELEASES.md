# Continuous Deployment and Release Management

**File:** `docs/devops/CONTINUOUS-DEPLOYMENT-AND-RELEASES.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Deployment & Promotion Controls

- Semantic versioning (`v1.0.0`).
- Immutable Docker container image tags based on Git commit SHA.
- Staging auto-deploys on `main` push; Production requires manual approval gate.
