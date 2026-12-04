# Mobile Push Notification System

**File:** `docs/communication/PUSH-NOTIFICATIONS.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Firebase Cloud Messaging (FCM) & APNs

- FCM token registration associated with authenticated `userId` and `deviceId`.
- Deep-linking payloads transport `notificationId` and `targetRoute` (revalidating backend RBAC upon click).
