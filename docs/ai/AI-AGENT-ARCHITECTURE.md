# AI Agent Architecture and Lifecycle

**File:** `docs/ai/AI-AGENT-ARCHITECTURE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Specialized Agent Roster

1. **School Information Agent:** Public policies & calendar queries (Read-only).
2. **Student Information Agent:** Student records & enrollment summaries (Read-only).
3. **Attendance Agent:** Attendance completeness & anomaly checks (Read-only).
4. **Academic & Timetable Agent:** Timetable analysis & lesson plan drafting (Read/Draft).
5. **Examination Agent:** Date sheets & marks completeness verification (Read-only).
6. **Finance Agent:** Authorized fee collection analysis (Read-only).
7. **Admissions Agent:** Incomplete document checks (Read/Draft).

---

## 2. Agent Execution Constraints

- Maximum agent handoffs: 3.
- Maximum tool calls per task: 10.
- Maximum synchronous execution timeout: 60 seconds.
