# WebSocket and Real-Time Communication Contracts

**File:** `docs/api-and-integrations/REALTIME-API-CONTRACTS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. WebSocket Architecture

- NestJS WebSocket Gateway running over `wss://` in production.
- Connection requires JWT authentication token.
- Channel subscriptions are RBAC-filtered (e.g. `user:{userId}`, `role:{roleId}`, `class:{classId}`).

---

## 2. Event Envelope Standard

```json
{
  "eventId": "evt_550e8400",
  "eventType": "notification.created",
  "eventVersion": 1,
  "occurredAt": "2025-03-30T09:30:00Z",
  "data": {
    "notificationId": "ntf_12345"
  }
}
```

Persistent REST endpoints remain the authoritative source of truth. WebSockets provide live refresh signals only.
