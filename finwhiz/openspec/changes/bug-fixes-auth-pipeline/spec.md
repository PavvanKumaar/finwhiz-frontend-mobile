# Spec — `bug-fixes-auth-pipeline`

This spec provides exact before/after code for every change. Each section maps to a fix ID from `design.md`.

---

## Fix A — Backend `.env`: Add `GOOGLE_CLIENT_ID`

**File:** `finwhiz_backend/.env`

```diff
# Backend Service
 GROQ_API_KEY=gsk_
 DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}
+GOOGLE_CLIENT_ID=922703694770-9c46rs93900v1lrv0qr2rcj8644n1i1r.apps.googleusercontent.com
 JWT_SECRET_KEY=your_super_secret_random_string
```

**Why:** `auth_service.py:249` reads `GOOGLE_CLIENT_ID = os.getenv("GOOGLE_CLIENT_ID")`. Without this, every `POST /auth/google` call returns `401 Invalid Google token` because `google_id_token.verify_oauth2_token(token, …, None)` cannot validate the token audience.

**Invariants:**
- The value must exactly match `meta[name="google-signin-client_id"]` in `web/index.html`.
- Do not commit this file with the real key to a public repository. Use a secrets manager or CI env injection for production.

---

## Fix B — Backend `main.py`: CORS documentation comment

**File:** `backend/app/main.py`

```diff
 app.add_middleware(
     CORSMiddleware,
     allow_origins=[
         "http://localhost:5173",
         "http://localhost:3000",
         "https://wedded-preliberally-ivan.ngrok-free.dev",
     ],
+    # allow_origin_regex covers the Flutter web dev server on any port.
+    # allow_headers="*" with allow_credentials=True: FastAPI echoes the
+    # request's Access-Control-Request-Headers back, satisfying the CORS spec.
     allow_origin_regex=r"http://localhost:\d+",
     allow_credentials=True,
     allow_methods=["*"],
     allow_headers=["*"],
 )
```

**No runtime behavior change.** Comment only.

---

## Fix C — Flutter web: Suppress FedCM `NetworkError` in `google_web_button_web.dart`

**File:** `lib/features/auth/data/google_web_button_web.dart`

### State field addition

```dart
// ADD to _GoogleWebButtonState fields:
bool _silentPhase = true;
```

### `initState` change

```dart
// BEFORE
@override
void initState() {
  super.initState();
  _sub = _sharedGoogleSignIn.onCurrentUserChanged
      .listen(_handleAccount, onError: widget.onError);
  _sharedGoogleSignIn.signInSilently();
}
```

```dart
// AFTER
@override
void initState() {
  super.initState();
  _sub = _sharedGoogleSignIn.onCurrentUserChanged
      .listen(_handleAccount, onError: _handleError);
  _sharedGoogleSignIn.signInSilently();
  // Clear the silent phase after the first frame so that any NetworkError
  // emitted during signInSilently (FedCM "no credential" pseudo-error) is
  // suppressed, while real errors from user-initiated sign-in are forwarded.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) setState(() => _silentPhase = false);
  });
}
```

### New `_handleError` method

```dart
// ADD new method to _GoogleWebButtonState:
void _handleError(Object error) {
  // FedCM emits a NetworkError when signInSilently() finds no stored
  // credential — this is not a real error, just "no returning user".
  // Suppress it during the silent phase to avoid a false snackbar.
  if (_silentPhase && error.toString().contains('NetworkError')) return;
  widget.onError(error);
}
```

**Invariants:**
- `_handleAccount` is unchanged — it still guards against double-firing via `_handled`.
- `dispose()` is unchanged — it still cancels `_sub` and resets `_handled`.
- Real errors from the user-triggered `signIn()` (after `_silentPhase = false`) are always forwarded.

---

## Fix D — Flutter: Clarify `loginWithOAuth` error mapping comment

**File:** `lib/features/auth/data/auth_repository.dart`

```dart
// BEFORE
try {
  account = await _googleSignIn.signIn();
} catch (e) {
  final msg = e.toString().toLowerCase();
  if (msg.contains('cancel') || msg.contains('dismiss') || msg.contains('network_error').toString() == 'false') {
    throw const GoogleSignInCancelledError();
  }
  throw ServerError('Google Sign-In failed: $e');
}
```

```dart
// AFTER
try {
  account = await _googleSignIn.signIn();
} catch (e) {
  final msg = e.toString().toLowerCase();
  // Note: `msg.contains('network_error').toString() == 'false'` is always
  // false (bool.toString() is never 'false' when the condition matches), so
  // this clause is effectively dead. Only cancel/dismiss are caught here.
  // The network_error clause was intended to NOT catch network errors, which
  // is the correct outcome — it just reads misleadingly.
  if (msg.contains('cancel') || msg.contains('dismiss')) {
    throw const GoogleSignInCancelledError();
  }
  throw ServerError('Google Sign-In failed: $e');
}
```

**Invariants:**
- Runtime behavior is unchanged (the removed clause was always false).
- `GoogleSignInCancelledError` is still thrown for cancel/dismiss only.
- Network errors still propagate as `ServerError`.

---

## Fix E — UI Layout Regressions (carry-forward from original spec.md)

### Fix E1 — Login Screen (carry-forward)

**File:** `lib/features/auth/login_screen.dart`

No change needed — `login_screen.dart` already uses `Center ? ConstrainedBox ? SingleChildScrollView ? Padding ? Column` (the SingleChildScrollView is still present in the `build` method at line 130). It needs to be replaced:

```dart
// BEFORE (line 127–136)
return ResponsiveAuthScaffold(
  body: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
```

```dart
// AFTER
return ResponsiveAuthScaffold(
  body: Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
```

**_BrandHeader in login_screen.dart:**

```dart
// BEFORE
Container(
  width: 72,
  height: 72,
  decoration: BoxDecoration(
    color: sc.primary.withValues(alpha: 0.08),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Icon(needsCode ? Icons.security_rounded : Icons.account_balance_wallet_rounded, size: 40, color: sc.primary),
),
const SizedBox(height: 12),
Text('FinWhiz', style: sc.headlineXL.copyWith(color: sc.primary, letterSpacing: -0.02 * 36)),
```

```dart
// AFTER
Container(
  width: 52,
  height: 52,
  decoration: BoxDecoration(
    color: sc.primary.withValues(alpha: 0.08),
    borderRadius: BorderRadius.circular(16),
  ),
  child: Icon(needsCode ? Icons.security_rounded : Icons.account_balance_wallet_rounded, size: 26, color: sc.primary),
),
const SizedBox(height: 8),
Text('FinWhiz', style: sc.headlineXL.copyWith(color: sc.primary, fontSize: 28, letterSpacing: -0.02 * 28)),
```

---

### Fix E2 — Signup Page (carry-forward)

**File:** `lib/features/auth/presentation/signup_page.dart`

See original `spec.md` Fix 1 (`_buildStep1Layout`) and Fix 2 (`_buildWizardBody`) — unchanged.

---

### Fix E3 — OTP Verification Widget (carry-forward)

**File:** `lib/features/auth/presentation/widgets/signup_step_verification.dart`

See original `spec.md` Fix 3 (focus border), Fix 5 (digit visibility), Fix 6 (constant border width) — unchanged.

---

## Acceptance Criteria

| AC | Criterion | Verification |
|---|---|---|
| AC-0 | `POST /auth/google` returns `200` after `.env` fix | `curl -X POST http://localhost:8001/auth/google -H "Content-Type: application/json" -d '{"id_token":"<real_token>"}'` |
| AC-1 | No snackbar fires before user clicks Google button on web | Open login in Chrome with DevTools; observe no snackbar before click |
| AC-2 | Web: clicking Google button ? picker ? `/home` or `/signup?resumeProfile=true` | Manual flow test |
| AC-3 | Mobile: Google button ? picker ? backend exchange ? success | Flutter run on Android emulator |
| AC-4 | New Google account ? `/signup?resumeProfile=true` | Use a fresh Google account not previously signed in |
| AC-5 | Invalid `GOOGLE_CLIENT_ID` in backend ? `401` ? app error banner | Set wrong client ID, verify banner, no crash |
| AC-6 | Login form fits 375×667 without scroll | Flutter run on iPhone SE emulator |
| AC-7 | Signup Step 1 fits 375×667 without scroll | Same |
| AC-8 | OTP boxes show blue border + glow on focus | Tap each OTP box in sequence |
| AC-9 | OTP digits visible while typing | Type a digit, verify it shows in dark text |
| AC-10 | `flutter analyze` zero new warnings | `flutter analyze` |
