## Why

FinWhiz requires a high-conversion, multi-step user onboarding and sign-up experience that aligns with the "Systematic Clarity" design system defined in `stitch_finwhiz_ui_ux_concept`. Providing a structured 4-step registration workflow with interactive OTP email verification, Google social sign-up, smooth micro-animations, and profile customization ensures high trust, an engaging user experience, and readiness for backend API integration.

## What Changes

- **Multi-Step Registration Workflow**: Implement a structured 4-form sign-up sequence:
  - **Form 1 (Identity)**: Name and Email input fields with validation and clean typography.
  - **Form 2 (Verification)**: Interactive OTP popup modal triggered upon entering email for instant email verification.
  - **Form 3 (Security)**: Password and password confirmation inputs with visibility toggles and security indicators.
  - **Form 4 (Profile Details)**: Onboarding preferences including Country, Language, Currency selection, and a multi-select grid for "How they want to use FinWhiz".
- **Google OAuth Sign-Up**: Add an option to sign up using Google with branded styling and smooth visual transitions.
- **UI/UX & Animation Alignment**: Integrate smooth animations across all buttons, form transitions, and hover states, strictly following the color palette, typography (Hanken Grotesk & Inter), spacing, and elevation rules from `stitch_finwhiz_ui_ux_concept`.
- **API Readiness**: Structure state management and verification callbacks cleanly so backend API endpoints can be plugged in immediately upon availability.
- **Login Integration**: Seamlessly connect the new sign-up flow with the existing login page, allowing smooth transitions between login and registration.

## Capabilities

### New Capabilities
- `user-signup-flow`: Covers the multi-step registration workflow (Identity, OTP Verification Modal, Password Confirmation, Profile Details) with animation and state management.
- `social-auth-google`: Covers Google OAuth sign-up and login button integration with visual feedback.

### Modified Capabilities
- (None)

## Impact

- `lib/features/auth/presentation/signup_page.dart`: Core multi-step sign-up container and step controller.
- `lib/features/auth/presentation/widgets/`: Individual step form widgets (`signup_step_identity.dart`, `signup_step_verification.dart`, `otp_popup.dart`, `signup_step_security.dart`, `signup_step_profile.dart`, `google_signup_button.dart`).
- `lib/features/auth/presentation/login_screen.dart`: Navigation and visual alignment with the new sign-up experience.
