## 1. State Management & API Readiness

- [ ] 1.1 Verify and enhance `SignupProvider` in `lib/features/auth/providers/signup_provider.dart` to support Name, Email, OTP verification state, Password confirmation, and Profile preferences (Country, Language, Currency, Usage Goals multi-select).
- [ ] 1.2 Implement mock async simulation for API endpoints (`sendOtp()`, `verifyOtp()`, `signupWithGoogle()`, `completeRegistration()`) with clean error handling for future backend plug-and-play.

## 2. Core Registration Workflow & UI Forms

- [ ] 2.1 Refine `SignupPage` in `lib/features/auth/presentation/signup_page.dart` to manage 4-step navigation with smooth `AnimatedSwitcher` transitions and top-bar progress indicator.
- [ ] 2.2 Align Form 1 (Identity Step) in `lib/features/auth/presentation/widgets/signup_step_identity.dart` with Name and Email inputs and real-time form validation.
- [ ] 2.3 Implement OTP Verification Dialog (`OtpPopup`) in `lib/features/auth/presentation/widgets/otp_popup.dart` triggered upon email entry, including a "Resend Code" action and verification status updates.
- [ ] 2.4 Align Form 3 (Security Step) in `lib/features/auth/presentation/widgets/signup_step_security.dart` with password and password confirmation inputs, visibility toggles, and validation indicators.
- [ ] 2.5 Align Form 4 (Profile Details Step) in `lib/features/auth/presentation/widgets/signup_step_profile.dart` with Country, Language, Currency pickers, and interactive multi-select chips for "How they want to use FinWhiz".

## 3. Google OAuth & Micro-Animations Alignment

- [ ] 3.1 Implement and verify Google OAuth Sign-Up button in `lib/features/auth/presentation/widgets/google_signup_button.dart` with branded styling and visual loading state.
- [ ] 3.2 Ensure every primary and secondary button across all 4 sign-up forms implements smooth scale and hover shadow micro-animations.
- [ ] 3.3 Verify visual integration and navigation flow between `LoginScreen` (`lib/features/auth/presentation/login_screen.dart`) and `SignupPage`.

## 4. Verification & Testing

- [ ] 4.1 Perform end-to-end user flow verification from Form 1 through Form 4, checking state retention when navigating backwards and forwards.
- [ ] 4.2 Verify OTP modal display, code submission, and error handling.
- [ ] 4.3 Run Flutter widget and integration tests to ensure clean compilation and adherence to Systematic Clarity theme tokens.
