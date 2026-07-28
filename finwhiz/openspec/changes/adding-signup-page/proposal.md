## Why

The FinWhiz application currently lacks a user registration flow, preventing new users from self-registering or verifying their email ownership. To enable user onboarding, capture essential financial personalization preferences, and align with the modern "Systematic Clarity" brand identity, we need a comprehensive multi-step Signup wizard. This wizard guides users through identity collection, email verification via OTP, secure password setup, and personalized profile configuration (country, currency, language, and usage goals), seamlessly integrated with smooth button and step animations.

## What Changes

- **Add a Multi-Step Signup Wizard (`signup_page.dart`)**: Built using the "Systematic Clarity" UI/UX design tokens (Hanken Grotesk and Inter typography, pill-shaped inputs, and soft neutral backgrounds) from `stitch_finwhiz_ui_ux_concept`. Structured into 4 distinct sequential steps:
  - **Form 1 (Identity)**: Full Name and Email Address inputs.
  - **Form 2 (Verification)**: Email OTP verification step (6-digit OTP code input, verify action, and 30-second resend cooldown timer).
  - **Form 3 (Security)**: Password and Password Confirmation inputs with matching validation.
  - **Form 4 (Profile Details & Preferences)**: Country selection, Language preference, Currency selection, and a multi-select questionnaire for "How do you want to use FinWhiz?" (e.g., Personal Budgeting, Expense Tracking, Investment Monitoring, Small Business).
- **Add Google Signup Option (`google_signup_button.dart`)**: An OAuth-style signup button available on the initial screen that authenticates with Google, bypassing Form 1 and Form 2 (as email is pre-verified) and routing directly to Form 4 (Profile Details).
- **Add Smooth Shared & Step Animations (`animated_button.dart`, `animated_input_field.dart`)**: Introduce smooth micro-animations (scale, shadow lift, focus transitions) for buttons and inputs, as well as smooth page/step slide-and-fade transitions across the wizard stages.
- **Add Backend-Agnostic API Contract (`auth_api.dart`, `auth_api_stub.dart`)**: Define an abstract API interface and a simulated stub implementation supporting multi-step data accumulation, OTP sending/verifying, and profile registration.
- **Extend Application Theme (`app_theme.dart`)**: Add `SystematicClarityTheme` as an additive theme extension to support the new UI tokens while keeping legacy styles intact.

## Capabilities

### New Capabilities
- `user-signup`: Covers a 4-step user registration wizard (Identity, OTP Verification, Password Security, and Profile Preferences), Google OAuth registration bypass, and smooth interactive button/step animations following the Systematic Clarity design system.

### Modified Capabilities
- (None)

## Impact

- **Affected Code & UI**:
  - `lib/features/auth/presentation/signup_page.dart` (new 4-step wizard container and step views)
  - `lib/features/auth/presentation/widgets/signup_step_identity.dart` (new Form 1 widget)
  - `lib/features/auth/presentation/widgets/signup_step_verification.dart` (new Form 2 widget / OTP popup)
  - `lib/features/auth/presentation/widgets/signup_step_security.dart` (new Form 3 widget)
  - `lib/features/auth/presentation/widgets/signup_step_profile.dart` (new Form 4 widget)
  - `lib/features/auth/presentation/widgets/google_signup_button.dart` (new)
  - `lib/shared/widgets/animated_button.dart` and `lib/shared/widgets/animated_input_field.dart` (new shared animation primitives)
  - `lib/core/theme/app_theme.dart` (additive extension with `SystematicClarityTheme`)
  - `lib/features/auth/data/auth_api.dart` and `lib/features/auth/data/auth_api_stub.dart` (new API layer)
  - `lib/features/auth/providers/signup_provider.dart` (new multi-step state provider)
- **Breaking Changes**: None. Existing offline login fallback behavior for admin credentials remains untouched.
