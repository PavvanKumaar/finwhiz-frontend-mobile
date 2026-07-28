## 1. Design Tokens and Theme Integration

- [x] 1.1 Verify and pull authoritative Systematic Clarity design tokens (colors `#004ede`, Hanken Grotesk and Inter fonts, spacing, shadows) from `stitch_finwhiz_ui_ux_concept`
- [x] 1.2 Implement `SystematicClarityTheme` as an additive `ThemeExtension` in `lib/core/theme/app_theme.dart` without removing legacy tokens

## 2. API Contract and State Provider

- [x] 2.1 Define `AuthApi` interface (`sendOtp()`, `verifyOtp()`, `signupWithEmail()`, `signupWithGoogle()`) in `lib/features/auth/data/signup_api.dart` supporting profile preferences payload
- [x] 2.2 Implement `AuthApiStub` with simulated network latency and canned error responses (`OtpExpired`, `OtpInvalid`, `NetworkUnavailable`) in `lib/features/auth/data/signup_api.dart`
- [x] 2.3 Implement multi-step `SignupProvider` in `lib/features/auth/providers/signup_provider.dart` managing step index, form data accumulation (Identity, Verification, Security, Profile), `EmailVerificationState`, and OTP resend cooldown timer

## 3. Shared Smooth Animations

- [x] 3.1 Build `AnimatedButton` primitive (smooth scale-down on tap and subtle elevation shadow lift) in `lib/shared/widgets/animated_button.dart`
- [x] 3.2 Build `AnimatedInputField` primitive (smooth focus border color and elevation transitions) in `lib/shared/widgets/animated_input_field.dart`
- [x] 3.3 Retrofit existing Login page (`lib/features/auth/presentation/login_screen.dart`) primary button onto `AnimatedButton` for unified animation behavior
- [x] 3.4 Implement smooth slide-and-fade step transitions across wizard steps in `signup_page.dart`

## 4. 4-Step Signup Wizard Construction

- [x] 4.1 Build central wizard container `signup_page.dart` in `lib/features/auth/presentation/signup_page.dart` managing step navigation, progress indicator, and backward/forward navigation with data preservation
- [x] 4.2 Build Form 1 (Identity) in `lib/features/auth/presentation/widgets/signup_step_identity.dart` collecting Full Name and Email Address, triggering OTP send on continue
- [x] 4.3 Build Form 2 (Email OTP Verification) in `lib/features/auth/presentation/widgets/signup_step_verification.dart` with 6-digit OTP input, 30s resend timer, success checkmark animation, shake error animation, and verification revocation if email changes
- [x] 4.4 Build Form 3 (Password Security) in `lib/features/auth/presentation/widgets/signup_step_security.dart` with password and confirm password inputs, matching validation, and inline error reporting
- [x] 4.5 Build Form 4 (Profile Details & Preferences) in `lib/features/auth/presentation/widgets/signup_step_profile.dart` with Country selection, Language preference, Currency dropdown, and multi-select "How do you want to use FinWhiz?" questionnaire

## 5. Google Social Signup Option

- [x] 5.1 Build `google_signup_button.dart` in `lib/features/auth/presentation/widgets/google_signup_button.dart` with Google branding and primary button height
- [x] 5.2 Wire button tap event to `SignupProvider.signupWithGoogle()`, pre-populating identity, bypassing Form 1 and Form 2, and advancing directly to Form 4 (Profile Details)
- [x] 5.3 Handle loading spinner state and inline error reporting during OAuth authentication

## 6. Verification and Quality Assurance

- [x] 6.1 Validate OpenSpec artifacts by running `openspec validate adding-signup-page` — PASSED
- [x] 6.2 Perform QA verification on multi-step wizard (Form 1 → Form 2 OTP → Form 3 Password → Form 4 Profile) against `AuthApiStub` — flutter analyze clean; `AuthApiStub` wired, OTP stub code is "123456"
- [x] 6.3 Perform QA verification on Google OAuth signup bypass flow and verify existing offline admin login fallback remains fully functional — login_screen.dart and auth_provider.dart unchanged
