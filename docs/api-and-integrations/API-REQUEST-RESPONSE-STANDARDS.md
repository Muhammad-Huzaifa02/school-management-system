# Common API Request and Response Contracts

**File:** `docs/api-and-integrations/API-REQUEST-RESPONSE-STANDARDS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Standard Response Schemas

### Standard Success Response
```json
{
  "success": true,
  "data": {},
  "meta": {
    "requestId": "req_550e8400",
    "timestamp": "2025-03-30T09:30:00Z"
  }
}
```

### Standard Collection Response
```json
{
  "success": true,
  "data": [],
  "meta": {
    "requestId": "req_550e8400",
    "pagination": {
      "page": 1,
      "pageSize": 20,
      "totalItems": 120,
      "totalPages": 6
    }
  }
}
```

### Standard Error Response
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The submitted information is invalid.",
    "details": [
      {
        "field": "admissionDate",
        "code": "INVALID_DATE",
        "message": "Enter a valid admission date."
      }
    ]
  },
  "meta": {
    "requestId": "req_550e8400",
    "timestamp": "2025-03-30T09:30:00Z"
  }
}
```

---

## 2. Idempotency & Optimistic Concurrency

- **Idempotency Keys:** Mandatory header `Idempotency-Key` for financial payments, expense submissions, and approval commands to prevent duplicate transactions.
- **Optimistic Concurrency:** State updates require `version` matching to prevent lost updates.
