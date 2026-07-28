## 0. Design Tokens (do first — unblocks everything visual)
- [x] 0.1 Pull authoritative Systematic Clarity values (colors incl. shade scale, typography, spacing, shadows) from the `stitch_finwhiz_ui_ux_concept` Stitch project/design system export
- [x] 0.2 Replace `TBD` placeholders in `design.md` with confirmed values
- [x] 0.3 Add `SystematicClarityTheme` as a `ThemeExtension` in `lib/core/theme/app_theme.dart` (additive — do not remove legacy tokens)

## 1. API Contract (backend-agnostic layer)
- [x] 1.1 Define `AuthApi` abstract class with `sendOtp()`, `verifyOtp()`, `signupWithEmail()`, `signupWithGoogle()`
- [x] 1.2 Define request/response models: `OtpRequest`, `OtpVerifyResponse`, `SignupRequest`, extend existing `UserModel` if needed
- [x] 1.3 Define explicit error types: `OtpExpired`, `OtpInvalid`, `NetworkUnavailable`
- [x] 1.4 Implement `AuthApiStub` with simulated latency and canned success/failure responses

## 2. State Management
- [x] 2.1 Create `SignupProvider` depending only on `AuthApi` (constructor injection)
- [x] 2.2 Implement `EmailVerificationState` enum: `idle`, `sending`, `sent`, `verifying`, `verified`, `failed`
- [x] 2.3 Wire OTP resend cooldown timer (30s) into provider state

## 3. Shared Animated Widgets
- [x] 3.1 Build `AnimatedButton` (tap scale/opacity + spring-back)
- [x] 3.2 Build `AnimatedInputField` (focus border/elevation transition)
- [x] 3.3 Retrofit existing Login page's primary button onto `AnimatedButton`
- [x] 3.4 Add shared page-transition (slide+fade) between Login ↔ Signup routes
- [x] 3.5 Style `AnimatedButton`/`AnimatedInputField` against `SystematicClarityTheme` (pill shape, shadow, focus states)
- [x] 3.6 Confirm Login page renders correctly once it adopts the retheme via shared widgets (spot-check, not a full Login redesign)

## 4. Signup Page UI
- [x] 4.1 Build `signup_page.dart` form: name, email, password, confirm password
- [x] 4.2 Apply `SystematicClarityTheme` tokens (colors, typography, pill shapes, spacing) from `stitch_finwhiz_ui_ux_concept` — not legacy `app_theme.dart` tokens
- [x] 4.3 Wire email field blur → trigger OTP popup via `SignupProvider`
- [x] 4.4 Disable "Create Account" until `EmailVerificationState == verified`

## 5. OTP Popup
- [x] 5.1 Build `otp_popup.dart`: 6-box auto-advance input, verify button, resend button
- [x] 5.2 Add success animation (checkmark scale-in, auto-dismiss, verified badge on email field)
- [x] 5.3 Add failure animation (shake + inline error text, `#EF4444`)
- [x] 5.4 Ensure popup dismiss (tap-outside/back) preserves already-entered form data
- [x] 5.5 Reset verified state if email is edited after verification

## 6. Google Signup
- [x] 6.1 Build `google_signup_button.dart` (icon + label, full width, matches primary button sizing)
- [x] 6.2 Wire tap → `AuthProvider`/`SignupProvider.signupWithGoogle()` → `AuthApi.signupWithGoogle()`
- [x] 6.3 Add inline loading spinner state and non-blocking inline error state
- [x] 6.4 On success, skip OTP and route directly to account creation / dashboard

## 7. Validation
- [x] 7.1 `openspec validate add-signup-page` passes with no formatting errors
- [ ] 7.2 Manual QA: full signup flow against `AuthApiStub` (happy path + OTP failure + resend + Google path)
- [ ] 7.3 Manual QA: confirm existing Login page behavior (including offline-fallback admin bypass) is unaffected
- [ ] 7.4 Confirm swapping `AuthApiStub` → `AuthApiImpl` (once backend exists) requires no changes outside the DI binding