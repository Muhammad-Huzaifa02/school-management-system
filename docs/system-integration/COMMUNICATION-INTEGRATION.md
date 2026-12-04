# Communication Integration

**File:** `docs/system-integration/COMMUNICATION-INTEGRATION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Business Event to Communication Dispatch

Business modules emit events -> Central Communication Module consumes events -> Recipient consent/preference validation -> BullMQ dispatch queue -> Provider adapter (WhatsApp, Email, SMS, FCM).
