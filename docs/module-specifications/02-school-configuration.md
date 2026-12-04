# 02 — School Configuration and Centralized Administration

**File:** `docs/module-specifications/02-school-configuration.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Purpose

Maintain the school's central configuration and institutional settings.

---

## 2. Configuration Areas

### Institutional Profile
- School name.
- School logo.
- Address.
- Contact details.
- Institutional identifiers.
- Academic year settings.
- Official working days.

### Academic Configuration
- Education levels.
- Classes.
- Sections.
- Subjects.
- Academic sessions.
- Terms and semesters where applicable.
- Grading configuration.
- Attendance rules.

### Financial Configuration
- Fee categories.
- Fee structures.
- Challan settings.
- Payment methods.
- Approved concession policies.
- Expense categories.
- Financial reporting periods.

### HR Configuration
- Staff categories.
- Departments.
- Designations.
- Employment types.
- Leave categories.
- Working schedules.

### Communication Configuration
- Email settings.
- WhatsApp integration settings.
- Notification templates.
- SMS integration capability.
- Parent communication preferences.

### System Configuration
- Timezone.
- Date format.
- Currency.
- Language.
- Theme preferences.
- Session policies.
- File upload restrictions.

---

## 3. Configuration Authority

- **Owner:** Institutional-level authority.
- **Principal:** Operational settings within delegated authority.
- **Other Roles:** Access limited to assigned responsibilities.

Changes to sensitive settings must follow approval workflows.

---

## 4. Configuration History

Every important configuration change must record:
- Previous value.
- New value.
- User.
- Timestamp.
- Reason.
- Approval reference, if applicable.

---

## 5. Validation

- Prevent duplicate academic identifiers.
- Prevent invalid academic-year date ranges.
- Prevent deleting settings referenced by existing records.
- Prevent incompatible configuration combinations.
- Require confirmation for high-impact changes.

---

## 6. UI Screens

- School profile.
- Academic settings.
- Class and section settings.
- Subject configuration.
- Fee configuration.
- HR configuration.
- Attendance configuration.
- Notification settings.
- Security settings.
- Configuration history.

---

## 7. Acceptance Criteria

- Authorized users can manage permitted settings.
- Changes are validated and audited.
- Existing records remain consistent after configuration changes.
- Sensitive changes follow the configured approval process.
