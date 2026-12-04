# Database Integration Testing & Validation Plan

**File:** `docs/database/DATABASE-TEST-PLAN.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Document Status:** Technical Specification Baseline  

---

## 1. Test Coverage Scope

1. **Foreign Key Integrity Tests:** Verify cascaded/restricted deletions behave according to specification.
2. **Unique Constraint Tests:** Assert duplicate admission numbers, employee numbers, or payment references throw database exceptions.
3. **Transaction Rollback Tests:** Validate that failed payment posting or student enrollment operations revert all sub-queries cleanly.
4. **Precision Tests:** Assert monetary calculations rounded to 2 decimal places in PKR do not introduce floating point errors.
