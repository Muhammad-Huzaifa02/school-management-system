# Module-by-Module API Endpoint Inventory

**File:** `docs/api-and-integrations/API-ENDPOINT-INVENTORY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Complete System API Inventory (120+ Endpoints)

### Identity & Access (`/auth`, `/users`, `/roles`)
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/logout`
- `GET /api/v1/users`
- `POST /api/v1/users`
- `GET /api/v1/users/{id}`
- `PATCH /api/v1/users/{id}`
- `POST /api/v1/users/{id}/suspend`
- `POST /api/v1/users/{id}/activate`
- `PUT /api/v1/users/{id}/roles`

### School Configuration (`/school`, `/academic-sessions`, `/classes`)
- `GET /api/v1/school/profile`
- `PATCH /api/v1/school/profile`
- `GET /api/v1/academic-sessions`
- `POST /api/v1/academic-sessions`
- `GET /api/v1/classes`
- `POST /api/v1/classes`
- `GET /api/v1/sections`
- `POST /api/v1/sections`
- `GET /api/v1/subjects`
- `POST /api/v1/subjects`

### Students & Admissions (`/students`, `/admissions`)
- `GET /api/v1/students`
- `POST /api/v1/students`
- `GET /api/v1/students/{id}`
- `PATCH /api/v1/students/{id}`
- `GET /api/v1/students/{id}/enrollments`
- `POST /api/v1/admissions/applications`
- `GET /api/v1/admissions/applications/{id}`
- `POST /api/v1/admissions/applications/{id}/submit`
- `POST /api/v1/admissions/applications/{id}/convert`

### Staff, HR & Attendance (`/staff`, `/attendance`, `/leave-requests`)
- `GET /api/v1/staff`
- `POST /api/v1/staff`
- `GET /api/v1/leave-requests`
- `POST /api/v1/leave-requests`
- `POST /api/v1/leave-requests/{id}/approve`
- `GET /api/v1/attendance`
- `POST /api/v1/attendance/sessions`
- `POST /api/v1/attendance/sessions/{id}/records`
- `POST /api/v1/attendance/records/{id}/correction-requests`

### Academics, Timetable & Examinations (`/timetables`, `/examinations`)
- `GET /api/v1/timetables`
- `POST /api/v1/timetables`
- `POST /api/v1/timetables/{id}/publish`
- `GET /api/v1/examinations`
- `POST /api/v1/examinations`
- `POST /api/v1/examinations/{id}/marks`
- `POST /api/v1/examinations/{id}/verify`
- `POST /api/v1/examinations/{id}/publish-results`
- `GET /api/v1/students/{id}/report-cards`

### Finance, Fee & Payroll (`/fee-challans`, `/fee-payments`, `/expenses`, `/payroll`)
- `GET /api/v1/fee-challans`
- `POST /api/v1/fee-challans/generate`
- `POST /api/v1/fee-payments`
- `GET /api/v1/expenses`
- `POST /api/v1/expenses`
- `POST /api/v1/expenses/{id}/submit`
- `GET /api/v1/payroll/periods`
- `POST /api/v1/payroll/periods/{id}/calculate`
- `POST /api/v1/payroll/periods/{id}/finalize`

### Library, Transport & Workflows (`/library`, `/transport`, `/approvals`)
- `GET /api/v1/library/books`
- `POST /api/v1/library/issues`
- `POST /api/v1/library/returns`
- `GET /api/v1/transport/routes`
- `POST /api/v1/transport/allocations`
- `GET /api/v1/approvals/inbox`
- `POST /api/v1/approvals/requests/{id}/approve`
- `POST /api/v1/approvals/requests/{id}/reject`
- `GET /api/v1/audit-logs`
