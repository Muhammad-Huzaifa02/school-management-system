# Natural-Language Query and Data Retrieval

**File:** `docs/ai/NATURAL-LANGUAGE-QUERY-AND-RETRIEVAL.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Structured Query Plan Pipeline

1. User submits natural-language prompt.
2. Intent router extracts entity & scope requirements.
3. System converts prompt into a **Validated Structured Query Plan** (JSON).
4. Query plan executes deterministically via NestJS domain services (never raw LLM SQL execution).
5. Output filters PII before passing to LLM for summary synthesis.
