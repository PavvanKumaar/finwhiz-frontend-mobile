## 0. Pre-work: Audit & Baseline
- [x] 0.1 Read all current auth-related files: `auth_provider.dart`, `auth_api.dart`, `api_client.dart`, `token_storage.dart`, `app_router.dart`, `login_screen.dart`, `signup_page.dart`, `signup_provider.dart`
- [x] 0.2 Enumerate every place in the codebase that reads `authProvider.status`, `authProvider.isLoading`, or `authProvider.errorMessage` — record the list as a migration checklist
- [x] 0.3 Enumerate every place that catches `ApiException` or calls `mapDioError()` directly
- [x] 0.4 Confirm `flutter_secure_storage` is the only persistence layer for tokens (no SharedPreferences or Hive usage in auth paths)
- [x] 0.5 Record current routing behavior on cold start (Web + Android + iOS) as a baseline for the flicker regression test

---

## 1. AppError Model
- [x] 1.1 Create `lib/core/models/app_error.dart` — `AppError` sealed class with subtypes: `NetworkError`, `AuthError` (with `AuthErrorKind` enum: `invalidCredentials`, `sessionExpired`, `accountLocked`, `oauthCancelled`, `oauthFailed`), `ValidationError(List<FieldError>)`, `ServerError(int statusCode, String? detail)`, `OfflineError`
- [x] 1.2 Migrate `mapDioError()` in `api_client.dart` to return `AppError` instead of `ApiException`; keep `ApiException` as a deprecated alias for `ServerError` until all call sites are updated
- [x] 1.3 Add `AppError.userMessage` getter — a human-readable string safe to display; no raw HTTP codes or stack traces
- [x] 1.4 Add `AppError.isRetryable` getter — `true` for `OfflineError` and `ServerError` (5xx), `false` for `AuthError` and `ValidationError`
- [x] 1.5 Write unit tests: each `AppError` subtype round-trips correctly from the relevant `DioException` or `SocketException`

---

## 2. AuthState Sealed Class
- [x] 2.1 Create `lib/core/auth/auth_state.dart` — `AuthState` sealed class with 9 states:
  - `AuthInitial` — app just started, no check has run
  - `AuthValidating` — `GET /auth/session` in flight on launch
  - `AuthAuthenticated(UserModel user, SessionInfo session)` — fully logged in
  - `AuthUnauthenticated` — no valid session
  - `AuthRefreshing` — access token refresh in flight (stays on current screen)
  - `AuthLoggingIn` — `POST /auth/login` in flight
  - `AuthRequires2FA(String maskedEmail)` — 2FA challenge active
  - `AuthLoggingOut` — logout in flight
  - `AuthError(AppError error)` — terminal error (e.g. unrecoverable 401)
- [x] 2.2 Add `AuthState.isLoading` getter — `true` for `Validating`, `Refreshing`, `LoggingIn`, `LoggingOut`
- [x] 2.3 Add `AuthState.isAuthenticated` getter — `true` only for `Authenticated`
- [x] 2.4 Add `AuthState.user` getter — returns `UserModel?`, non-null only when `Authenticated`
- [x] 2.5 Write unit tests: all getters across all 9 states

---

## 3. AuthInterceptor
- [x] 3.1 Extract `lib/core/network/auth_interceptor.dart` from the inline interceptor in `ApiClient._buildBackendDio()`
- [x] 3.2 Define `_unauthenticatedPaths` as an explicit allow-list: `['/auth/login', '/auth/register', '/auth/refresh', '/auth/otp/send', '/auth/otp/verify', '/auth/oauth/callback']`
- [x] 3.3 Implement `onRequest`: attach `Authorization: Bearer <token>` if token present and path not in allow-list
- [x] 3.4 Implement `onError` (retry-once): if 401 and path not in allow-list, attempt single refresh; on refresh success retry original request once; on second 401 or refresh failure: call `_emitLogout()`, clear tokens, propagate `AuthError(AuthErrorKind.sessionExpired)` — do NOT call `handler.next(error)` with raw DioException
- [x] 3.5 Coalesce concurrent 401s into a single in-flight refresh using a `Completer<String?>` — all queued requests receive the same new token when refresh resolves
- [x] 3.6 `_emitLogout()` fires on a `StreamController<void>` that `AuthProvider` listens to (replaces the current `onUnauthenticated` function pointer)
- [x] 3.7 Wire `AuthInterceptor` back into `ApiClient._buildBackendDio()`; remove old inline interceptor code
- [x] 3.8 Write unit tests: (a) token attached on authenticated request; (b) unauthenticated path skips token; (c) 401 triggers refresh then retry; (d) double-401 triggers logout; (e) concurrent 401s produce exactly one refresh call

---

## 4. ConnectivityService
- [x] 4.1 Create `lib/core/network/connectivity_service.dart` wrapping `connectivity_plus`
- [x] 4.2 Expose `Stream<bool> onlineStream` and `bool get isOnline`
- [x] 4.3 Add `AuthInterceptor.onRequest` fast-fail: if `!connectivityService.isOnline`, throw `OfflineError` immediately (no network call)
- [x] 4.4 Write unit tests: offline state produces `OfflineError`, not a timeout `NetworkError`

---

## 5. AuthRepository
- [x] 5.1 Create `lib/features/auth/data/auth_repository.dart` — thin adapter between `AuthProvider` and `AuthApi`/`SessionApi`
- [x] 5.2 Methods: `validateSession()`, `login()`, `verifyTwoFactor()`, `logout()`, `logoutAll()`, `refreshToken()`, `sendOtp()`, `verifyOtp()`, `loginWithOAuth(OAuthProviderConfig)`
- [x] 5.3 `AuthRepository` receives `AppError` from the service layer; does NOT catch and re-wrap — lets typed errors flow through
- [x] 5.4 Write unit tests with mocked `AuthApi`: each method maps the correct `AppError` subtype on failure

---

## 6. SessionApi
- [x] 6.1 Create `lib/features/auth/data/session_api.dart` with methods:
  - `getSession()` → `GET /auth/session` → `SessionInfo` (expiry, scopes, device)
  - `listSessions()` → `GET /auth/sessions` → `List<ActiveSession>`
  - `revokeSession(String sessionId)` → `DELETE /auth/sessions/:id`
  - `revokeAllSessions()` → `DELETE /auth/sessions`
- [x] 6.2 Define `SessionInfo`, `ActiveSession` models
- [x] 6.3 Implement `SessionApiStub` with canned data for testing pre-backend
- [x] 6.4 Write unit tests: each method, including the stub

---

## 7. AuthProvider Rewrite
- [x] 7.1 Replace `AuthStatus` enum and `_isLoading` bool with `AuthState` sealed class
- [x] 7.2 Rename `tryAutoLogin()` → `validateSession()` — calls `GET /auth/session`; emits `AuthValidating` → `AuthAuthenticated` or `AuthUnauthenticated`
- [x] 7.3 `login()` emits `AuthLoggingIn` → `AuthAuthenticated` | `AuthRequires2FA` | `AuthError`
- [x] 7.4 `logout()` emits `AuthLoggingOut` → `AuthUnauthenticated`
- [x] 7.5 Add race-condition guard: a `Completer?` lock that prevents concurrent `login()`, `logout()`, or `validateSession()` calls — second caller receives the in-flight result
- [x] 7.6 Subscribe to `AuthInterceptor.logoutStream`; on event, emit `AuthUnauthenticated` without another network call
- [x] 7.7 Remove hardcoded admin offline-bypass (`if (email == 'admin@email.com' && password == 'admin123')`) — note in commit message this is tracked separately
- [x] 7.8 Remove `_pendingEmail` / `_pendingPassword` storage — replaced by `AuthState.AuthRequires2FA` carrying only non-sensitive `maskedEmail`; actual credentials are passed through `verifyTwoFactor()` call parameters
- [x] 7.9 Write unit tests: cold start success, cold start failure (no token), 401 → logout event, race condition (two concurrent login calls), requires2FA flow, logoutAll flow

---

## 8. PersistencePolicy & State Restoration Rules
- [x] 8.1 Document `lib/core/network/token_storage.dart` with explicit `PersistencePolicy` comments:
  - **PERSIST:** `access_token`, `refresh_token`, `user_id`, `theme_mode`
  - **NEVER PERSIST:** `AuthState` discriminant, `isLoading`, `isValidating`, OTP countdown seconds, OTP code value, raw password, 2FA pending credentials
- [x] 8.2 Add `UserCacheStorage` — stores only non-sensitive user fields (`id`, `email`, `fullName`, `avatarUrl`) in `flutter_secure_storage`; cleared on logout
- [x] 8.3 Add `ThemeStorage` — persists `ThemeMode` in `shared_preferences` (non-sensitive)
- [x] 8.4 Verify `SignupProvider` never writes to storage during OTP flow

---

## 9. Route Guard Hardening
- [ ] 9.1 Expose `AuthProvider.sessionFuture` — a `Future<void>` that completes when the initial `validateSession()` finishes
- [ ] 9.2 Update `AppRouter.redirect`: if `state is AuthInitial || state is AuthValidating`, stall by redirecting to `/loading` (a transient screen with no auth content) — never return `null` during initialization
- [ ] 9.3 Add `/loading` route — renders the `LoadingScreen` (spinner on branded background); transitions out via a single fade when `AuthState` settles
- [ ] 9.4 Deep link handling: store the intended path in `AppRouter` when state is `AuthInitial`/`AuthValidating`; redirect there after authentication succeeds
- [ ] 9.5 Write integration tests: cold-start deep link to `/home` redirects to `/loading`, then to `/home` after auth confirms; unauthenticated deep link redirects to `/login` with return path preserved

---

## 10. Web-Specific Session Restoration
- [ ] 10.1 Create `lib/core/auth/session_restorer.dart`
- [ ] 10.2 `SessionRestorer.restoreBeforeRouterInit()` — async function called in `main()` before `GoRouter` is built on Web (`kIsWeb` guard)
- [ ] 10.3 Restorer calls `validateSession()` and awaits it; router is constructed only after resolution
- [ ] 10.4 On Web, `logout()` does NOT clear the session cookie (if any) mid-navigation — waits until the server confirms logout via `DELETE /auth/sessions/:id`
- [ ] 10.5 Write integration test: Web page refresh restores `AuthAuthenticated` without flicker to login

---

## 11. Mobile Lifecycle Observer
- [ ] 11.1 Create `lib/core/auth/app_lifecycle_observer.dart` implementing `WidgetsBindingObserver`
- [ ] 11.2 On `AppLifecycleState.resumed`: call `AuthProvider.validateSession()` if the last validation was > 5 minutes ago
- [ ] 11.3 On `AppLifecycleState.paused`: cancel any pending non-critical network requests (non-auth)
- [ ] 11.4 Register observer in `main()` for non-Web platforms
- [ ] 11.5 Android process recreation: `validateSession()` is always called on first `initState` regardless of lifecycle; no special case needed beyond the standard cold-start flow

---

## 12. OTP UX — Backend-Driven Countdown
- [ ] 12.1 Update `POST /auth/otp/send` response model to capture `expiresIn` (seconds) from backend
- [ ] 12.2 Remove `_resendCooldownSeconds = 30` constant from `SignupProvider`
- [ ] 12.3 `SignupProvider.sendOtp()` reads `response.expiresIn` and passes it to `_startCooldown(seconds: expiresIn)`
- [ ] 12.4 OTP popup displays countdown as `MM:SS` derived from `expiresIn`
- [ ] 12.5 On OTP expiry (countdown hits zero), auto-advance popup state to `expired`; show "Code expired — tap Resend" message; "Verify" button disabled
- [ ] 12.6 Write unit tests: countdown initialized from `expiresIn`, not hardcoded; expiry disables verify button

---

## 13. Provider-Agnostic OAuth
- [ ] 13.1 Create `lib/features/auth/data/oauth_config.dart` — `OAuthProviderConfig(id, displayName, iconAsset, brandColor)` populated from `GET /auth/oauth/providers` response
- [ ] 13.2 Create `lib/features/auth/presentation/widgets/oauth_button.dart` — generic `OAuthButton(config: OAuthProviderConfig)` widget; no Google-specific code
- [ ] 13.3 Replace `google_signup_button.dart` with a list of `OAuthButton` instances driven by the config list from `SessionApi`
- [ ] 13.4 Error mapping: OAuth errors (`cancelled`, `network_error`, `provider_error`, `account_exists`) map to `AuthError(AuthErrorKind.oauthCancelled)` or `AuthError(AuthErrorKind.oauthFailed)` — never displayed as raw provider messages
- [ ] 13.5 Write unit tests: config-driven rendering (2 providers → 2 buttons), cancellation maps to correct `AppError`, success skips OTP

---

## 14. Scoped Loading States
- [ ] 14.1 Define `LoadingKey` enum in auth context: `loginButton`, `otpSend`, `otpVerify`, `googleOAuth`, `logoutButton`, `sessionList`, `revokeSession`
- [ ] 14.2 `AuthProvider` and `SignupProvider` expose `bool isLoadingFor(LoadingKey key)` instead of a global `isLoading` bool
- [ ] 14.3 Update all auth widgets to disable only the control with the matching `LoadingKey`; all other controls remain interactive
- [ ] 14.4 Write widget tests: while `loginButton` is loading, the email/password fields remain enabled

---

## 15. Session Management UI
- [ ] 15.1 Create `lib/features/auth/presentation/sessions_screen.dart`
- [ ] 15.2 `SessionsScreen` fetches `SessionApi.listSessions()` on mount; renders a `ListView` of `ActiveSession` cards (device name, platform icon, last seen, location if available)
- [ ] 15.3 Each card has "Revoke" action → calls `SessionApi.revokeSession(id)` → removes card with `AnimatedList` transition
- [ ] 15.4 Bottom action: "Log out all other devices" → calls `SessionApi.revokeAllSessions()` → clears list except current session card
- [ ] 15.5 Current session card is visually marked (badge: "This device"); its Revoke button is disabled
- [ ] 15.6 Add `/sessions` route to `AppRouter` (authenticated-only guard)
- [ ] 15.7 Add "Manage Sessions" entry point in `ProfileScreen`
- [ ] 15.8 Write widget tests: list renders, revoke removes card, revoke-all clears list

---

## 16. Accessibility
- [ ] 16.1 All interactive auth controls have `Semantics` wrappers: `label`, `hint`, `button` role, `enabled` state
- [ ] 16.2 Touch targets: all tappable widgets have a minimum 44 × 44 dp hit box (use `SizedBox` or `ConstrainedBox` where needed)
- [ ] 16.3 Focus traversal: `FocusTraversalGroup` wraps each auth form in logical tab order (email → password → button; OTP box 1 → 2 → 3 → 4 → 5 → 6 → verify)
- [ ] 16.4 OTP countdown announces remaining time to screen readers via `SemanticsService.announce()` at the 30-second, 10-second, and 5-second marks
- [ ] 16.5 Error messages are announced via `SemanticsService.announce()` when they appear (not just visually shown)
- [ ] 16.6 Color contrast: all text on auth screens must meet WCAG 2.1 AA (4.5:1 for body, 3:1 for large text) — validate against `SystematicClarityTheme` tokens
- [ ] 16.7 Write accessibility audit test: `tester.ensureSemantics()` across login, signup, OTP popup, and sessions screens

---

## 17. Animation Policy
- [ ] 17.1 Document animation contract in `lib/core/theme/animation_constants.dart`: `authTransitionMs = 200`, `buttonFeedbackMs = 150`, `errorShakeMs = 300`, `otpSuccessMs = 250`, `pageTransitionMs = 280`
- [ ] 17.2 Verify no animation `await`s or `Future.delayed` calls lie on the critical path of any auth network request
- [ ] 17.3 OTP success animation (checkmark scale-in) runs concurrently with popup dismiss; does not delay navigation
- [ ] 17.4 All auth page transitions use `FadeTransition + SlideTransition` with `Curves.easeOutCubic` within `pageTransitionMs`
- [ ] 17.5 Reduce motion: check `MediaQuery.of(context).disableAnimations`; if true, replace all auth transitions with instant crossfades

---

## 18. Security Hardening
- [ ] 18.1 Audit all `debugPrint`, `print`, and `log()` calls in auth code paths — remove any that include tokens, OTP codes, passwords, or email addresses
- [ ] 18.2 Add a `SecureLogger` utility that strips `Authorization` headers and OTP fields before logging (dev builds only); prod builds compile to no-ops
- [ ] 18.3 OTP input field: `obscureText: false` (codes are not passwords), but `enableSuggestions: false`, `autocorrect: false`; clipboard paste is allowed
- [ ] 18.4 Password fields: `obscureText: true`; clear controller on `dispose()` (already done in login screen — verify signup does the same)
- [ ] 18.5 `TokenStorage` uses `flutter_secure_storage` with `AndroidOptions(encryptedSharedPreferences: true)` and `IOSOptions(accessibility: KeychainAccessibility.first_unlock)` — verify these options are set
- [ ] 18.6 Sensitive in-memory state (`_pendingPassword`, OTP token) is zeroed/nulled immediately after use; not cached in provider beyond the minimum necessary window
- [ ] 18.7 Write a lint rule (or analysis option) that fails if `print(` or `debugPrint(` is called with a variable named `token`, `password`, `otp`, or `secret`

---

## 19. Test Coverage
- [ ] 19.1 **Cold start — token present, session valid:** `validateSession()` → `GET /auth/session` 200 → `AuthAuthenticated`
- [ ] 19.2 **Cold start — token present, session expired:** `validateSession()` → `GET /auth/session` 401 → refresh → success → `AuthAuthenticated`
- [ ] 19.3 **Cold start — no token:** `validateSession()` → `AuthUnauthenticated` (no network call)
- [ ] 19.4 **401 refresh → retry:** interceptor retries original request with new token; original caller receives the response
- [ ] 19.5 **Double 401 (refresh fails):** interceptor emits logout; `AuthProvider` transitions to `AuthUnauthenticated`
- [ ] 19.6 **Logout-all:** `revokeAllSessions()` succeeds → local token cleared → `AuthUnauthenticated`
- [ ] 19.7 **Expired OTP:** `verifyOtp()` receives `OtpExpired` error → popup state = `expired` → verify button disabled; resend available
- [ ] 19.8 **OTP resend cooldown:** `resendOtp()` blocked until backend-driven countdown reaches zero; second tap before zero is a no-op
- [ ] 19.9 **Offline login attempt:** `ConnectivityService.isOnline == false` → `OfflineError` emitted immediately; no network call made; UI shows "No internet connection" with retry button
- [ ] 19.10 **OAuth cancellation:** user dismisses OAuth sheet → `AuthError(oauthCancelled)` → non-blocking inline error; form remains usable
- [ ] 19.11 **Duplicate tap (login button):** second tap while `AuthLoggingIn` is the current state is a no-op; no second network call
- [ ] 19.12 **Concurrent validateSession calls:** second call receives the in-flight `Future`; backend is called exactly once
- [ ] 19.13 **Resume from background (mobile):** `AppLifecycleObserver` triggers `validateSession()`; if stale, transitions to `AuthUnauthenticated` and redirects to login

---

## 20. Migration & Cleanup
- [ ] 20.1 Update all `authProvider.status` reads to `authProvider.state` pattern-match
- [ ] 20.2 Update all `authProvider.isLoading` reads to `authProvider.isLoadingFor(LoadingKey.loginButton)` (or appropriate key)
- [ ] 20.3 Update all `authProvider.errorMessage` reads to display `AppError.userMessage`
- [ ] 20.4 Remove `AuthStatus` enum once all references are migrated
- [ ] 20.5 Remove `ApiException` and `mapDioError()` once all call sites use `AppError`
- [ ] 20.6 Remove `register_screen.dart` if it is fully superseded by `signup_page.dart` (confirm with team first)
- [ ] 20.7 Remove the `/register` route from `AppRouter` if `register_screen.dart` is removed

---

## 21. Validation
- [ ] 21.1 `openspec validate frontend-auth-alignment` passes with no formatting errors
- [ ] 21.2 All unit tests in §§ 1–14 pass (`flutter test --coverage`)
- [ ] 21.3 All widget tests in §§ 15–16 pass
- [ ] 21.4 All integration tests in §§ 9–11 pass on Web, Android, and iOS simulators
- [ ] 21.5 Manual QA — cold start Web: no flicker to login page when authenticated
- [ ] 21.6 Manual QA — cold start Android: process recreation recovers session without re-login
- [ ] 21.7 Manual QA — background resume iOS: after 10+ minutes background, session is re-validated before showing home
- [ ] 21.8 Manual QA — OTP countdown matches backend `expires_in` (test with a backend that returns 60 s)
- [ ] 21.9 Manual QA — add a second OAuth provider via `GET /auth/oauth/providers`; button appears without any widget code change
- [ ] 21.10 Accessibility QA — run TalkBack (Android) and VoiceOver (iOS) through full login + signup flow; verify all controls are announced correctly
