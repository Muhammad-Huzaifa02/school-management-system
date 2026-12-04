# Alerting and Incident Management

**File:** `docs/devops/ALERTING-AND-INCIDENT-MANAGEMENT.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Alert Severities & Runbooks

- **Critical:** DB down, 5xx error rate > 5%, backup failure. Triggers immediate PagerDuty/SMS alert to ops lead.
- **High:** High memory/CPU (> 85%), queue backlog growth.
- **Medium/Low:** High latency warnings, disk space usage > 75%.
