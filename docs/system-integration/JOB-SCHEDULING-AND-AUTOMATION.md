# Job Scheduling and Automation

**File:** `docs/system-integration/JOB-SCHEDULING-AND-AUTOMATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Scheduler Architecture

- Timezone context: `Asia/Karachi`.
- Scheduler enqueues BullMQ jobs rather than running heavy business logic inside cron timers.
- Attendance reminders, fee due date notices, and database backup verification jobs.
