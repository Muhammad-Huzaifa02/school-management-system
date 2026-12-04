# User Roles and Actors Specification

## 1. Purpose

This document defines the actors, responsibilities, and authority boundaries of the school management system.

## 2. Administrative Roles

### 2.1 Owner

**Purpose:** Institutional oversight and governance.

Responsibilities:
- Monitor school performance.
- Review financial performance.
- Review staff and operational performance.
- Approve reserved financial and administrative requests.
- Review escalated complaints.
- Review institutional reports.
- Manage approved governance settings.

Restrictions:
- Does not directly edit ordinary operational records.
- Cannot delete audit history.
- Cannot bypass documented approval and security controls.

### 2.2 Principal

**Purpose:** Overall day-to-day school administration.

Responsibilities:
- Supervise school operations.
- Manage academic and administrative activities.
- Monitor staff performance.
- Review attendance and academic progress.
- Manage delegated approvals.
- Escalate Owner-reserved decisions.

Restrictions:
- Cannot exceed delegated authority.
- Cannot change Owner-reserved limits.
- Must follow financial and HR approval policies.

### 2.3 Vice Principal

**Purpose:** Support the Principal and manage delegated activities.

Responsibilities:
- Supervise assigned departments.
- Monitor attendance.
- Coordinate academic activities.
- Monitor assigned teachers.
- Manage explicitly delegated workflows.

Restrictions:
- Cannot exceed delegated authority.
- Cannot modify the Principal's or Owner's reserved authority.
- Delegations must be recorded.

### 2.4 Teacher

**Purpose:** Deliver and manage assigned educational activities.

Responsibilities:
- View assigned classes.
- View assigned subjects.
- Record student attendance.
- Manage lessons and syllabus progress.
- Create homework.
- Submit marks.
- Review student academic performance.

Restrictions:
- Cannot access unassigned student records without authorization.
- Cannot independently finalize results.
- Cannot approve their own restricted leave.
- Cannot modify finalized marks outside authorized correction workflows.

### 2.5 Accountant

**Purpose:** Manage school financial records and transactions.

Responsibilities:
- Manage fee challans.
- Record fee payments.
- Manage outstanding balances.
- Maintain financial ledgers.
- Record authorized expenses.
- Prepare financial reports.
- Coordinate payroll records.
- Support reconciliation.

Restrictions:
- Cannot approve their own restricted expense requests.
- Cannot independently authorize exceptional waivers.
- Cannot change finalized transactions without an authorized workflow.
- Cannot bypass approval thresholds.

### 2.6 Admissions Officer

**Purpose:** Manage admissions and enrollment activities.

Responsibilities:
- Manage admission inquiries.
- Register applicants.
- Collect required documents.
- Coordinate admission assessments.
- Prepare admission recommendations.
- Track application progress.
- Convert approved applicants into student records.

Restrictions:
- Cannot independently authorize financial concessions.
- Cannot bypass admission decisions reserved for another authority.
- Cannot create active enrollment from an unapproved application.

### 2.7 Examination Controller

**Purpose:** Manage examination administration and result governance.

Responsibilities:
- Create examinations.
- Prepare examination schedules.
- Manage examination eligibility.
- Coordinate date sheets.
- Manage seating and invigilation.
- Collect and verify marks.
- Calculate and review results.
- Coordinate result publication.
- Generate report cards.

Restrictions:
- Cannot change finalized results without an authorized correction process.
- Cannot expose restricted examination materials.
- Cannot bypass verification and publication controls.

### 2.8 Librarian

**Purpose:** Manage library resources and circulation.

Responsibilities:
- Maintain catalogue.
- Manage physical inventory.
- Issue and return books.
- Manage renewals and reservations.
- Track overdue books.
- Maintain damage and loss records.
- Generate library reports.

Restrictions:
- Cannot independently record financial payments outside authorized financial processes.
- Must follow approved procurement and disposal workflows.
- Library charges must not automatically impose educational-service restrictions.

### 2.9 Transport Manager

**Purpose:** Manage school transport operations and student safety.

Responsibilities:
- Maintain vehicles.
- Maintain driver records.
- Manage routes and stops.
- Allocate students.
- Monitor capacity.
- Record maintenance.
- Record transport incidents.
- Coordinate authorized parent communications.

Restrictions:
- Cannot access unrelated student records.
- Must follow vehicle safety requirements.
- Cannot bypass procurement approval controls.
- Student location information must be restricted.

## 3. Supporting User Groups

### 3.1 Student

Responsibilities:
- View own profile information permitted by policy.
- View timetable.
- View attendance.
- View homework.
- View examination information.
- View published results.
- View authorized fee information.

Restrictions:
- Cannot view another student's private records.
- Cannot modify official academic or financial records.

### 3.2 Parent/Guardian

Responsibilities:
- View linked child or ward information.
- View authorized attendance.
- View published academic information.
- View relevant fee information.
- Receive approved notifications.
- Submit permitted requests.

Restrictions:
- Can access only verified linked student records.
- Cannot view unrelated students.
- Cannot change official school records directly.

## 4. Identity and Account Model

A person and a user account are separate concepts.

The system should support:

- Person records.
- User accounts.
- Role assignments.
- Permission assignments.
- Portal access.
- Session management.
- Account lifecycle.
- Parent-to-student relationships.
- Staff-to-account relationships.

A person may have multiple approved responsibilities if institutional policy permits.

## 5. Role Assignment

- Role assignments must be authorized.
- Role changes must be audited.
- Expired or revoked assignments must stop granting access.
- Temporary delegation must include scope and expiry.
- Role names must not be treated as the only authorization check.

## 6. Actor Interaction

Actors interact with the system through authorized portals and APIs.

All actions must be checked against:

1. Authentication status.
2. Role assignment.
3. Permission.
4. Record ownership or scope.
5. Workflow state.
6. Approval authority.
7. Applicable restrictions.

## 7. Governance

Detailed permissions are defined in:

`docs/governance/role-permission-matrix.md`

Approval authority is defined in:

`docs/governance/approval-authority-matrix.md`

Record-level access is defined in:

`docs/governance/record-level-access-rules.md`

These documents must be consistent with this actor specification.