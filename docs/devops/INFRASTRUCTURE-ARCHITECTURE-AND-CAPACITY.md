# Infrastructure Architecture and Capacity Planning

**File:** `docs/devops/INFRASTRUCTURE-ARCHITECTURE-AND-CAPACITY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Target Infrastructure Topology

- **Web Frontend:** Flutter Web hosted via CDN / NGINX edge.
- **Backend API & Workers:** NestJS Docker containers running on cloud compute behind a load balancer.
- **Database:** Managed PostgreSQL 16+ instance in a private subnet.
- **Cache & Queues:** Managed Redis 7 instance supporting BullMQ queues.
- **Object Storage:** Private S3 bucket for documents and report exports.
- **Capacity Planning:** Sized for 500–2,000 students and 200 concurrent active users initially.
