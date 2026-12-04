# Database Deployment and Migration Management

**File:** `docs/devops/DATABASE-DEPLOYMENT-AND-MIGRATIONS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Prisma Migration Pipeline

- Production migrations executed via `npx prisma migrate deploy` in CD pipeline.
- `prisma db push` is strictly prohibited in production.
- Destructive migrations use expand-and-contract steps to maintain backward compatibility.
