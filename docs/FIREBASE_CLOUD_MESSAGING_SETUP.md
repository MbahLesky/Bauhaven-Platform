# Firebase Cloud Messaging (FCM) Push Notification Architecture & Setup

This guide details the end-to-end implementation and configuration of Push Notifications across all Bauhaven applications (Mobile Flutter apps, Web portals, and Supabase Edge Functions) using the Firebase Cloud Messaging (FCM) HTTP v1 API.

---

## 1. Firebase Project Identification & App Registrations

- **Project ID**: `bauhaven-app`
- **Project Number**: `801770961625`
- **Service Account**: `firebase-adminsdk-fbsvc@bauhaven-app.iam.gserviceaccount.com` (key bundled at root and in Edge Function fallback)

### Registered Client Apps

| Platform | App Identifier / Bundle ID | Firebase App ID | Configuration Location |
| :--- | :--- | :--- | :--- |
| **Android Hub** | `com.bauhaven.app.hub` | `1:801770961625:android:cf9e1a595044dfc7a45cc8` | `bauhaven-hub2/android/app/google-services.json` |
| **Android Admin** | `com.bauhaven.app.admin` | `1:801770961625:android:59f5e81037d16525a45cc8` | `bauhaven-admin/android/app/google-services.json` |
| **Web Hub & Admin** | Web Browser Client | `1:801770961625:web:45b236f204ef2146a45cc8` | `.env.local` in Web apps |

---

## 2. Architecture & Flow

```mermaid
flowchart TD
    subgraph Triggering Events
        A1[Task Assignment] --> D1[notify-task-assignment]
        A2[Absence Request Decided] --> D2[sendPushNotification Server Action]
        A3[New Absence Submitted] --> D2
        A4[Announcements / Broadcasts] --> D2
    end

    subgraph Backend Dispatcher
        D1 --> E1[Supabase Edge Function: send-push-notification]
        D2 --> E1
        E1 --> O1[Google OAuth2 RS256 Token Exchange]
        O1 --> F1[FCM HTTP v1: /projects/bauhaven-app/messages:send]
    end

    subgraph Client Receivers
        F1 --> M1[Android: Bauhaven Hub\ncom.bauhaven.app.hub]
        F1 --> M2[Android: Bauhaven Admin\ncom.bauhaven.app.admin]
        F1 --> W1[Web: Bauhaven Academy Web\nfirebase-messaging-sw.js]
        F1 --> W2[Web: Bauhaven Admin Web\nfirebase-messaging-sw.js]
    end

    subgraph Persistence & Audit
        E1 --> DB1[(fcm_device_tokens)]
        E1 --> DB2[(public.notifications table)]
    end
```

---

## 3. Flutter Mobile Implementation (`bauhaven-hub2` & `bauhaven-admin`)

### Dependencies
- `firebase_core: ^5.1.0`
- `firebase_messaging: ^17.0.1`

### Native Android Configuration
1. **Google Services Plugin**:
   - `android/settings.gradle.kts`: `id("com.google.gms.google-services") version "4.4.2" apply false`
   - `android/app/build.gradle.kts`: `id("com.google.gms.google-services")`
2. **Permissions**:
   - `android/app/src/main/AndroidManifest.xml`:
     - `<uses-permission android:name="android.permission.INTERNET"/>`
     - `<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>` (Android 13+ runtime permissions)
3. **App Credentials**:
   - Valid `google-services.json` placed directly in `android/app/` for both apps.

### Dart Service Layer (`PushNotificationService`)
- Located at `lib/core/services/push_notification_service.dart`.
- Manages:
  - Background handler `@pragma('vm:entry-point') _firebaseMessagingBackgroundHandler`.
  - Permission requests via `messaging.requestPermission()`.
  - Modern token subscription via `messaging.onRegistered.listen(...)`.
  - Automatic token synchronization with Supabase via `register_fcm_token` RPC upon login or auth refresh.
  - Foreground message listener `FirebaseMessaging.onMessage`.

---

## 4. Web Application Implementation (`Bauhaven-Academy-Web` & `Bauhaven-Admin-Web`)

### Web Push Configuration
- Environment variables in `.env.local`:
  ```env
  NEXT_PUBLIC_FIREBASE_API_KEY=AIzaSyDGnGYDfcHmZkl5IQ24tACakMk5X3hIDMM
  NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=bauhaven-app.firebaseapp.com
  NEXT_PUBLIC_FIREBASE_PROJECT_ID=bauhaven-app
  NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=bauhaven-app.firebasestorage.app
  NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=801770961625
  NEXT_PUBLIC_FIREBASE_APP_ID=1:801770961625:web:45b236f204ef2146a45cc8
  NEXT_PUBLIC_FIREBASE_VAPID_KEY=BJVuiuim_p6envdUNT4sA4wGa_J8Uo1lyuQ1UsXi05ELfCyksd5SGUjntM586ciNt7GoHg_7_-TMwa2AIMGYzUM
  ```
- **Service Worker**: `public/firebase-messaging-sw.js` handles background push display and click-through navigation.
- **Push Dispatcher**: `src/lib/push-dispatcher.ts` provides reusable server-side dispatching to the `send-push-notification` Edge Function.

---

## 5. Backend Edge Function (`send-push-notification`)

- Path: `Bauhaven-Platform/supabase/functions/send-push-notification/`
- Dispatches FCM messages using Google OAuth2 RS256 JWT tokens.
- **Multi-tenant fallback**:
  1. Checks `FIREBASE_SERVICE_ACCOUNT` / `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY` environment variables.
  2. Falls back seamlessly to bundled `service-account.json` if environment secrets are omitted.
- **Features**:
  - Direct profile ID targeting (queries `fcm_device_tokens`).
  - Topic/Broadcast messaging (`admin_requests`, `announcements`).
  - Native Android (`priority: high`, `sound: default`, `channel_id: default_channel`) and iOS APNs payloads.
  - Automatic stale token cleanup on `UNREGISTERED` / `INVALID_ARGUMENT`.
  - Audit logging into `public.notifications` table.

---

## 6. Verification Checklist

- [x] FCM HTTP v1 REST authentication tested & verified (HTTP 200).
- [x] Android apps registered in Firebase (`bauhaven-app`).
- [x] `google-services.json` deployed to `bauhaven-hub2` and `bauhaven-admin`.
- [x] Kotlin DSL Gradle configuration applied to both mobile projects.
- [x] Dart analysis: 0 issues across both mobile apps.
- [x] Flutter unit & widget tests: 100% passing (25/25 Hub, 50/50 Admin).
- [x] Web test suite: 100% passing (526/526 Admin Web, 132/132 Academy Web).
- [x] App build numbers incremented:
  - `bauhaven-hub2`: `1.1.2+5`
  - `bauhaven-admin`: `1.2.2+9`
  - `Bauhaven-Admin-Web`: `0.1.2`
  - `Bauhaven-Academy-Web`: `0.1.2`
