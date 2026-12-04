# Flutter Build and Distribution Pipeline

**File:** `docs/devops/FLUTTER-BUILD-AND-DISTRIBUTION.md`  
**Institution:** Govt. Central Model School, Lahore, Punjab, Pakistan  
**Version:** 1.0  

---

## 1. Multi-Platform Build Strategy

- **Flutter Web:** Compiled to WebAssembly/JS, deployed to CDN/NGINX.
- **Windows Desktop:** Built via `flutter build windows`, packaged as signed MSIX/installer.
- **Android:** Built via `flutter build appbundle`, signed with production keystore.
- **iOS:** Built on macOS runner via `flutter build ipa`, signed with Apple distribution certificate.
