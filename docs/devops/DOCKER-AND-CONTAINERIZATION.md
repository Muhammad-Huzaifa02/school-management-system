# Docker and Containerization Standards

**File:** `docs/devops/DOCKER-AND-CONTAINERIZATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Multi-Stage Dockerfile Standards

- Multi-stage builds (`build` -> `production-runtime`).
- Base image: `node:22-alpine` running under non-root user `node`.
- Development Compose setup: `docker-compose.dev.yml` running NestJS, PostgreSQL 16, and Redis 7.
