# Business Rules Specification

## 1. Purpose

This document defines mandatory business rules governing school operations and system behavior.

Business rules must be enforced by the backend and reflected consistently in the frontend.

## 2. Identity Rules

- BR-ID-001: Each student must have a unique institutional student identifier.
- BR-ID-002: Each staff member must have a unique employee identifier.
- BR-ID-003: A person record and a login account are separate entities.
- BR-ID-004: Multiple approved role assignments may belong to one user.
- BR-ID-005: Deactivated accounts must not access protected services.
- BR-ID-006: Guardian access must be linked to verified student relationships.

## 3. Student Rules

- BR-STU-001: An applicant must meet required admission conditions before enrollment.
- BR-STU-002: Student enrollment must reference a valid academic year.
- BR-STU-003: Class allocation must use valid classes and sections.
- BR-STU-004: Student promotion must preserve previous academic history.
- BR-STU-005: Student withdrawal must preserve historical records.
- BR-STU-006: Student transfers must preserve relevant academic and administrative history.
- BR-STU-007: Student records must not be deleted merely to correct an error.
- BR-STU-008: Corrections to important student records must be authorized and audited.

## 4. Academic Rules

- BR-ACA-001: Academic activity must be associated with a valid academic structure.
- BR-ACA-002: Teachers may access only their authorized assignments.
- BR-ACA-003: Syllabus progress must be associated with an assigned subject and class.
- BR-ACA-004: Academic grading must follow approved school grading configuration.
- BR-ACA-005: Historical academic records must remain identifiable by academic year and examination.

## 5. Attendance Rules

- BR-ATT-001: Attendance must reference a valid student or staff member.
- BR-ATT-002: Attendance must reference the applicable date and attendance session.
- BR-ATT-003: Attendance status must use an approved status catalogue.
- BR-ATT-004: Duplicate attendance entries for the same applicable attendance scope must be prevented.
- BR-ATT-005: Attendance corrections must record the original and corrected values.
- BR-ATT-006: Attendance corrections must follow authorized workflows.
- BR-ATT-007: Approved leave must be reflected according to configured attendance policy.
- BR-ATT-008: Attendance summaries must use the approved denominator and exclusion rules.

## 6. Timetable Rules

- BR-TIME-001: A published timetable must have a defined effective period.
- BR-TIME-002: A teacher must not have conflicting assignments.
- BR-TIME-003: A class or section must not have conflicting periods.
- BR-TIME-004: A room must not have conflicting allocations where exclusive use is required.
- BR-TIME-005: Teacher workload must follow approved limits.
- BR-TIME-006: Timetable revisions must preserve history.
- BR-TIME-007: AI-generated timetable proposals must pass the same validation as manually created timetables.

## 7. Examination Rules

- BR-EXAM-001: Examinations must belong to a configured academic period.
- BR-EXAM-002: Examination subjects must be valid for the relevant class.
- BR-EXAM-003: Marks must comply with configured maximum and minimum values.
- BR-EXAM-004: Submitted marks must be associated with an authorized teacher or source.
- BR-EXAM-005: Result calculations must use the approved grading configuration.
- BR-EXAM-006: Marks must be verified before final publication.
- BR-EXAM-007: Finalized results must be protected from ordinary editing.
- BR-EXAM-008: Result corrections must use an authorized workflow.
- BR-EXAM-009: Published results must preserve their publication history.

## 8. Financial Rules

- BR-FIN-001: Every financial transaction must have a valid date and category.
- BR-FIN-002: Financial transactions must maintain appropriate references.
- BR-FIN-003: A recorded payment must not be silently duplicated.
- BR-FIN-004: Financial corrections must be traceable.
- BR-FIN-005: Restricted expenses must follow configured approval limits.
- BR-FIN-006: A requester must not approve their own restricted request.
- BR-FIN-007: Exceptional fee concessions must follow authorized approval workflows.
- BR-FIN-008: Finalized financial records must not be modified through ordinary editing.
- BR-FIN-009: Financial reports must identify their reporting period.
- BR-FIN-010: Reconciliation differences must be recorded and reviewed.

## 9. Library Rules

- BR-LIB-001: Each physical book copy must have a unique copy identifier.
- BR-LIB-002: A copy cannot be issued to multiple borrowers simultaneously.
- BR-LIB-003: Returns must reference the correct issued copy.
- BR-LIB-004: Renewals must follow configured eligibility rules.
- BR-LIB-005: Overdue calculations must use configured calendar rules.
- BR-LIB-006: Fine calculations must follow approved policy.
- BR-LIB-007: Library financial payments must be recorded through authorized financial processes.
- BR-LIB-008: Library charges must not automatically restrict essential educational services.

## 10. Transport Rules

- BR-TRANS-001: A vehicle must have an active approved status before allocation.
- BR-TRANS-002: Driver assignments must satisfy approved qualification and validity checks.
- BR-TRANS-003: Student allocation must not exceed configured vehicle capacity.
- BR-TRANS-004: Transport assignments must reference valid routes and stops.
- BR-TRANS-005: Restricted student transport information must only be accessible to authorized users.
- BR-TRANS-006: Safety incidents must be recorded and escalated according to policy.

## 11. Approval Rules

- BR-APP-001: Approval authority must come from configured permissions and limits.
- BR-APP-002: Users must not approve their own restricted requests.
- BR-APP-003: Every approval decision must be recorded.
- BR-APP-004: Rejected requests must retain their history.
- BR-APP-005: Delegation must have a defined scope and expiry.
- BR-APP-006: Approval routes must not silently change after submission.
- BR-APP-007: Escalation must follow configured rules.
- BR-APP-008: Final approval must not bypass required prior approval stages.

## 12. AI Rules

- BR-AI-001: AI must operate under the requesting user's permissions.
- BR-AI-002: AI must not disclose unauthorized records.
- BR-AI-003: AI must not independently approve restricted actions.
- BR-AI-004: AI must not bypass business rules.
- BR-AI-005: AI-generated actions must use validated application services.
- BR-AI-006: Consequential permitted actions require appropriate confirmation.
- BR-AI-007: AI must identify uncertainty.
- BR-AI-008: AI must not modify finalized records without the required workflow.
- BR-AI-009: AI interactions must follow approved logging and privacy policies.

## 13. Audit Rules

- BR-AUD-001: Sensitive operations must create audit records.
- BR-AUD-002: Audit records must identify the actor.
- BR-AUD-003: Audit records must identify the affected record.
- BR-AUD-004: Audit records must include an appropriate timestamp.
- BR-AUD-005: Audit history must not be editable through ordinary application operations.
- BR-AUD-006: Audit access must be restricted.

## 14. Configuration Rules

- BR-CONFIG-001: Institutional policy values must be configurable.
- BR-CONFIG-002: Configuration changes must be authorized.
- BR-CONFIG-003: Configuration changes must be auditable.
- BR-CONFIG-004: Effective dates must be supported for policy changes where required.
- BR-CONFIG-005: Unconfirmed school policies must remain pending decisions.

## 15. Policy Approval

The rules in this document represent the project requirements baseline.

Any rule that depends on school-specific policy must be confirmed by the institution before production use.