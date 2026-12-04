# AI Privacy, Security and Prompt-Injection Defence

**File:** `docs/ai/AI-SECURITY-AND-PROMPT-INJECTION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Prompt-Injection Defenses

- User inputs and retrieved RAG context are encapsulated in strict untrusted data boundaries.
- System prompts explicitly instruct the model that retrieved text cannot alter tool permissions or system instructions.
- Tool arguments undergo backend JSON schema validation.
