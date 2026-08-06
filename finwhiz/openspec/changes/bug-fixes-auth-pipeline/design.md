# Design — `bug-fixes-auth-pipeline`

> This document defines the **target** state after all fixes are applied. Section 1 covers the backend-frontend Google OAuth integration (new scope). Sections 2–7 cover the UI layout fixes (carry-forward from original).

---

## 1. Google Sign-In Integration Architecture

### 1.1 Token Flow (All Platforms)

```
User taps "Continue with Google"
        ¦
        ?
[Web] google_web_button_web.dart (GSI rendered button)
        ¦  onCurrentUserChanged event (FedCM credential)
        ¦  account.authentication.idToken  --------------+
        ¦                                                ¦
[Mobile/Desktop] AuthRepository.loginWithOAuth()        ¦
        ¦  GoogleSignIn.signIn() ? account              ¦
        ¦  account.authentication.idToken  --------------¦
        ¦                                                ¦
        ?                                                ?
AuthProvider.completeGoogleLogin(idToken)    AuthProvider.loginWithOAuth(config)
        ¦                                                ¦
        +------------------------------------------------+
                                 ¦
                                 ?
              AuthRepository.loginWithGoogleIdToken(idToken)
                                 ¦
                                 ?
                 AuthApi.loginWithGoogle(idToken)
                 POST /auth/google { id_token: idToken }
                                 ¦
                                 ?
              [Backend] auth_controller.google_login()
                  OAuthStrategy("google").authenticate(db, token)
                  ? GoogleStrategy.resolve(db, token)
                  ? verify_google_id_token(token)         ? needs GOOGLE_CLIENT_ID
                  ? resolve_google_user(db, claims)
                  ? create_session() + issue_token_pair()
                                 ¦
                    { access_token, refresh_token, is_new_user }
                                 ¦
                                 ?
              TokenStorage.saveTokens(access, refresh)
              AuthRepository.validateSession() ? /auth/session + /auth/me
                                 ¦
                                 ?
              AuthProvider state: AuthAuthenticated(user, session)
                                 ¦
                    _lastGoogleSignInWasNewUser == true?
                          ¦             ¦
                         Yes            No
                          ¦             ¦
                          ?             ?
                /signup?resumeProfile  /home
```

### 1.2 Backend Env Var Requirement

| Env Var | Required Value | Where set | Where read |
|---|---|---|---|
| `GOOGLE_CLIENT_ID` | `922703694770-9c46rs93900v1lrv0qr2rcj8644n1i1r.apps.googleusercontent.com` | `finwhiz_backend/.env` | `backend/app/services/auth_service.py:249` |

The value in `.env` must exactly match the `meta[name="google-signin-client_id"]` in `web/index.html`. If they diverge, the backend's audience claim check fails with `GoogleTokenError`.

### 1.3 Backend CORS Configuration (Current ? Target)

**Current `main.py` CORS:**
```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://localhost:3000",
        "https://wedded-preliberally-ivan.ngrok-free.dev",
    ],
    allow_origin_regex=r"http://localhost:\d+",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

**Issue:** `allow_headers=["*"]` with `allow_credentials=True` — the CORS spec does not allow wildcard headers when credentials are included. FastAPI's `CORSMiddleware` works around this by echoing back `Access-Control-Allow-Headers: *` only for non-credentialed requests, and for credentialed requests, it echoes the request's `Access-Control-Request-Headers`. This behavior is correct and the preflight **should** succeed. Add a comment to document this intent.

**Target (comment added for clarity):**
```python
# allow_headers="*" with allow_credentials=True: FastAPI's CORSMiddleware
# echoes Access-Control-Request-Headers back rather than "*" for credentialed
# requests, satisfying the CORS spec. The flutter web dev server port is
# covered by allow_origin_regex=r"http://localhost:\d+".
```

No code change needed — add comment only.

### 1.4 Web: FedCM `NetworkError` Suppression

**Current flow:**
```
initState()
  +- signInSilently()        ? FedCM: if no credential, emits NetworkError
  +- _sub = onCurrentUserChanged.listen(_handleAccount, onError: widget.onError)
       +- [on error] widget.onError(e)
            +- [in GoogleLoginButton] SnackBar("Google sign-in failed: $e")  ? shown before any click!
```

**Target flow:**
```
initState()
  _silentPhase = true
  +- signInSilently()
  +- WidgetsBinding.addPostFrameCallback(() => _silentPhase = false)
  +- _sub = onCurrentUserChanged.listen(_handleAccount, onError: _handleError)

_handleError(e):
  if (_silentPhase && e.toString().contains('NetworkError')) return; // suppress FedCM noise
  widget.onError(e);  // propagate real errors only
```

**State machine:**

| Phase | `_silentPhase` | Error contains "NetworkError" | Action |
|---|---|---|---|
| initState ? first frame | `true` | yes | Silently swallow (FedCM no-credential) |
| initState ? first frame | `true` | no | Propagate to `widget.onError` (real error) |
| After first frame | `false` | any | Always propagate |
| User clicks button | `false` | any | Always propagate |

---

## 2. Layout Structure — Before vs. After (carry-forward)

### Login Screen

```
BEFORE: SingleChildScrollView ? ConstrainedBox ? Column
AFTER:  Center ? ConstrainedBox ? Padding(h:24, v:20) ? Column(mainAxisSize: min)
```

### Signup Step 1

```
BEFORE: SingleChildScrollView ? ConstrainedBox ? Column
AFTER:  Center ? ConstrainedBox ? Padding(h:24, v:20) ? Column(mainAxisSize: min)
```

### Signup Wizard Steps 2–4

```
BEFORE: SingleChildScrollView ? ConstrainedBox ? Column
AFTER:  Center ? ConstrainedBox ? Padding(h:24, v:20) ? Column(mainAxisSize: min)
```

---

## 3. Brand Header Token Changes (carry-forward)

| Token | Before | After |
|---|---|---|
| Icon container size | 72×72 | 52×52 |
| Icon container border-radius | 20 | 16 |
| Icon size | 40 | 26 |
| Icon?Wordmark gap | 12 px | 8 px |
| Wordmark font size | `headlineXL` (~36px) | `headlineXL.copyWith(fontSize: 28)` |
| Header?Form gap | 40 px | 20 px |
| Top spacer | 24 px | 8 px |

---

## 4. OTP Box Focus State (carry-forward)

| Property | Unfocused | Focused |
|---|---|---|
| Border color | `sc.outlineVariant` (#C3C5D8) | `sc.primary` (#004EDE) |
| Border width | 1.5 (constant — no layout shift) | 1.5 (constant) |
| Box shadow | none | `primary × 0.10, blur 6, (0,2)` |
| Transition | — | `AnimatedContainer`, 180 ms |

---

## 5. OTP Digit Visibility Fix (carry-forward)

The global `InputDecorationTheme.focusedBorder` (blue `OutlineInputBorder`) is inherited by `_buildBox`'s `TextField` unless all four border states are overridden:

```dart
// Target — all four states must be InputBorder.none
decoration: const InputDecoration(
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,   // blocks theme fallback
  disabledBorder: InputBorder.none,
  counterText: '',
),
style: sc.headlineLG.copyWith(color: sc.onSurface),  // explicit color
```

---

## 6. Component Interaction Map

```
finwhiz_backend/.env                     ? Fix A: GOOGLE_CLIENT_ID added
  +- auth_service.py: GOOGLE_CLIENT_ID  ? read at startup
       +- verify_google_id_token()      ? validates token audience

google_web_button_web.dart              ? Fix C: suppress FedCM error
  +- _silentPhase flag
  +- _handleError() filter

auth_repository.dart                    ? Fix D: comment clarification
  +- loginWithOAuth() error mapping

login_screen.dart                       ? Fix E: no ScrollView, smaller header
signup_page.dart                        ? Fix E: no ScrollView, smaller header
signup_step_verification.dart           ? Fix E: focus border, digit visibility
```

---

## 7. Acceptance Criteria

| AC | Description |
|---|---|
| AC-0 | `POST /auth/google` returns 200 after adding `GOOGLE_CLIENT_ID` to `.env` |
| AC-1 | No snackbar appears before user interacts with Google button on web |
| AC-2 | Clicking Google button on web opens picker and completes sign-in |
| AC-3 | Mobile Google sign-in completes (picker ? backend exchange ? `/home`) |
| AC-4 | New Google user routed to `/signup?resumeProfile=true` |
| AC-5 | Wrong `GOOGLE_CLIENT_ID` in backend ? error banner, no crash |
| AC-6 | Signup Step 1 visible without scroll on iPhone SE (375×667) |
| AC-7 | OTP step visible without scroll |
| AC-8 | OTP boxes show blue border on focus |
| AC-9 | OTP digits always visible while typing |
| AC-10 | `flutter analyze` zero new warnings |
