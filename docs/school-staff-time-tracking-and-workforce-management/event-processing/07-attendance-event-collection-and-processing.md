# Attendance Event Collection and Processing (TIME-EVT-007)

**File:** `docs/school-staff-time-tracking-and-workforce-management/event-processing/07-attendance-event-collection-and-processing.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** TIME-EVT-007  
**Version:** 1.0  

---

## 1. Event Normalization & Append-Only Ledger

Normalizes event logs into an append-only event ledger (`attendance_source_events`), running duplicate detection and idempotency checks.
