# Tasks — `bug-fixes-auth-pipeline`

## 0. Pre-work: Read & Baseline

- [x] 0.1 Read `finwhiz_backend/.env` — confirm `GOOGLE_CLIENT_ID` is absent
- [x] 0.2 Read `web/index.html` — confirm the `google-signin-client_id` meta tag value
- [x] 0.3 Read `backend/app/services/auth_service.py:249` — confirm `GOOGLE_CLIENT_ID = os.getenv("GOOGLE_CLIENT_ID")`
- [x] 0.4 Run `flutter run -d chrome` and open Login — observe the "Google sign-in failed: NetworkError" snackbar baseline
- [x] 0.5 Attempt a Google sign-in on web — confirm it returns `401 Invalid Google token` from the backend

---

## 1. Fix A — Backend: Add `GOOGLE_CLIENT_ID` to `.env`

- [x] 1.1 Open `finwhiz_backend/.env`
- [x] 1.2 Add the line:
  ```
  GOOGLE_CLIENT_ID=922703694770-9c46rs93900v1lrv0qr2rcj8644n1i1r.apps.googleusercontent.com
  ```
  (value must match `web/index.html` meta tag)
- [x] 1.3 Save and rebuild Docker backend: `docker-compose up --build backend`
- [x] 1.4 Verify: inspect backend startup logs — confirm `GOOGLE_CLIENT_ID` env var is non-None (look at `TEMP_DEBUG_GOOGLE_TOKEN_ERROR` — it should no longer appear on a valid token)

---

## 2. Fix B — Backend: Add CORS comment to `main.py`

- [x] 2.1 Open `backend/app/main.py`
- [x] 2.2 Add the following two-line comment immediately before `allow_origin_regex`:
  ```python
  # allow_origin_regex covers the Flutter web dev server on any local port.
  # allow_headers="*" with allow_credentials=True: FastAPI echoes the
  # request's Access-Control-Request-Headers, satisfying the CORS spec.
  ```
- [x] 2.3 No other changes to CORS config

---

## 3. Fix C — Flutter Web: Suppress FedCM `NetworkError` in `google_web_button_web.dart`

- [x] 3.1 Open `lib/features/auth/data/google_web_button_web.dart`
- [x] 3.2 In `_GoogleWebButtonState`, add a new field after `_handled`:
  ```dart
  bool _silentPhase = true;
  ```
- [x] 3.3 In `initState()`, change `onError: widget.onError` to `onError: _handleError`:
  ```dart
  _sub = _sharedGoogleSignIn.onCurrentUserChanged
      .listen(_handleAccount, onError: _handleError);
  ```
- [x] 3.4 In `initState()`, add the post-frame callback **after** the `signInSilently()` call:
  ```dart
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) setState(() => _silentPhase = false);
  });
  ```
- [x] 3.5 Add the new `_handleError` method to `_GoogleWebButtonState`:
  ```dart
  void _handleError(Object error) {
    if (_silentPhase && error.toString().contains('NetworkError')) return;
    widget.onError(error);
  }
  ```
- [ ] 3.6 Verify: run on Chrome, open login — **no** snackbar appears before clicking anything
- [ ] 3.7 Verify: click the Google button and cancel — no spurious snackbar

---

## 4. Fix D — Flutter: Clarify error mapping in `auth_repository.dart`

- [x] 4.1 Open `lib/features/auth/data/auth_repository.dart`
- [x] 4.2 Locate `loginWithOAuth()` at line ~148–158 — find the error mapping block
- [x] 4.3 Remove the dead `|| msg.contains('network_error').toString() == 'false'` clause
- [x] 4.4 Add the clarifying comment above the `if` block (see `spec.md` Fix D)
- [x] 4.5 Verify: `flutter analyze` — no new warnings

---

## 5. Fix E1 — Login Screen: Remove `SingleChildScrollView`

- [x] 5.1 Open `lib/features/auth/login_screen.dart`
- [x] 5.2 In `build()`, remove the `SingleChildScrollView` wrapper (keep `Padding` and `Column` as children of `ConstrainedBox`)
- [x] 5.3 Remove `physics: const ClampingScrollPhysics()` (no longer needed)
- [x] 5.4 In `_BrandHeader`:
  - Change icon container: `width: 72, height: 72` ? `width: 52, height: 52`
  - Change `BorderRadius.circular(20)` ? `BorderRadius.circular(16)`
  - Change icon `size: 40` ? `size: 26`
  - Change `SizedBox(height: 12)` ? `SizedBox(height: 8)` (gap between icon and wordmark)
  - Add `fontSize: 28` and update `letterSpacing: -0.02 * 28` to the `headlineXL` style

---

## 6. Fix E2 — Signup Page: Remove `SingleChildScrollView`

- [x] 6.1 Open `lib/features/auth/presentation/signup_page.dart`
- [x] 6.2 In `_buildStep1Layout()`: remove `SingleChildScrollView`, replace with `Center ? ConstrainedBox ? Padding ? Column(mainAxisSize: min)`
- [x] 6.3 Change top spacer: `SizedBox(height: 24)` ? `SizedBox(height: 8)`
- [x] 6.4 Change header-to-form gap: `SizedBox(height: 40)` ? `SizedBox(height: 20)`
- [x] 6.5 In `_BrandHeader` (signup): apply same size changes as login (task 5.4 above)
- [x] 6.6 In `_buildWizardBody()`: remove `SingleChildScrollView`, replace with `Center ? ConstrainedBox ? Padding ? Column(mainAxisSize: min)`

---

## 7. Fix E3 — OTP Widget: Focus Border + Digit Visibility

- [x] 7.1 Open `lib/features/auth/presentation/widgets/signup_step_verification.dart`
- [x] 7.2 Add field `int _focusedIndex = -1;` to `_SignupStepVerificationState`
- [x] 7.3 In `initState()`, add listener to each `_nodes[i]`:
  ```dart
  for (int i = 0; i < _nodes.length; i++) {
    _nodes[i].addListener(() {
      if (mounted) setState(() => _focusedIndex = _nodes[i].hasFocus ? i : -1);
    });
  }
  ```
- [x] 7.4 In `_buildBox()`, change `Container` ? `AnimatedContainer(duration: const Duration(milliseconds: 180), …)`
- [x] 7.5 In `_buildBox()`, update `BoxDecoration.border`:
  ```dart
  border: Border.all(
    color: isFocused ? sc.primary : sc.outlineVariant,
    width: 1.5,  // constant — prevents layout shift
  ),
  ```
- [x] 7.6 In `_buildBox()`, add `boxShadow`:
  ```dart
  boxShadow: isFocused
      ? [BoxShadow(color: sc.primary.withValues(alpha: 0.10), blurRadius: 6, offset: const Offset(0, 2))]
      : [],
  ```
- [x] 7.7 In `_buildBox()`, update `TextField.decoration` to override all border states:
  ```dart
  decoration: const InputDecoration(
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    counterText: '',
  ),
  ```
- [x] 7.8 Update `TextField.style`:
  ```dart
  style: sc.headlineLG.copyWith(color: sc.onSurface),
  ```

---

## 8. Integration Test

- [ ] 8.1 Start backend with updated `.env`: `docker-compose up`
- [ ] 8.2 Start Flutter web: `flutter run -d chrome`
- [ ] 8.3 Open Login screen — confirm **no snackbar** before interaction
- [ ] 8.4 Click "Continue with Google" ? complete Google sign-in ? verify redirect to `/home` or `/signup?resumeProfile=true`
- [ ] 8.5 Open DevTools Network — confirm `POST http://localhost:8001/auth/google` returned `200`
- [ ] 8.6 Check response body: `{ access_token, refresh_token, is_new_user }`
- [ ] 8.7 Open Signup ? click "Sign in with Google" — same success flow
- [ ] 8.8 Temporarily break `GOOGLE_CLIENT_ID` in `.env` ? verify `401` ? app shows error banner, no crash ? restore

---

## 9. UI Regression Check

- [ ] 9.1 Run on 375×667 emulator (iPhone SE): Login screen fits without scroll
- [ ] 9.2 Run on 375×667 emulator: Signup Step 1 fits without scroll; "Already have account?" visible
- [ ] 9.3 Tap "Continue" on Step 1: OTP step appears; all 6 boxes + Verify button visible without scroll
- [ ] 9.4 Tap each OTP box: focused box shows blue border + glow; unfocused reverts to grey
- [ ] 9.5 Enter a digit in each OTP box: digits visible in dark text
- [ ] 9.6 Trigger shake animation (wrong OTP): box 0 re-focused with blue border after shake

---

## 10. Validation

- [ ] 10.1 `flutter analyze` — zero new warnings
- [ ] 10.2 `flutter test` — all existing tests pass
- [ ] 10.3 Manual QA on Android emulator (Google sign-in + UI layout)
- [ ] 10.4 Manual QA on Chrome (Google sign-in web flow + UI layout)
