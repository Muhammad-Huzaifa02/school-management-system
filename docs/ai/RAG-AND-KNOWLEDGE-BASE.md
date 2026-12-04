# Retrieval-Augmented Generation (RAG) and Knowledge Base

**File:** `docs/ai/RAG-AND-KNOWLEDGE-BASE.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. RAG Architecture & Ingestion

- Document ingestion pipeline: Text extraction -> Chunking -> Vector Indexing -> RBAC metadata tagging.
- Retrieved context passages are filtered by user permissions before being passed to LLM prompts.
- All RAG responses cite official source document titles and section numbers.
