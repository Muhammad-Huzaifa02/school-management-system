# WebSocket and Real-Time Communication

**File:** `docs/system-integration/WEBSOCKET-AND-REALTIME-COMMUNICATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Authenticated WebSocket Gateway

- NestJS WebSocket Gateway running over `wss://`.
- Channels scoped by user and role (`user:{userId}`, `role:{roleId}`).
- Sends lightweight update signals to trigger Flutter UI refreshes via REST APIs.
