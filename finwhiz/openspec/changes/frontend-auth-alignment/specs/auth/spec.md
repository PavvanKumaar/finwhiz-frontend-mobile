## MODIFIED Requirements

---

### AUTH-001 [MODIFIED] — Auth State Machine

The authentication layer SHALL be modeled as a finite state machine using a `AuthState` sealed class with exactly 9 states: `AuthInitial`, `AuthValidating`, `AuthAuthenticated`, `AuthUnauthenticated`, `AuthRefreshing`, `AuthLoggingIn`, `AuthRequires2FA`, `AuthLoggingOut`, `AuthError`. No widget or router SHALL read `isLoading` booleans or raw `AuthStatus` enum values.

#### Scenario: Authenticated state exposes user and session
- **GIVEN** the app has completed `validateSession()` and the session is valid
- **WHEN** any widget reads `authProvider.state`
- **THEN** the state is `AuthAuthenticated(user: UserModel, session: SessionInfo)` and `state.isAuthenticated == true` and `state.user != null`

#### Scenario: Loading states are derivable from the sealed class
- **GIVEN** `validateSession()` is in flight
- **WHEN** a widget reads `authProvider.state.isLoading`
- **THEN** the result is `true` for `AuthValidating`, `AuthLoggingIn`, `AuthRefreshing`, `AuthLoggingOut`; `false` for all other states

#### Scenario: No widget reads a raw boolean flag for auth
- **GIVEN** any auth widget in the codebase
- **WHEN** the file is statically analyzed
- **THEN** there are no reads of `authProvider.isLoading` (the old boolean field) — the field does not exist

---

### AUTH-002 [MODIFIED] — Session Validation on Launch

On every app launch, the app SHALL validate the session via `GET /auth/session` before the router renders any screen. The flow SHALL never present protected content until `AuthState` is `AuthAuthenticated`.

#### Scenario: Valid session on cold start (Web)
- **GIVEN** a valid `access_token` in secure storage and a browser page refresh
- **WHEN** `SessionRestorer.restoreBeforeRouterInit()` is called before `GoRouter` is constructed
- **THEN** `GET /auth/session` returns 200, `AuthState` becomes `AuthAuthenticated`, and the router initializes directly to the authenticated route — no redirect to `/login` occurs

#### Scenario: No token on cold start
- **GIVEN** no `access_token` in secure storage
- **WHEN** `validateSession()` is called
- **THEN** no network request is made, `AuthState` becomes `AuthUnauthenticated`, and the router redirects to `/login`

#### Scenario: Stale token, successful refresh on cold start
- **GIVEN** an expired `access_token` and a valid `refresh_token` in secure storage
- **WHEN** `validateSession()` calls `GET /auth/session` and receives 401
- **THEN** `AuthInterceptor` attempts `POST /auth/refresh`, receives a new token, retries `GET /auth/session`, receives 200, and `AuthState` becomes `AuthAuthenticated`

#### Scenario: Stale token, refresh also fails on cold start
- **GIVEN** an expired `access_token` and an expired `refresh_token`
- **WHEN** `validateSession()` calls `GET /auth/session` and the subsequent refresh also returns 401
- **THEN** `TokenStorage.clear()` is called, `AuthState` becomes `AuthUnauthenticated`, and the router redirects to `/login`

---

### AUTH-003 [MODIFIED] — Route Guard Does Not Read Local Storage

The `AppRouter.redirect` callback SHALL determine route access solely from the current `AuthState` sealed class. It SHALL NOT call `TokenStorage`, `SharedPreferences`, or any I/O-bound API directly.

#### Scenario: Guard blocks during initialization
- **GIVEN** `AuthState` is `AuthInitial` or `AuthValidating`
- **WHEN** the router evaluates any route
- **THEN** the user is redirected to `/loading` regardless of the destination; no protected content is rendered

#### Scenario: Deep link preserved across cold start
- **GIVEN** the app is launched via a deep link to `/home` while `AuthState` is `AuthValidating`
- **WHEN** `AuthState` transitions to `AuthAuthenticated`
- **THEN** the router redirects to `/home` (the originally intended route), not the default post-login route

#### Scenario: Unauthenticated deep link stores return path
- **GIVEN** the app is launched via a deep link to `/sessions` while `AuthState` is `AuthUnauthenticated`
- **WHEN** the user successfully logs in
- **THEN** the router redirects to `/sessions` (the stored return path)

---

### AUTH-004 [MODIFIED] — Token Refresh: Retry-Once with Typed Logout

When an authenticated request receives a 401 response, the HTTP interceptor SHALL attempt exactly one token refresh. If the retried request also receives 401, or if the refresh itself fails, the interceptor SHALL clear stored tokens and emit a typed logout event. It SHALL NOT silently swallow the error or fall through to the caller as a raw `DioException`.

#### Scenario: First 401 triggers refresh and retry
- **GIVEN** an authenticated API request receives a 401 response
- **WHEN** `AuthInterceptor.onError` handles the error
- **THEN** `POST /auth/refresh` is called exactly once, the original request is retried with the new token, and the caller receives the successful response

#### Scenario: Second 401 triggers typed logout
- **GIVEN** an authenticated API request receives 401, then the retried request also receives 401
- **WHEN** `AuthInterceptor.onError` handles the second 401
- **THEN** `TokenStorage.clear()` is called, the logout stream emits, `AuthProvider` transitions to `AuthUnauthenticated`, and the caller receives `AuthError(sessionExpired)` — not a raw `DioException`

#### Scenario: Concurrent 401s produce exactly one refresh call
- **GIVEN** three concurrent authenticated requests all receive 401 within the same millisecond window
- **WHEN** `AuthInterceptor.onError` handles all three errors
- **THEN** `POST /auth/refresh` is called exactly once (via Completer coalescing); all three original requests are retried with the single new token

#### Scenario: Auth endpoints are never retried
- **GIVEN** `POST /auth/login` returns 401
- **WHEN** `AuthInterceptor.onError` handles the error
- **THEN** the request is NOT retried (it is in the unauthenticated allow-list); `AuthError(invalidCredentials)` propagates to the caller

---

### AUTH-005 [MODIFIED] — Centralized HTTP Interceptor

A dedicated `AuthInterceptor` class SHALL own all auth-related request/response transformations. No auth logic (token attachment, refresh, logout trigger) SHALL be inlined in API service classes or widgets.

#### Scenario: Token attached to every non-exempt request
- **GIVEN** an authenticated session and a request to any path not in the unauthenticated allow-list
- **WHEN** `AuthInterceptor.onRequest` processes the request
- **THEN** the `Authorization: Bearer <access_token>` header is present in the outgoing request

#### Scenario: Token not attached to allow-listed paths
- **GIVEN** a request to `/auth/login` or `/auth/register`
- **WHEN** `AuthInterceptor.onRequest` processes the request
- **THEN** no `Authorization` header is added

#### Scenario: Logout event received by AuthProvider
- **GIVEN** `AuthInterceptor` emits a logout event via `logoutStream`
- **WHEN** `AuthProvider` receives the event
- **THEN** `AuthState` transitions to `AuthUnauthenticated` without making any additional network calls

---

### AUTH-006 [MODIFIED] — OTP Countdown Driven by Backend

The OTP resend countdown timer SHALL be initialized from the `expires_in` field returned by `POST /auth/otp/send`. No OTP TTL value SHALL be hardcoded in any client-side file.

#### Scenario: Countdown initialized from backend response
- **GIVEN** `POST /auth/otp/send` returns `{ "expires_in": 60 }`
- **WHEN** `SignupProvider.sendOtp()` processes the response
- **THEN** the resend countdown starts at 60 seconds, not 30

#### Scenario: OTP expires — verify button disabled
- **GIVEN** the OTP countdown has reached zero
- **WHEN** the OTP popup renders
- **THEN** the "Verify" button is disabled, the state is `EmailVerificationState.expired`, and the message "Code expired — tap Resend" is displayed

#### Scenario: Resend after expiry restarts from new backend TTL
- **GIVEN** the OTP has expired and the user taps "Resend"
- **WHEN** `POST /auth/otp/send` returns a new `expires_in` value
- **THEN** the countdown restarts from the new `expires_in`, not from a cached or hardcoded value

---

### AUTH-007 [MODIFIED] — Provider-Agnostic OAuth

The OAuth sign-in UI SHALL be driven by a list of `OAuthProviderConfig` objects returned by `GET /auth/oauth/providers`. No provider-specific widget code (Google, Apple, GitHub, etc.) SHALL exist; all providers are rendered by a single generic `OAuthButton` widget.

#### Scenario: OAuth providers rendered from config
- **GIVEN** `GET /auth/oauth/providers` returns two providers: `[{ id: "google", displayName: "Google", ... }, { id: "apple", displayName: "Apple", ... }]`
- **WHEN** the signup screen renders
- **THEN** exactly two `OAuthButton` widgets are displayed, one for each provider, using the configured `displayName` and `iconAsset`

#### Scenario: New provider appears without code changes
- **GIVEN** `GET /auth/oauth/providers` is updated server-side to include a third provider (e.g. GitHub)
- **WHEN** the signup screen next renders
- **THEN** a third `OAuthButton` appears without any client-side widget code changes

#### Scenario: OAuth cancellation maps to typed error
- **GIVEN** a user initiates OAuth sign-in and then dismisses the OAuth sheet
- **WHEN** the OAuth flow reports cancellation
- **THEN** `AuthError(AuthErrorKind.oauthCancelled)` is emitted, a non-blocking inline message is shown ("Sign-in cancelled."), and the signup form remains usable

#### Scenario: OAuth error maps to typed error
- **GIVEN** the OAuth provider returns a network or server error
- **WHEN** the OAuth flow reports failure
- **THEN** `AuthError(AuthErrorKind.oauthFailed)` is emitted and a retry button is shown

---

## ADDED Requirements

---

### AUTH-008 [ADDED] — Unified AppError Model

All error conditions in the auth system SHALL be represented as subtypes of `AppError` sealed class. No widget SHALL receive or display a raw `String` error message from `DioException`, `Exception.toString()`, or `ApiException`. Every `AppError` subtype SHALL expose a `userMessage` (display-safe string) and an `isRetryable` bool.

#### Scenario: Network timeout displayed as OfflineError
- **GIVEN** a login attempt fails due to a connection timeout
- **WHEN** the error reaches the widget layer
- **THEN** the widget receives `OfflineError`, displays `"Could not reach the server. Check your connection."`, and shows a retry button (because `isRetryable == true`)

#### Scenario: Invalid credentials displayed as AuthError
- **GIVEN** `POST /auth/login` returns 401 with `{ "detail": "Invalid credentials" }`
- **WHEN** the error reaches the `LoginScreen`
- **THEN** the widget receives `AuthError(invalidCredentials)`, displays `"Incorrect email or password."`, and shows no retry button (because `isRetryable == false`)

#### Scenario: No raw HTTP status codes in UI
- **GIVEN** any error state in any auth widget
- **WHEN** the widget renders the error
- **THEN** no HTTP status code (e.g. "401", "500") is visible to the user

#### Scenario: Validation errors shown per-field
- **GIVEN** `POST /auth/register` returns 422 with field-level errors
- **WHEN** the signup form renders
- **THEN** each field with an error displays its specific message inline below the field (e.g. "Email already in use" beneath the email field)

---

### AUTH-009 [ADDED] — Scoped Loading States

No auth operation SHALL disable the entire authentication form. Each in-flight operation SHALL disable only the specific control(s) directly involved via a `LoadingKey` enum. All other form controls SHALL remain interactive during any loading state.

#### Scenario: Login button loading does not freeze fields
- **GIVEN** the user has tapped "Log In" and `AuthLoggingIn` is the current state
- **WHEN** the `LoginScreen` renders
- **THEN** the email and password fields remain enabled and interactive; only the "Log In" button is disabled and shows a spinner

#### Scenario: OTP send loading does not freeze email field
- **GIVEN** `SignupProvider` is in state `EmailVerificationState.sending`
- **WHEN** the OTP popup renders
- **THEN** the resend button is disabled; all other fields on the signup form remain interactive

#### Scenario: Session revoke loading scopes to one card
- **GIVEN** the user taps "Revoke" on one session card in `SessionsScreen`
- **WHEN** the revoke request is in flight
- **THEN** only that specific session card's Revoke button shows a spinner; all other session card buttons remain enabled

---

### AUTH-010 [ADDED] — Offline Detection Distinct from Auth Failure

The app SHALL detect network unavailability before making any HTTP request. Offline errors SHALL be surfaced as `OfflineError` (not `NetworkError` or `AuthError`). The UI SHALL distinguish offline state from auth failure and offer a "Retry" action.

#### Scenario: Offline login attempt produces OfflineError immediately
- **GIVEN** `ConnectivityService.isOnline == false`
- **WHEN** the user taps "Log In"
- **THEN** no HTTP request is made; `OfflineError` is emitted; the widget displays "No internet connection." with a retry button within 50 ms

#### Scenario: Auth failure while online is not shown as offline
- **GIVEN** `ConnectivityService.isOnline == true` and `POST /auth/login` returns 401
- **WHEN** the widget handles the error
- **THEN** the error is `AuthError(invalidCredentials)`, not `OfflineError`; the UI does NOT show "No internet connection."

#### Scenario: Retry after connectivity restored
- **GIVEN** the app is offline and shows `OfflineError`; the user restores connectivity and taps "Retry"
- **WHEN** `ConnectivityService.isOnline` becomes `true`
- **THEN** the original operation is re-attempted; the offline banner dismisses

---

### AUTH-011 [ADDED] — Flicker-Free Navigation

From cold start to the first authenticated screen, the app SHALL perform at most one visible route transition (Splash/Loading → destination). The login page SHALL never flash between Splash and Dashboard.

#### Scenario: Cold start — authenticated user sees single transition
- **GIVEN** a valid session in storage
- **WHEN** the app launches and `validateSession()` completes
- **THEN** the user sees: branded loading screen (spinner) → single crossfade → Dashboard. The login page is never rendered.

#### Scenario: Cold start — unauthenticated user sees single transition
- **GIVEN** no token in storage
- **WHEN** the app launches and `validateSession()` completes
- **THEN** the user sees: branded loading screen (spinner) → single slide-in → Login page. The Dashboard is never rendered.

#### Scenario: Auth status unknown never renders protected content
- **GIVEN** `AuthState` is `AuthInitial` or `AuthValidating`
- **WHEN** the router evaluates any route
- **THEN** only `/loading` is rendered; no route with auth-required content is reachable

---

### AUTH-012 [ADDED] — State Persistence Policy

The app SHALL have an explicit, documented persistence policy. Non-persisted ephemeral states SHALL never be written to disk. Persisted states SHALL survive app kill and cold start. Sensitive data SHALL use `flutter_secure_storage` only.

#### Scenario: Tokens survive app kill and restore session
- **GIVEN** a valid `access_token` and `refresh_token` in `flutter_secure_storage`
- **WHEN** the OS kills the app and the user relaunches it
- **THEN** `validateSession()` reads the tokens, validates the session with the backend, and the user is authenticated without re-entering credentials

#### Scenario: Loading state is never persisted
- **GIVEN** the app is killed while in `AuthLoggingIn` state
- **WHEN** the app relaunches
- **THEN** the state begins as `AuthInitial`, not `AuthLoggingIn`; `validateSession()` runs normally

#### Scenario: OTP countdown is never persisted
- **GIVEN** an OTP popup is open with a 45-second countdown
- **WHEN** the app is backgrounded and relaunched
- **THEN** the OTP popup is not re-shown; the countdown does not resume from 45 seconds; a fresh OTP must be requested

#### Scenario: Theme survives logout
- **GIVEN** the user has selected dark mode
- **WHEN** the user logs out and logs back in
- **THEN** dark mode is still active (theme is not cleared on logout)

---

### AUTH-013 [ADDED] — Web-Specific: No Logout on Page Refresh

On Web, a browser page refresh SHALL NOT log the user out if a valid session exists. Auth SHALL be restored before the router initializes, preventing any route to `/login` for an authenticated user.

#### Scenario: Browser refresh restores session
- **GIVEN** an authenticated user on Web refreshes the browser
- **WHEN** `SessionRestorer.restoreBeforeRouterInit()` runs
- **THEN** `GET /auth/session` returns 200, the router initializes to the user's current route, and the login page is never rendered

#### Scenario: Router not built until auth is known on Web
- **GIVEN** the app starts on Web
- **WHEN** `main()` runs
- **THEN** `GoRouter` is not constructed until `SessionRestorer.restoreBeforeRouterInit()` completes (either with authenticated or unauthenticated result)

---

### AUTH-014 [ADDED] — Mobile-Specific: Session Validation on Resume

On Android and iOS, the app SHALL re-validate the session when it resumes from background after a configurable staleness threshold (default 5 minutes). If the session has expired, the app SHALL transition to `AuthUnauthenticated` and redirect to the login screen.

#### Scenario: App resumes after short background — no re-validation
- **GIVEN** the app was backgrounded for 2 minutes (below the 5-minute threshold)
- **WHEN** the app comes to foreground
- **THEN** no `validateSession()` call is made; the user remains on the screen they left

#### Scenario: App resumes after long background — re-validation succeeds
- **GIVEN** the app was backgrounded for 10 minutes (above the threshold)
- **WHEN** the app comes to foreground and `validateSession()` runs
- **THEN** `GET /auth/session` returns 200 and the user remains authenticated with no visible disruption

#### Scenario: App resumes after long background — session expired
- **GIVEN** the app was backgrounded for 10 minutes and the session has expired server-side
- **WHEN** the app comes to foreground and `validateSession()` runs
- **THEN** `AuthState` transitions to `AuthUnauthenticated` and the router redirects to `/login` with a message "Your session has expired. Please log in again."

---

### AUTH-015 [ADDED] — Session Management UI

The app SHALL provide a session management screen accessible from the user profile, listing all active sessions for the authenticated account. Users SHALL be able to revoke individual sessions and revoke all other sessions.

#### Scenario: Sessions list renders from API
- **GIVEN** an authenticated user navigates to `/sessions`
- **WHEN** `GET /auth/sessions` returns a list of active sessions
- **THEN** each session is displayed as a card showing: device name, platform (icon), last-seen time, and a "Revoke" button

#### Scenario: Current session is non-revocable
- **GIVEN** the sessions list is displayed
- **WHEN** the card for the current session is rendered
- **THEN** a "This device" badge is shown and the "Revoke" button is disabled

#### Scenario: Revoking a session removes it from the list
- **GIVEN** the sessions list shows three sessions
- **WHEN** the user taps "Revoke" on one non-current session
- **THEN** `DELETE /auth/sessions/:id` is called; on success the card is removed via an animated list transition; two sessions remain

#### Scenario: Revoke all removes all non-current sessions
- **GIVEN** the sessions list shows four sessions (one current, three others)
- **WHEN** the user taps "Log out all other devices" and confirms
- **THEN** `DELETE /auth/sessions` is called; on success all three non-current session cards are removed; only "This device" remains

---

### AUTH-016 [ADDED] — Race Condition Prevention

The auth system SHALL allow at most one concurrent execution of each auth operation (`validateSession`, `login`, `logout`, `logoutAll`). A second call to any of these methods while one is in flight SHALL receive the result of the in-flight call, not start a second network request.

#### Scenario: Double-tap login produces one network call
- **GIVEN** the user taps "Log In" twice in rapid succession
- **WHEN** `AuthProvider.login()` is called twice
- **THEN** `POST /auth/login` is called exactly once; both callers receive the same result

#### Scenario: Concurrent validateSession calls share one future
- **GIVEN** `validateSession()` is called from two sources simultaneously (e.g. `initState` and a lifecycle observer)
- **WHEN** both calls are in flight
- **THEN** `GET /auth/session` is called exactly once; both callers receive the same `AuthState` transition

---

### AUTH-017 [ADDED] — Accessibility

All auth screens SHALL meet WCAG 2.1 Level AA accessibility requirements. Controls SHALL have semantic labels, minimum touch targets, and correct focus traversal. Screen reader announcements SHALL be made for dynamic state changes (errors, countdowns, OTP expiry).

#### Scenario: All interactive controls have semantic labels
- **GIVEN** any auth screen (login, signup, OTP popup, sessions)
- **WHEN** an accessibility audit tool inspects the widget tree
- **THEN** every `ElevatedButton`, `TextButton`, `IconButton`, and `TextField` has a non-empty `Semantics.label`

#### Scenario: Touch targets meet minimum size
- **GIVEN** any interactive widget on any auth screen
- **WHEN** its hit-test area is measured
- **THEN** the bounding box is at least 44 × 44 logical pixels

#### Scenario: Error is announced to screen reader
- **GIVEN** a login attempt fails with `AuthError(invalidCredentials)`
- **WHEN** the error message appears on screen
- **THEN** `SemanticsService.announce()` is called with the `userMessage` so VoiceOver / TalkBack reads it immediately

#### Scenario: OTP countdown announced at key intervals
- **GIVEN** an OTP countdown is running
- **WHEN** the countdown reaches 30 seconds, 10 seconds, and 5 seconds
- **THEN** `SemanticsService.announce("30 seconds remaining to verify your code")` (and equivalent) is called at each milestone

#### Scenario: Focus traversal in login form is logical
- **GIVEN** the login screen
- **WHEN** the user presses Tab (Web) or swipes (mobile accessibility gesture)
- **THEN** focus moves in order: Email field → Password field → Log In button → "Don't have an account? Sign up" link

---

### AUTH-018 [ADDED] — Animation Policy

Auth UI animations SHALL complete within 300 ms and SHALL NOT block, delay, or run concurrently with any authentication network request. Reduced-motion preference SHALL suppress non-essential animations.

#### Scenario: Page transition completes within 300 ms
- **GIVEN** the user navigates between `/login` and `/signup`
- **WHEN** the transition animation plays
- **THEN** the transition completes within 300 ms (`pageTransitionMs = 280`)

#### Scenario: Auth request is not delayed by animation
- **GIVEN** the user taps "Log In"
- **WHEN** the button tap feedback animation plays
- **THEN** `POST /auth/login` is dispatched immediately on tap (not after the animation completes); the animation and the request run concurrently

#### Scenario: Reduced motion suppresses transitions
- **GIVEN** `MediaQuery.disableAnimations == true`
- **WHEN** any auth screen transition or widget animation is triggered
- **THEN** animations are replaced with instant state changes or zero-duration crossfades; no motion occurs

---

### AUTH-019 [ADDED] — Security: No Sensitive Data in Logs

The app SHALL never log, print, or transmit tokens, OTP codes, passwords, or raw HTTP authorization headers. `SecureLogger` SHALL strip sensitive fields before any diagnostic output. This requirement applies to all build configurations, with zero-overhead no-ops in release builds.

#### Scenario: Access token never appears in console output
- **GIVEN** the app makes an authenticated HTTP request
- **WHEN** any log statement or debug print is triggered
- **THEN** the `Authorization` header value is replaced with `[REDACTED]`; the raw token never appears in logs

#### Scenario: OTP code never logged
- **GIVEN** the user enters a 6-digit OTP code
- **WHEN** `SignupProvider.verifyOtp(code)` processes the code
- **THEN** no log, print, or debug output contains the value of `code`

#### Scenario: Password field cleared on dispose
- **GIVEN** the login or signup screen is disposed (user navigates away)
- **WHEN** the widget's `dispose()` method is called
- **THEN** the password `TextEditingController` is cleared before being disposed; the raw password string is no longer held in memory

---

### AUTH-020 [ADDED] — Layered Architecture Enforcement

The auth system SHALL follow a strict layered architecture: UI → Provider/ViewModel → Repository → Service/API → HTTP Client → Interceptor → Backend. No layer SHALL import from a layer more than one level below it. Widgets SHALL NOT call `Dio` or `AuthApi` directly.

#### Scenario: Widget reads AuthState, not AuthApi
- **GIVEN** any auth widget (e.g. `LoginScreen`)
- **WHEN** the widget file is statically analyzed
- **THEN** there are no imports of `auth_api.dart`, `Dio`, or `ApiClient` in the widget file

#### Scenario: AuthProvider calls AuthRepository, not AuthApi directly
- **GIVEN** `auth_provider.dart`
- **WHEN** the file is statically analyzed
- **THEN** the provider imports `auth_repository.dart` and has no direct imports of `auth_api.dart`

#### Scenario: Repository receives AppError, not DioException
- **GIVEN** `AuthRepository.login()` is called and the underlying API throws a `DioException`
- **WHEN** the exception propagates through the service layer
- **THEN** `AuthRepository` re-throws an `AppError` subtype; no `DioException` crosses the repository boundary into the provider
