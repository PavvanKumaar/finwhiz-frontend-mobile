## Why

The current Flutter authentication implementation has accumulated a set of structural and behavioral gaps that together block a production-quality release across Web, Android, and iOS:

### 1. Boolean state instead of an explicit state machine

`AuthProvider` exposes `isLoading` (bool) and derives auth state from `AuthStatus` (enum), but the enum itself (`unknown`, `authenticated`, `unauthenticated`, `requires2FA`) is too coarse. It cannot express intermediate states such as `sessionValidating`, `refreshing`, or `loggingOut`. Widgets currently branch on both the enum and the loading bool simultaneously — a two-dimensional state space that produces contradictory UI combinations (e.g. `isLoading == true` while `status == authenticated`).

### 2. No session validation on app launch

`tryAutoLogin()` reads a token from secure storage and immediately calls `GET /auth/me`. There is no call to `GET /auth/session` to obtain canonical session metadata (expiry, active devices, scopes). On Web, a page refresh resets the provider to `AuthStatus.unknown` and replays this entire flow while the router is already running — producing a visible flicker to the login page before a redirect back to dashboard.

### 3. Route guard reads local storage, not auth state

The `AppRouter.redirect` callback reads `authProvider.status` synchronously on every navigation event. During cold start the status is `unknown`, and the guard falls through to `null` (no redirect) — meaning a route may briefly render protected content before auth settles. Deep links arrive before `tryAutoLogin()` completes and are lost.

### 4. Token refresh is not retry-once

`ApiClient._buildBackendDio()` does attempt a refresh on 401, but the refreshed-request retry can itself encounter a 401 (e.g. new token already stale) and fall through to `handler.next(error)` without triggering logout. The interceptor also fires for `/auth/login` and `/auth/register` endpoints only via a string-contains guard — `path.contains('/auth/refresh')` is excluded ad-hoc rather than being part of a principled allow-list.

### 5. OTP countdown is hardcoded at 30 seconds

`SignupProvider` bakes in `_resendCooldownSeconds = 30`. When the backend changes its `expires_in` field (e.g. to 60 s for high-traffic periods), the UI cooldown is silently wrong. The OTP popup does not read the backend-provided TTL.

### 6. OAuth is Google-specific

`signup_provider.dart` and `google_signup_button.dart` hard-code Google OAuth. Adding Apple Sign-In, GitHub, or a generic OIDC provider requires widget-level changes in multiple files — the opposite of the provider-agnostic contract the `AuthApi` interface was designed to enable.

### 7. Raw HTTP error handling bleeds into widgets

`mapDioError()` in `api_client.dart` maps `DioException` to `ApiException(message, statusCode)`. Widgets receive a string and pattern-match on it (e.g. `auth.errorMessage ?? 'Login failed.'`). There is no typed `AppError` hierarchy, so offline, server, validation, and auth failures all look the same to the UI — preventing scoped error handling and accessible error announcements.

### 8. Offline detection is conflated with auth failure

A connection timeout and a 401 both reach `AuthProvider._errorMessage` as string messages. Widgets cannot distinguish "no network" from "wrong password" and cannot offer appropriate recovery actions (retry vs. re-enter credentials).

### 9. Global loading state blocks unrelated UI

`AuthProvider._isLoading` is a single boolean that widgets read to disable the entire login form — including fields the user may still be interacting with. The intended pattern is scoped loading: disable only the button or field directly involved in the in-flight operation.

### 10. Web-specific session recovery is absent

On Web, navigating away and back (browser refresh) clears the Flutter widget tree. The current design logs the user out because `tryAutoLogin()` calls `GET /auth/me` which may 401 during the brief window before the access token is refreshed. A compliant implementation must restore auth before the GoRouter initializes, preventing any unauthenticated flash.

### 11. Mobile lifecycle is unhandled

There are no `AppLifecycleListener` or `WidgetsBindingObserver` hooks to validate the session when the app resumes from background, handle OS process recreation (Android), or respond to lock-screen events that clear in-memory state.

### 12. State persistence rules are implicit

There is no explicit contract on what survives app restart. Currently, tokens are stored in `flutter_secure_storage`, but `UserModel`, theme preferences, and session metadata are lost. Conversely, nothing prevents a future contributor from accidentally persisting `isLoading` or an OTP countdown to disk, which would produce an immediately broken state on next launch.

### 13. Session management UI is missing

There is no screen to list active sessions, inspect their metadata (device, location, last seen), or revoke individual sessions or all sessions. This is a hard requirement for GDPR and security-conscious users.

### 14. Accessibility and animation contracts are undefined

No documented touch target sizes, focus traversal order, screen reader annotations, animation duration constraints, or policy on whether auth-related animations may block or delay auth network requests.

### 15. Test coverage for auth edge cases is absent

Cold start, 401 → refresh → retry, logout-all, expired OTP, resend cooldown, offline login, OAuth cancellation, duplicate button taps, and race conditions (multiple simultaneous auth requests) are all untested.

---

## What Changes

| Area | Current | After this change |
|---|---|---|
| Auth state | `AuthStatus` (4 values) + `isLoading` bool | `AuthState` sealed class (9 transitions) |
| Session launch | `tryAutoLogin()` → `GET /auth/me` | `validateSession()` → `GET /auth/session` |
| Route guard | Reads enum synchronously; `unknown` falls through | Awaits `sessionFuture`; guards on `AuthState`, never on local storage |
| Token refresh | Best-effort retry, no typed logout trigger | Retry-once interceptor; typed logout event on second 401 |
| HTTP interceptor | Inline in `_buildBackendDio()`; string-based endpoint skip | `AuthInterceptor` class; allow-list of unauthenticated paths |
| OTP countdown | Hardcoded 30 s | Reads `expires_in` from `POST /auth/otp/send` response |
| OAuth providers | Google-only widget | `OAuthProviderConfig` list from backend; generic `OAuthButton` |
| Error model | `ApiException(message, statusCode)` | `AppError` sealed class (`NetworkError`, `AuthError`, `ValidationError`, `ServerError`, `OfflineError`) |
| Offline detection | Same path as auth failure | `OfflineError` emitted from connectivity layer before HTTP |
| Loading scope | Global `isLoading` bool | Per-operation `LoadingKey` enum; scoped in ViewModel |
| Web: refresh | Logs out on browser refresh | `SessionRestorer.restoreBeforeRouterInit()` |
| Mobile: resume | No handler | `AppLifecycleObserver` → re-validates session on resume |
| State persistence | Tokens only (implicit) | Explicit `PersistencePolicy`; never persist `loading`, `validating`, OTP countdown |
| Navigation | Potential flicker (Splash → Login → Dashboard) | Single transition: Splash → Loading → Dashboard |
| Session UI | None | `SessionsScreen` (list, revoke this, revoke all) |
| Accessibility | Undefined | Documented: touch targets ≥ 44 px, ARIA-equivalent semantics, focus order |
| Animation policy | Undocumented | 150–300 ms; never on the critical path of an auth request |
| Race conditions | Unguarded | Single in-flight auth operation enforced via `Completer` lock |
| Tests | None for auth edge cases | Widget + unit tests for all 13 listed scenarios |

---

## Impact

**Affected capability:** `auth` (wholesale restructure — not an additive change)

**Affected screens:**
- `login_screen.dart` — adopts `AuthState` enum, scoped loading, `AppError` display, accessibility annotations
- `register_screen.dart` — same as login; OTP countdown reads `expires_in`
- `features/auth/presentation/signup_page.dart` — same; OTP popup backend-driven
- Any screen containing navigation guards — must not read local storage; must await auth state

**Affected code:**

| File | Change type |
|---|---|
| `lib/core/providers/auth_provider.dart` | MODIFY — replace boolean state with `AuthState` sealed class; add race-condition lock |
| `lib/core/network/api_client.dart` | MODIFY — extract `AuthInterceptor`; harden retry-once; emit typed logout |
| `lib/core/network/token_storage.dart` | MODIFY — add `PersistencePolicy` documentation; no logic change |
| `lib/core/router/app_router.dart` | MODIFY — route guard awaits `sessionFuture`, never reads local storage |
| `lib/core/models/app_error.dart` | NEW — `AppError` sealed class |
| `lib/core/network/auth_interceptor.dart` | NEW — `AuthInterceptor` extracted from `ApiClient` |
| `lib/core/network/connectivity_service.dart` | NEW — offline detection, distinct from auth failure |
| `lib/core/auth/auth_state.dart` | NEW — `AuthState` sealed class |
| `lib/core/auth/session_restorer.dart` | NEW — Web-specific pre-router session restoration |
| `lib/core/auth/app_lifecycle_observer.dart` | NEW — mobile resume handler |
| `lib/features/auth/data/auth_repository.dart` | NEW — `AuthRepository` layer between Provider and `AuthApi` |
| `lib/features/auth/data/session_api.dart` | NEW — `GET /auth/session`, `GET /auth/sessions`, `DELETE /auth/sessions/:id` |
| `lib/features/auth/data/oauth_config.dart` | NEW — `OAuthProviderConfig` from backend; `OAuthButton` widget |
| `lib/features/auth/presentation/sessions_screen.dart` | NEW — session management UI |
| `lib/features/auth/presentation/widgets/oauth_button.dart` | NEW — generic OAuth button |
| `lib/main.dart` | MODIFY — call `SessionRestorer` before `GoRouter` init on Web |

**Breaking changes:**
- `AuthProvider.isLoading` (bool) → removed; replaced by `AuthState.isLoading` getter
- `AuthProvider.status` (`AuthStatus` enum) → replaced by `AuthProvider.state` (`AuthState` sealed)
- `ApiException` stays but is now a subtype of `AppError`; direct `throw ApiException` in widgets is a lint error
- `AuthProvider.tryAutoLogin()` → renamed `AuthProvider.validateSession()` with a `Future<void>` return that callers can await
- Route guard logic changes: any code that reads `authProvider.status` outside of the provider itself must be updated

**Non-goals for this change:**
- Full app-wide migration of non-auth screens to `AppError` (tracked separately)
- Real backend contract for session management endpoints (defined here as interface; `AuthApiStub` covers testing)
- Biometric / passkey authentication
- Password reset flow
- Admin offline-fallback bypass (retained as-is until a dedicated change removes it)
