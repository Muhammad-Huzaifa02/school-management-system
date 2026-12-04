# 05 — Admissions and Enrollment Management

**File:** `docs/module-specifications/05-admissions-and-enrollment.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Manage the complete admission process, from initial inquiry to confirmed enrollment.

---

## 2. Inquiry Management

Capture:
- Applicant name.
- Guardian information.
- Contact details.
- Desired class.
- Inquiry source.
- Inquiry date.
- Follow-up date.
- Assigned admissions officer.
- Inquiry status.

---

## 3. Application Management

- Create application.
- Assign application number.
- Capture applicant details.
- Select requested class.
- Upload required documents.
- Validate required fields.
- Track application status.
- Record communication history.

---

## 4. Admission Workflow

```mermaid
flowchart TD
    A[Inquiry Received] --> B[Applicant Information Recorded]
    B --> C[Application Submitted]
    C --> D[Documents Checked]
    D --> E[Assessment or Interview Scheduled]
    E --> F[Assessment Completed]
    F --> G[Admissions Officer Prepares Recommendation]
    G --> H[Authorized Decision-Maker Reviews]
    H --> I{Decision}
    I -->|Approved| J[Enrollment Preparation]
    I -->|Rejected| K[Record Decision]
    I -->|Waitlisted| L[Waitlist]
    J --> M[Create or Link Student Record]
    M --> N[Class & Section Allocation]
    N --> O[Coordinate Fee Setup]
    O --> P[Notify Guardian]
```

---

## 5. Application Statuses

- New inquiry.
- Contacted.
- Application pending.
- Submitted.
- Documents incomplete.
- Under review.
- Assessment scheduled.
- Recommended.
- Awaiting decision.
- Approved.
- Rejected.
- Waitlisted.
- Enrolled.
- Withdrawn.

---

## 6. Permissions

### Admissions Officer
- Manage inquiries.
- Manage applications.
- Verify documents.
- Schedule assessments.
- Record recommendations.
- Coordinate enrollment.

### Admissions Officer Cannot
- Approve reserved decisions without authority.
- Modify financial transactions.
- Create unauthorized fee waivers.
- Bypass required approvals.

---

## 7. Reports

- Inquiry report.
- Application report.
- Admission conversion.
- Class-wise admissions.
- Pending applications.
- Rejected applications.
- Enrollment statistics.

---

## 8. Acceptance Criteria

- Each application has a traceable status.
- Duplicate applications can be identified.
- Documents are securely stored.
- Enrollment requires an authorized decision.
- Successful enrollment creates or links a single student record.
