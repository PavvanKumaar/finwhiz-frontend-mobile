# Proposal — `bug-fixes-auth-pipeline`

> **Scope revision (2026-08-05):** The original proposal covered UI layout regressions only. This revision adds the primary blocking defect: Google Sign-In on both Login and Sign-Up screens errors out and never completes authentication. The UI fixes are retained but are now secondary.

---

## Why

### P0 — Google Sign-In is completely broken

When a user taps **"Continue with Google"** or **"Sign in with Google"** on any auth screen, one of three failure modes occurs depending on platform:

#### 1. `GOOGLE_CLIENT_ID` missing in backend `.env` (root cause of all 401s)

`backend/app/services/auth_service.py` reads:
```python
GOOGLE_CLIENT_ID = os.getenv("GOOGLE_CLIENT_ID")
```
The `.env` file has **no `GOOGLE_CLIENT_ID` entry**. When the var is `None`, `google_id_token.verify_oauth2_token(token, …, None)` throws immediately on every token, mapping to `GoogleTokenError` → HTTP 401. Every Google sign-in attempt returns `401 Invalid Google token` before any account lookup happens.

The Google OAuth Client ID is already embedded in `web/index.html`:
```
922703694770-9c46rs93900v1lrv0qr2rcj8644n1i1r.apps.googleusercontent.com
```
This same value must be present in the backend environment so the token audience check succeeds.

#### 2. CORS / preflight rejection on web

The Flutter web app runs on a dynamic dev-server port (e.g. `localhost:52765`). The backend's `CORSMiddleware` has `allow_origin_regex=r"http://localhost:\d+"` which should match it, but the combination of `allow_credentials=True` + wildcard headers (`"*"`) causes some browsers to reject the preflight for `POST /auth/google` (JSON body → Content-Type preflight required). This must be verified and the explicit `allow_headers` list confirmed.

#### 3. FedCM spurious `NetworkError` snackbar on web (UX regression)

`google_web_button_web.dart` calls `_sharedGoogleSignIn.signInSilently()` in `initState`. When FedCM is active in Chrome and no stored credential exists, the FedCM pipe emits a `NetworkError` into `onCurrentUserChanged.onError`. This fires the snackbar message "Google sign-in failed: NetworkError" **before the user has clicked anything** — creating a false error impression.

#### 4. Mobile: `GoogleSignIn.signIn()` returns `null` without `google-services.json`

`AuthRepository` constructs `GoogleSignIn(scopes: ['email', 'profile'])`. On Android without a valid `google-services.json` the picker either never opens or returns `null` (treated as `GoogleSignInCancelledError` — silent fail). The error mapping logic in `loginWithOAuth` contains a subtle bug:
```dart
if (msg.contains('cancel') || msg.contains('dismiss') || msg.contains('network_error').toString() == 'false') {
```
`.toString() == 'false'` evaluates on the bool result of `contains`, not on the string — the clause is always `false`, meaning this catches only cancel/dismiss (correct result, but confusing code). Should be a clear comment.

---

### P1 — UI layout regressions (carry-forward from original)

1. **Signup Step 1 is scrollable** — brand header + identity form pushes content above viewport fold on small phones.
2. **OTP step is partially hidden** — Steps 2–4 also wrapped in `SingleChildScrollView`; OTP boxes below fold.
3. **No focus border on OTP boxes** — `_buildBox` uses a static border, no focused-state indicator.
4. **Login form is scrollable** — `LoginScreen` `SingleChildScrollView` is unnecessary on normal phones.
5. **OTP digit invisible when focused** — Global `InputDecorationTheme.focusedBorder` paints over digit.
6. **OTP focus border causes layout shift** — Width change 1.5→2.0 on focus reflows `TextField` content.

---

## What Changes

### Fix A — Backend `.env`: add `GOOGLE_CLIENT_ID`

```
GOOGLE_CLIENT_ID=922703694770-9c46rs93900v1lrv0qr2rcj8644n1i1r.apps.googleusercontent.com
```

This single line unblocks **all** Google sign-in on **all** platforms. The value must match the Client ID in `web/index.html`.

### Fix B — Backend `main.py`: harden CORS for `/auth/google`

Verify `allow_headers` includes `Content-Type` explicitly (not just `"*"`) to ensure preflight for JSON body is allowed. Add `allow_origin_regex` check comment. No functional change needed if `"*"` is already working — just document.

### Fix C — Flutter web: suppress spurious FedCM `NetworkError` in `google_web_button_web.dart`

Add `bool _silentPhase = true` flag. Set it to `false` in a post-frame callback after `signInSilently()`. In the `onError` stream handler, if `_silentPhase` is still active and the error string contains `NetworkError`, swallow silently (no snackbar). This prevents the spurious error before user interaction.

### Fix D — Flutter auth: clarify `loginWithOAuth` error mapping in `auth_repository.dart`

Add a comment explaining the `.toString() == 'false'` dead clause so future maintainers understand it is harmless. No runtime change.

### Fix E — UI layout regressions (carry-forward)

Full detail in original proposal — Remove `SingleChildScrollView`, shrink brand headers, add `AnimatedContainer` focus border to OTP boxes, fix `InputDecoration` border inheritance.

---

## Affected Files

### Backend
| File | Change |
|---|---|
| `finwhiz_backend/.env` | Add `GOOGLE_CLIENT_ID` |
| `backend/app/main.py` | Add CORS clarity comment |

### Flutter — auth integration
| File | Change |
|---|---|
| `lib/features/auth/data/google_web_button_web.dart` | Suppress FedCM `NetworkError` during silent sign-in phase |
| `lib/features/auth/data/auth_repository.dart` | Clarify error mapping comment |

### Flutter — UI layout
| File | Change |
|---|---|
| `lib/features/auth/presentation/signup_page.dart` | Remove scroll wrapper; shrink header |
| `lib/features/auth/login_screen.dart` | Remove scroll wrapper; shrink header |
| `lib/features/auth/presentation/widgets/signup_step_verification.dart` | OTP focus border + digit visibility |

---

## Non-Goals

- No changes to Google Cloud Console project settings
- No changes to Android `google-services.json` or iOS `GoogleService-Info.plist`
- No changes to any other OAuth providers
- No changes to non-auth feature code

---

## Verification Plan

| # | Action | Expected result |
|---|---|---|
| 1 | Backend: `docker-compose up --build` after adding `GOOGLE_CLIENT_ID` | Logs: `GOOGLE_CLIENT_ID` is not `None`; no `TEMP_DEBUG_GOOGLE_TOKEN_ERROR` |
| 2 | Flutter web dev: Open Login → **no** snackbar before any interaction | Console clean; no FedCM `NetworkError` snackbar |
| 3 | Click "Continue with Google" → select a Google account | Picker closes; spinner → redirects to `/home` (existing) or `/signup?resumeProfile=true` (new) |
| 4 | DevTools Network: `POST /auth/google` | Returns `200` with `access_token` + `refresh_token` + `is_new_user` |
| 5 | Signup page: click "Sign in with Google" | Same successful flow |
| 6 | Android emulator: tap "Continue with Google" | Picker opens; successful backend exchange |
| 7 | Wrong `GOOGLE_CLIENT_ID` in backend | `401` returned; app shows error banner, no crash |
| 8 | UI check: Signup Step 1 on 375×667 device | All content visible without scrolling |
| 9 | UI check: OTP step — tap each box | Blue focus border + glow on active box |
| 10 | `flutter analyze` | Zero new warnings |
