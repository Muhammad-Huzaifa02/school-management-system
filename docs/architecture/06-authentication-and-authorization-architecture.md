# Authentication and Authorization Architecture

**File:** `docs/architecture/06-authentication-and-authorization-architecture.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Architecture Baseline  

---

## 1. Purpose

Define centralized identity, authentication, session management and authorization.

---

## 2. Core Principles

- Centralized identity.
- Server-side authorization.
- Least privilege.
- Default deny.
- Role-based access control.
- Record-level authorization.
- Separation of duties.
- Auditable access decisions.

---

## 3. Identity Model

Separate:
- Person or institutional identity.
- Login account.
- Assigned role.
- Permission.
- Organizational assignment.
- Session.
- Account status.

A user may have multiple authorized assignments only when the institution explicitly permits them.

---

## 4. Authentication

Support:
- Secure login.
- Password hashing using Argon2id.
- Access tokens.
- Refresh sessions.
- Session revocation.
- Password recovery.
- Optional or policy-required MFA.

Do not store plaintext passwords.

---

## 5. Token Management

Use short-lived access tokens and controlled refresh sessions.

Refresh sessions must support:
- Secure storage.
- Expiration.
- Revocation.
- Rotation.
- Reuse detection where supported.
- Device/session management.

Do not place sensitive tokens in insecure browser storage.

---

## 6. Authorization

Authorization must be enforced on the backend.

The authorization engine should evaluate:
1. Authenticated identity.
2. Active account status.
3. Assigned role.
4. Required permission.
5. Organizational scope.
6. Record ownership or assignment.
7. Delegated authority.
8. Separation-of-duties rules.
9. Approval requirements.

---

## 7. Roles

Initial administrative roles:
- Owner.
- Principal.
- Vice Principal.
- Teacher.
- Accountant.
- Admissions Officer.
- Examination Controller.
- Librarian.
- Transport Manager.

Supporting groups:
- Student.
- Parent/Guardian.

---

## 8. Permission Catalogue

Use granular permissions.

Examples:
```
student.read
student.create
student.update
student.enroll

attendance.read
attendance.record
attendance.correct
attendance.approve_correction

finance.payment.read
finance.payment.record
finance.expense.create
finance.expense.approve

examination.marks.enter
examination.results.review
examination.results.finalize

timetable.create
timetable.publish
timetable.change.approve

approval.request
approval.review
approval.decide
```

The final permission catalogue must be developed from approved role specifications.

---

## 9. Record-Level Access

A teacher must not access every student record simply because they have the teacher role.

Access may depend on:
- Assigned class.
- Assigned section.
- Assigned subject.
- Academic year.
- Explicit institutional responsibilities.

Apply similar restrictions to transport, admissions, library and financial records.

---

## 10. Separation of Duties

Examples:
- Users must not approve their own restricted expense requests.
- Teachers must not independently finalize examination results.
- Accountants must not bypass approval requirements.
- AI must not authorize its own proposed actions.

---

## 11. Approval Authorization

Approval limits must be configurable through approved institutional settings.

The system must preserve:
- Requester.
- Reviewer.
- Approver.
- Decision.
- Timestamp.
- Reason.
- Relevant policy version.

---

## 12. Delegation

Delegated authority must have:
- Defined scope.
- Start and end dates.
- Explicit permissions.
- Approver.
- Revocation support.
- Audit history.

Delegation cannot exceed the delegator's authority.

---

## 13. Frontend Behavior

The frontend may:
- Hide unavailable actions.
- Disable restricted controls.
- Explain access restrictions.
- Display approval status.

But the backend remains the final authorization authority.

---

## 14. Audit

Record:
- Login and logout events.
- Failed authentication events.
- Session revocation.
- Role and permission changes.
- Sensitive record access where required.
- Approval decisions.
- Denied sensitive actions.

---

## 15. Acceptance Criteria

The architecture is accepted when:
- Identity and account models are defined.
- Authentication flows are documented.
- Role and permission models are established.
- Record-level access is supported.
- Delegation and approval checks are enforced.
- Sensitive actions are auditable.
- Authorization tests cover critical roles.
