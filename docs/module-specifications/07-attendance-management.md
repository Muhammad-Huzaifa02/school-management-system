# 07 — Student and Staff Attendance Management

**File:** `docs/module-specifications/07-attendance-management.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Provide centralized attendance recording, monitoring, correction and reporting.

---

## 2. Attendance Categories

### Student Attendance
- Present.
- Absent.
- Late.
- Excused.
- Leave, where supported by policy.

### Staff Attendance
- Present.
- Absent.
- Late.
- Approved leave.
- Official duty.
- Other configured statuses.

---

## 3. Student Attendance Features

- Class-wise attendance.
- Section-wise attendance.
- Daily attendance.
- Attendance correction requests.
- Attendance summaries.
- Guardian notifications.
- Monthly reports.
- Attendance percentage.

---

## 4. Staff Attendance Features

- Daily staff attendance.
- Department-wise attendance.
- Late-arrival records.
- Leave integration.
- Attendance correction requests.
- Monthly summaries.

---

## 5. Attendance Workflow

1. Authorized user opens attendance session.
2. System loads assigned class or staff list.
3. Attendance is recorded.
4. Required validations run.
5. Attendance is submitted.
6. Record becomes protected according to configuration.
7. Corrections require authorized workflow.
8. Reports are generated.
9. Relevant notifications are sent.

---

## 6. Important Business Rules

- One attendance record per person per applicable session.
- Duplicate submissions must be prevented.
- Attendance cannot be silently overwritten.
- Corrections require reason and audit history.
- Finalized attendance is protected.
- Attendance percentages must use configured school-day rules.
- Approved leave must be reconciled consistently.

---

## 7. Access Control

- **Teachers:** Assigned classes and sessions.
- **Principal:** Institutional oversight.
- **Vice Principal:** Delegated scope.
- **HR or Authorized Staff:** Staff attendance operations.
- **Owner:** Oversight and reports.
- **Students and Guardians:** Permitted attendance views only.

---

## 8. Reports

- Daily attendance.
- Monthly attendance.
- Class-wise attendance.
- Student attendance history.
- Staff attendance.
- Late-arrival report.
- Absence report.
- Attendance trends.

---

## 9. Acceptance Criteria

- Duplicate attendance is prevented.
- Attendance changes are auditable.
- Unauthorized users cannot modify attendance.
- Reports use consistent calculation rules.
- Notifications respect configured communication preferences.
