# Student and Parent Roles, Identity and Access Control (SPP-IAM-002)

**File:** `docs/student-and-parent-portal/architecture/STUDENT-PARENT-IDENTITY-AND-ACCESS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document ID:** SPP-IAM-002  
**Version:** 1.0  

---

## 1. Guardian Relationship & Multi-Child Selection

- Parent accounts map to verified `student_guardians` relations in PostgreSQL.
- Parent portal features an authorized Child Selector (`studentId` parameter). Every child selection switch revalidates backend relationship scope.
