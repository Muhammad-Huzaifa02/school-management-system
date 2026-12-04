# System Use Cases

## 1. Purpose

This document identifies the major interactions between users and the school management system.

Detailed use cases shall be expanded before the corresponding module is implemented.

## 2. Authentication Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-AUTH-01 | Login | All users |
| UC-AUTH-02 | Logout | All users |
| UC-AUTH-03 | Recover password | All users |
| UC-AUTH-04 | Manage active sessions | Authorized user |
| UC-AUTH-05 | Manage user accounts | Authorized administrator |
| UC-AUTH-06 | Assign user roles | Authorized administrator |
| UC-AUTH-07 | Configure MFA | Authorized user |

## 3. School Administration Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-SCH-01 | Update school profile | Authorized administrator |
| UC-SCH-02 | Configure academic year | Authorized administrator |
| UC-SCH-03 | Configure terms | Authorized administrator |
| UC-SCH-04 | Manage classes and sections | Authorized administrator |
| UC-SCH-05 | Manage subjects | Authorized administrator |
| UC-SCH-06 | Configure school calendar | Authorized administrator |
| UC-SCH-07 | Configure system policies | Authorized administrator |

## 4. Student and Admission Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-STU-01 | Register admission inquiry | Admissions Officer |
| UC-STU-02 | Create applicant profile | Admissions Officer |
| UC-STU-03 | Submit admission application | Admissions Officer / Applicant |
| UC-STU-04 | Verify documents | Admissions Officer |
| UC-STU-05 | Review admission application | Authorized reviewer |
| UC-STU-06 | Approve or reject admission | Authorized authority |
| UC-STU-07 | Convert applicant to student | Admissions Officer |
| UC-STU-08 | Allocate class and section | Authorized administrator |
| UC-STU-09 | Promote student | Authorized administrator |
| UC-STU-10 | Process student transfer | Authorized administrator |
| UC-STU-11 | Process student withdrawal | Authorized administrator |

## 5. Staff Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-HR-01 | Register staff member | Authorized HR user |
| UC-HR-02 | Update staff profile | Authorized HR user |
| UC-HR-03 | Assign department | Authorized HR user |
| UC-HR-04 | Assign teacher subjects | Authorized administrator |
| UC-HR-05 | Submit leave request | Staff member |
| UC-HR-06 | Review leave request | Authorized approver |
| UC-HR-07 | Manage workload | Authorized administrator |
| UC-HR-08 | Process staff separation | Authorized authority |

## 6. Attendance Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-ATT-01 | Mark student attendance | Teacher |
| UC-ATT-02 | Mark staff attendance | Authorized user |
| UC-ATT-03 | Review daily attendance | Principal / authorized user |
| UC-ATT-04 | Submit attendance correction | Authorized user |
| UC-ATT-05 | Approve attendance correction | Authorized approver |
| UC-ATT-06 | Generate attendance report | Authorized user |
| UC-ATT-07 | Notify guardian about absence | System |

## 7. Timetable Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-TIME-01 | Configure periods | Authorized administrator |
| UC-TIME-02 | Create class timetable | Authorized scheduler |
| UC-TIME-03 | Allocate teacher | Authorized scheduler |
| UC-TIME-04 | Allocate room | Authorized scheduler |
| UC-TIME-05 | Detect conflicts | System |
| UC-TIME-06 | Publish timetable | Authorized approver |
| UC-TIME-07 | View timetable | Teacher / Student |

## 8. Academic and Homework Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-ACA-01 | Manage syllabus | Authorized teacher |
| UC-ACA-02 | Record lesson progress | Teacher |
| UC-ACA-03 | Create homework | Teacher |
| UC-ACA-04 | View homework | Student |
| UC-ACA-05 | Review assignment | Teacher |
| UC-ACA-06 | Monitor academic progress | Authorized academic user |

## 9. Examination Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-EXAM-01 | Create examination | Examination Controller |
| UC-EXAM-02 | Prepare date sheet | Examination Controller |
| UC-EXAM-03 | Manage examination eligibility | Examination Controller |
| UC-EXAM-04 | Submit student marks | Teacher |
| UC-EXAM-05 | Verify marks | Examination Controller |
| UC-EXAM-06 | Calculate results | System |
| UC-EXAM-07 | Review results | Authorized reviewer |
| UC-EXAM-08 | Approve publication | Authorized authority |
| UC-EXAM-09 | Publish results | Authorized user |
| UC-EXAM-10 | Request result correction | Authorized user |

## 10. Financial Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-FIN-01 | Configure fee structure | Authorized financial administrator |
| UC-FIN-02 | Generate challan | Accountant |
| UC-FIN-03 | Record fee payment | Accountant |
| UC-FIN-04 | Generate receipt | System |
| UC-FIN-05 | Review outstanding fees | Accountant |
| UC-FIN-06 | Submit expense request | Authorized requester |
| UC-FIN-07 | Approve expense | Authorized approver |
| UC-FIN-08 | Record approved expense | Accountant |
| UC-FIN-09 | Generate financial report | Authorized user |
| UC-FIN-10 | Reconcile financial records | Accountant |

## 11. Library Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-LIB-01 | Add catalogue entry | Librarian |
| UC-LIB-02 | Register physical copy | Librarian |
| UC-LIB-03 | Issue book | Librarian |
| UC-LIB-04 | Return book | Librarian |
| UC-LIB-05 | Renew book | Librarian |
| UC-LIB-06 | Reserve book | Authorized user |
| UC-LIB-07 | Record damage or loss | Librarian |
| UC-LIB-08 | Generate circulation report | Librarian |

## 12. Transport Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-TRANS-01 | Register vehicle | Transport Manager |
| UC-TRANS-02 | Register driver | Transport Manager |
| UC-TRANS-03 | Create route | Transport Manager |
| UC-TRANS-04 | Configure route stops | Transport Manager |
| UC-TRANS-05 | Allocate student | Authorized transport user |
| UC-TRANS-06 | Review vehicle capacity | Transport Manager |
| UC-TRANS-07 | Record maintenance | Transport Manager |
| UC-TRANS-08 | Record incident | Transport Manager |

## 13. AI Use Cases

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-AI-01 | Ask natural-language question | Authorized user |
| UC-AI-02 | Retrieve authorized school information | AI service |
| UC-AI-03 | Generate report summary | Authorized user |
| UC-AI-04 | Suggest operational improvements | AI service |
| UC-AI-05 | Prepare an approval request | Authorized user |
| UC-AI-06 | Execute a permitted confirmed action | Authorized user and AI |
| UC-AI-07 | Escalate restricted action | AI service |

## 14. Notifications and Reports

| ID | Use Case | Primary Actor |
|---|---|---|
| UC-NOT-01 | Receive in-app notification | All authorized users |
| UC-NOT-02 | Send approved WhatsApp notification | System |
| UC-NOT-03 | Send email | System |
| UC-REP-01 | Generate report | Authorized user |
| UC-REP-02 | Export PDF | Authorized user |
| UC-REP-03 | Export Excel | Authorized user |
| UC-REP-04 | Review audit history | Authorized auditor |

## 15. General Use Case Preconditions

Unless a specific use case defines otherwise:

- The user must have an active account.
- The user must be authenticated.
- The user must have required permissions.
- The relevant school configuration must exist.
- The requested record must be within the user's access scope.

## 16. General Postconditions

A successful operation must:

- Save valid changes.
- Preserve related data consistency.
- Record required audit information.
- Trigger appropriate notifications or events.
- Return a clear result to the user.

A failed operation must not leave partial inconsistent data.

## 17. Detailed Use Case Requirement

Before implementation, every critical use case must be expanded with:

- Use case ID.
- Actors.
- Preconditions.
- Trigger.
- Main success flow.
- Alternative flows.
- Exception flows.
- Business rules.
- Permissions.
- Data changes.
- Audit events.
- Notifications.
- Acceptance criteria.
- Test scenarios.