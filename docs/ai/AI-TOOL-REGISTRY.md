# AI Tool Registry and Permission Contracts

**File:** `docs/ai/AI-TOOL-REGISTRY.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Tool Execution Pipeline

```mermaid
flowchart LR
    A[Model Tool Request] --> B[Validate Registered Tool Name]
    B --> C[Validate Input DTO Schema]
    C --> D[Check User RBAC & Scope]
    D --> E[Execute via Backend NestJS Service]
    E --> F[Filter & Redact Sensitive Output]
    F --> G[Return to AI Agent]
```

---

## 2. Tool Contract Interface

Every registered tool must explicitly declare `category` (`read`, `draft`, `propose`, `action`), `requiredPermissions`, `riskLevel`, and `requiresConfirmation`. Unknown tool names requested by LLM models are immediately rejected by the backend registry.
