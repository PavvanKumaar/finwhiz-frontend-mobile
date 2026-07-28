## Context

This document defines the formal design models underpinning the `frontend-auth-alignment` change. All diagrams describe the **target** state; the current state is described in `proposal.md`.

---

## 1. AuthState Transition Diagram

```
                         ┌─────────────────────────────────────────────────────┐
                         │                   APP LAUNCH                        │
                         └─────────────────────────┬───────────────────────────┘
                                                   │
                                                   ▼
                                          ┌──────────────┐
                                          │  AuthInitial  │  (app started, no check run)
                                          └──────┬───────┘
                                                 │ validateSession()
                                                 ▼
                                        ┌────────────────┐
                                        │ AuthValidating  │  (GET /auth/session in flight)
                                        └───────┬────────┘
                              ┌──────────────────┼───────────────────┐
                         200  │                  │  401 + no token   │  network error
                              ▼                  ▼                   ▼
                   ┌──────────────────┐  ┌──────────────────┐  ┌──────────────┐
                   │ AuthAuthenticated │  │ AuthUnauthenticated│  │  AuthError   │
                   │ (user, session)  │  │                  │  │  (OfflineError│
                   └────────┬─────────┘  └────────┬─────────┘  │  /NetworkError│
                            │                     │             └──────┬───────┘
              ┌─────────────┼────────────┐        │ login()            │ retry
              │             │            │        ▼                   ▼
         session        logout()      token  ┌──────────────┐  ┌──────────────────┐
         expires         │           refresh  │ AuthLoggingIn│  │   AuthValidating  │
              │           │            │      └──────┬───────┘  └──────────────────┘
              ▼           ▼            ▼             │
    ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐
    │ AuthRefreshing│  │ AuthLoggingOut│  │  AuthAuthenticated│◄──────────────┐
    └──────┬───────┘  └──────┬───────┘  └──────────────────┘               │
     refresh│           logout│                  │                           │
    success │         success │          requires2FA=true                    │
           ▼                ▼                   ▼                    verifyTwoFactor()
    ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  success │
    │ AuthAuthenticated │  │ AuthUnauthenticated│  │ AuthRequires2FA  │──────────┘
    └──────────────────┘  └──────────────────┘  │ (maskedEmail)    │
                                                 └──────────────────┘
                                                   │            │
                                         cancel()  │            │ verifyTwoFactor()
                                                   ▼            │  failure
                                          ┌──────────────────┐  ▼
                                          │ AuthUnauthenticated│  ┌──────────────┐
                                          └──────────────────┘  │   AuthError   │
                                                                 │(invalidCreds) │
                                                                 └──────────────┘
```

**Transition table:**

| From | Event | To |
|---|---|---|
| `AuthInitial` | `validateSession()` called | `AuthValidating` |
| `AuthValidating` | `GET /auth/session` 200 | `AuthAuthenticated` |
| `AuthValidating` | `GET /auth/session` 401, no refresh token | `AuthUnauthenticated` |
| `AuthValidating` | `GET /auth/session` 401, refresh succeeds | `AuthAuthenticated` |
| `AuthValidating` | `OfflineError` | `AuthError(OfflineError)` |
| `AuthUnauthenticated` | `login()` called | `AuthLoggingIn` |
| `AuthLoggingIn` | `POST /auth/login` 200, no 2FA | `AuthAuthenticated` |
| `AuthLoggingIn` | `POST /auth/login` 200, `requires_2fa: true` | `AuthRequires2FA` |
| `AuthLoggingIn` | `POST /auth/login` 401 | `AuthError(invalidCredentials)` |
| `AuthLoggingIn` | `OfflineError` | `AuthError(OfflineError)` |
| `AuthRequires2FA` | `verifyTwoFactor()` success | `AuthAuthenticated` |
| `AuthRequires2FA` | `verifyTwoFactor()` failure | `AuthError(invalidCredentials)` |
| `AuthRequires2FA` | `cancel()` | `AuthUnauthenticated` |
| `AuthAuthenticated` | `logout()` called | `AuthLoggingOut` |
| `AuthAuthenticated` | Interceptor emits logout event | `AuthUnauthenticated` |
| `AuthAuthenticated` | Access token near-expiry (proactive) | `AuthRefreshing` |
| `AuthRefreshing` | Refresh success | `AuthAuthenticated` |
| `AuthRefreshing` | Refresh failure | `AuthUnauthenticated` |
| `AuthLoggingOut` | `DELETE /auth/sessions/:id` success | `AuthUnauthenticated` |
| `AuthError` | `retry()` | `AuthValidating` |

---

## 2. Auth Lifecycle: Cold Start

```
Time →

[App Launch]
     │
     ├─ [Web only] SessionRestorer.restoreBeforeRouterInit()
     │       │
     │       ├─ Read tokens from flutter_secure_storage
     │       ├─ Call GET /auth/session
     │       └─ Await result ──► AuthState settled
     │
     ├─ [All platforms] GoRouter constructed
     │       │
     │       └─ redirect() sees AuthInitial → send to /loading
     │
     ├─ AuthProvider.validateSession() called
     │       │
     │       ├─ [No token] → AuthUnauthenticated → GoRouter redirects to /login
     │       │
     │       └─ [Token exists] → GET /auth/session
     │               │
     │               ├─ [200] → AuthAuthenticated → GoRouter redirects to /home (or stored deep link)
     │               │
     │               └─ [401] → AuthInterceptor.refresh()
     │                       │
     │                       ├─ [Refresh 200] → Retry GET /auth/session → AuthAuthenticated
     │                       │
     │                       └─ [Refresh 401] → Clear tokens → AuthUnauthenticated → /login
     │
/loading screen visible throughout ──► single fade transition to destination
```

---

## 3. Token Lifecycle

```
                POST /auth/login 200
                        │
               ┌────────┴────────┐
               │  access_token   │  (short-lived, e.g. 15 min)
               │  refresh_token  │  (long-lived, e.g. 30 days)
               └────────┬────────┘
                        │ saved via TokenStorage.saveTokens()
                        │
              ┌─────────┴───────────┐
              │                     │
    ┌─────────▼──────────┐  ┌───────▼──────────┐
    │  flutter_secure_   │  │  AuthProvider     │
    │  storage (disk)    │  │  (in memory)      │
    │  ─ access_token    │  │  ─ UserModel      │
    │  ─ refresh_token   │  │  ─ SessionInfo    │
    └─────────┬──────────┘  └───────────────────┘
              │
              │ On each authenticated request:
              │   AuthInterceptor.onRequest reads access_token
              │   Attaches: Authorization: Bearer <access_token>
              │
              │ On 401 response:
              │   AuthInterceptor.onError:
              │     1. Read refresh_token from TokenStorage
              │     2. POST /auth/refresh { refresh_token }
              │     3. [Success] Save new access_token + refresh_token
              │              Retry original request once
              │     4. [Failure] Clear TokenStorage
              │              Emit logout event → AuthUnauthenticated
              │
              │ On explicit logout:
              │   TokenStorage.clear()
              │   AuthProvider: user = null, state = AuthUnauthenticated
              │   [Web] DELETE /auth/sessions/:id (server-side invalidation)
```

---

## 4. Retry Matrix

| HTTP Status | Path Type | Interceptor Action | AuthState Transition |
|---|---|---|---|
| 200 | Any | Pass through | — |
| 401 | Unauthenticated path (allow-list) | Pass through to caller | `AuthError(invalidCredentials)` if login; else no state change |
| 401 | Authenticated path, first occurrence | Attempt refresh → retry | `AuthRefreshing` (transparent to UI) |
| 401 | Authenticated path, second occurrence (after refresh) | Clear tokens; emit logout | `AuthUnauthenticated` |
| 403 | Any | Pass through as `ServerError(403)` | No state change |
| 429 | Any | Pass through as `ServerError(429)` | No state change; widget shows "Too many attempts" |
| 5xx | Any | Pass through as `ServerError(5xx)` | No state change; `isRetryable = true` |
| Timeout | Any | `NetworkError` | No state change; widget shows "Connection timed out" |
| No network | Any | `OfflineError` (before request) | No state change; widget shows "No internet" |
| DNS / TLS | Any | `NetworkError` | No state change |

---

## 5. Error Matrix

| AppError Subtype | Cause | `userMessage` | `isRetryable` | Widget Behaviour |
|---|---|---|---|---|
| `AuthError(invalidCredentials)` | 401 on login | "Incorrect email or password." | `false` | Inline error below form; fields remain editable |
| `AuthError(sessionExpired)` | Double-401 after refresh | "Your session has expired. Please log in again." | `false` | Redirect to `/login`; snackbar with message |
| `AuthError(accountLocked)` | 403 with `reason: locked` | "Your account has been locked. Contact support." | `false` | Redirect to `/login`; persistent error card |
| `AuthError(oauthCancelled)` | User dismissed OAuth sheet | "Sign-in cancelled." | `false` | Non-blocking inline message; form usable |
| `AuthError(oauthFailed)` | OAuth provider error | "Sign-in failed. Try again or use email." | `true` | Inline error with retry button |
| `ValidationError` | 422 with field errors | Per-field messages from server | `false` | Field-level inline error annotations |
| `OfflineError` | No connectivity | "No internet connection." | `true` | Full-screen offline banner with retry; auth button disabled |
| `NetworkError` | Timeout / DNS | "Could not reach the server. Check your connection." | `true` | Inline error with retry button |
| `ServerError(5xx)` | Backend error | "Something went wrong on our end. Try again." | `true` | Inline error with retry button |
| `ServerError(429)` | Rate limited | "Too many attempts. Wait a moment and try again." | `true` | Inline with countdown if `Retry-After` header present |

---

## 6. Navigation Matrix

| AuthState | Route Requested | Router Action | Screen Shown |
|---|---|---|---|
| `AuthInitial` | Any | Redirect to `/loading` | `LoadingScreen` |
| `AuthValidating` | Any | Redirect to `/loading` | `LoadingScreen` |
| `AuthAuthenticated` | `/login`, `/signup`, `/register` | Redirect to `/home` | `MainLayout` |
| `AuthAuthenticated` | `/home` or any app route | Allow | Requested screen |
| `AuthAuthenticated` | `/sessions` | Allow | `SessionsScreen` |
| `AuthUnauthenticated` | `/home` or any protected route | Redirect to `/login` (store return path) | `LoginScreen` |
| `AuthUnauthenticated` | `/login`, `/signup`, `/register` | Allow | Requested screen |
| `AuthRequires2FA` | Any except `/login` | Redirect to `/login` (2FA mode) | `LoginScreen` (2FA step) |
| `AuthLoggingIn` | Any | Block — stay on `/login` | `LoginScreen` (loading state) |
| `AuthLoggingOut` | Any | Block — stay on current | Current screen (loading overlay) |
| `AuthRefreshing` | Any | Allow — stay on current screen | Current screen (transparent) |
| `AuthError(OfflineError)` | Any | Stay on current + offline banner | Current screen + `OfflineBanner` |
| `AuthError(sessionExpired)` | Any | Redirect to `/login` | `LoginScreen` + snackbar |

---

## 7. OTP State Machine

```
                         idle
                          │
                          │ email blur (valid email)
                          ▼
                       sending ──────────────────► failed
                          │                          │
                     POST 200                        │ resend (if canResend)
                          │                          │
                          ▼                          │
                        sent ◄──────────────────────┘
                          │  starts countdown(expiresIn)
                          │
                ┌─────────┴────────────┐
      user taps │                      │ countdown hits 0
      "Verify"  │                      ▼
                ▼                   expired
            verifying                  │
                │                      │ resend
                │                      ▼
        ┌───────┴────────┐           sending
        │                │
      POST 200        POST 422
      (correct)       (incorrect)
        │                │
        ▼                ▼
     verified          failed
```

**State transitions:**

| State | Event | Next State |
|---|---|---|
| `idle` | Email blur, valid email | `sending` |
| `sending` | `POST /auth/otp/send` 200 | `sent` (timer = `expiresIn`) |
| `sending` | Network failure | `failed` |
| `sent` | User taps Verify | `verifying` |
| `sent` | Countdown reaches 0 | `expired` |
| `sent` | Resend tapped (cooldown = 0) | `sending` |
| `verifying` | `POST /auth/otp/verify` 200 | `verified` |
| `verifying` | `POST /auth/otp/verify` 422 | `failed` |
| `failed` | Resend tapped (cooldown = 0) | `sending` |
| `expired` | Resend tapped | `sending` |
| `verified` | Email field edited | `idle` (verification reset) |

**Never persist:** OTP state enum, countdown seconds, OTP code value.

---

## 8. Layered Architecture

```
┌────────────────────────────────────────────────────────────────────┐
│                           UI LAYER                                  │
│   LoginScreen  SignupPage  OtpPopup  SessionsScreen  OAuthButton   │
│   Reads: AuthState (sealed)                                         │
│   Reads: SignupProvider.verificationState (EmailVerificationState)  │
│   Emits: user intent (button taps, field changes)                   │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ context.read / watch
                              ▼
┌────────────────────────────────────────────────────────────────────┐
│                    PROVIDER / VIEWMODEL LAYER                        │
│   AuthProvider (AuthState, race-lock, lifecycle listener)           │
│   SignupProvider (EmailVerificationState, LoadingKey)               │
│   Exposes: AuthState stream, isLoadingFor(LoadingKey)               │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ injects / calls
                              ▼
┌────────────────────────────────────────────────────────────────────┐
│                       REPOSITORY LAYER                               │
│   AuthRepository (orchestrates login, session, oauth flows)         │
│   Returns: typed AppError on failure, model on success              │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ calls
                              ▼
┌────────────────────────────────────────────────────────────────────┐
│                       SERVICE / API LAYER                            │
│   AuthApi (login, register, me, 2FA)                               │
│   SessionApi (getSession, listSessions, revoke, revokeAll)          │
│   OAuthService (initiate, handleCallback, getProviders)             │
│   SignupApi (sendOtp, verifyOtp, signupWithEmail, signupWithOAuth)  │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ uses
                              ▼
┌────────────────────────────────────────────────────────────────────┐
│                       HTTP CLIENT LAYER                              │
│   ApiClient (Dio instances: backend, chatbot, dataMining)           │
│   ConnectivityService (online check before each request)            │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ contains
                              ▼
┌────────────────────────────────────────────────────────────────────┐
│                      INTERCEPTOR LAYER                               │
│   AuthInterceptor                                                   │
│   ├─ onRequest:  attach Bearer token (allow-list skip)              │
│   ├─ onResponse: pass through                                       │
│   └─ onError:    401 → refresh → retry-once → emit logout           │
│   TokenStorage   (flutter_secure_storage; access + refresh tokens)  │
│   UserCacheStorage (flutter_secure_storage; non-sensitive user data) │
└─────────────────────────────┬──────────────────────────────────────┘
                              │ calls
                              ▼
                         BACKEND API
                   GET  /auth/session
                   POST /auth/login
                   POST /auth/refresh
                   POST /auth/register
                   POST /auth/otp/send
                   POST /auth/otp/verify
                   GET  /auth/oauth/providers
                   POST /auth/oauth/callback
                   GET  /auth/me
                   GET  /auth/sessions
                   DELETE /auth/sessions/:id
                   DELETE /auth/sessions
```

---

## 9. State Persistence Policy

| Data | Storage | Notes |
|---|---|---|
| `access_token` | `flutter_secure_storage` | Cleared on logout |
| `refresh_token` | `flutter_secure_storage` | Cleared on logout |
| `user.id` | `flutter_secure_storage` (UserCacheStorage) | Cleared on logout |
| `user.email` | `flutter_secure_storage` (UserCacheStorage) | Cleared on logout |
| `user.fullName` | `flutter_secure_storage` (UserCacheStorage) | Cleared on logout |
| `user.avatarUrl` | `flutter_secure_storage` (UserCacheStorage) | Cleared on logout |
| `theme_mode` | `shared_preferences` (ThemeStorage) | Not cleared on logout |
| `AuthState` discriminant | **NEVER** | Always derived on launch via `validateSession()` |
| `isLoading` | **NEVER** | Ephemeral UI state |
| `AuthValidating` / `AuthLoggingIn` | **NEVER** | Ephemeral loading state |
| OTP countdown seconds | **NEVER** | Re-derived from backend `expiresIn` on each send |
| OTP code value | **NEVER** | Never written to storage; cleared on popup dismiss |
| `_pendingPassword` | **NEVER** | Held in memory for 2FA duration only; zeroed after use |
| `AuthError` message | **NEVER** | Re-derived on next operation |

---

## 10. Race Condition Prevention

```
AuthProvider._operationLock: Completer<void>? = null

login(email, password):
  if _operationLock != null:
    return _operationLock!.future  ← second caller waits on same future
  _operationLock = Completer()
  try:
    ... perform login ...
    _operationLock!.complete()
  catch e:
    _operationLock!.completeError(e)
  finally:
    _operationLock = null

Same pattern applies to: validateSession(), logout(), logoutAll()
```

**Guaranteed invariants:**
- At most one `POST /auth/login` in flight at any time
- At most one `GET /auth/session` in flight at any time
- At most one `POST /auth/refresh` in flight (coalesced by `AuthInterceptor`)
- OTP `sendOtp()` guarded by `EmailVerificationState.sending` — UI disables resend button during in-flight call

---

## 11. Web vs. Mobile Behaviour Summary

| Behaviour | Web | Android | iOS |
|---|---|---|---|
| Session restore on page refresh | `SessionRestorer.restoreBeforeRouterInit()` — blocks router construction until auth settled | N/A (process restart is cold start) | N/A |
| Logout on browser back | No — session persists; browser back navigates within app | N/A | N/A |
| Token storage | `flutter_secure_storage` (uses Web Crypto / IndexedDB) | `EncryptedSharedPreferences` | Keychain (`first_unlock`) |
| Resume validation | N/A (page visibility API could be used — out of scope) | `AppLifecycleState.resumed` → `validateSession()` if > 5 min stale | `AppLifecycleState.resumed` → `validateSession()` if > 5 min stale |
| Process recreation | N/A | Cold-start path; `validateSession()` called in `initState` | N/A (iOS suspends, not kills, under normal conditions) |
| Secure storage encryption | Browser-provided | `encryptedSharedPreferences: true` | `accessibility: first_unlock` |
| Screen reader | ARIA via Flutter Web semantics | TalkBack | VoiceOver |
