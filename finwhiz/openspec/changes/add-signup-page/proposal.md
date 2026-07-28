## Why

The app currently only supports Login — there is no Signup flow. Users cannot self-register, and there is no email-ownership verification or social auth option. This blocks new-user onboarding entirely.

## What Changes

- **Add a Signup page** (email, password, confirm password, name) — restyled to the **Systematic Clarity** design system from `stitch_finwhiz_ui_ux_concept` (pill inputs/buttons, soft neutrals, Stitch-defined type scale), not the legacy `app_theme.dart` palette.
- **Add email OTP verification**: a popup/modal triggers once a valid email is entered, blocking account creation until the email is verified.
- **Add "Sign up with Google"**: an OAuth-style button that bypasses OTP (Google-verified email treated as pre-verified).
- **Add shared button/field animation primitives** (`animated_button.dart`, `animated_input_field.dart`), themed to Systematic Clarity, used by both Login and Signup so the two screens move in lockstep instead of drifting apart.
- **Add a `SystematicClarityTheme` extension** in `app_theme.dart` (additive, alongside the legacy tokens) so Auth can adopt the new look without forcing an app-wide re-theme in this change.
- **Add an `AuthApi` interface + stub implementation** so the full Signup UX can be built, demoed, and tested before the real backend exists — swapping to the live API later requires no widget-level changes.

## Impact

- Affected capability: `auth` (new: signup, email-verification; extended: login-adjacent shared widgets + theme)
- Affected code:
  - `lib/features/auth/data/auth_api.dart` (new interface)
  - `lib/features/auth/data/auth_api_stub.dart` (new mock)
  - `lib/features/auth/providers/signup_provider.dart` (new)
  - `lib/features/auth/presentation/signup_page.dart` (new)
  - `lib/features/auth/presentation/widgets/otp_popup.dart` (new)
  - `lib/features/auth/presentation/widgets/google_signup_button.dart` (new)
  - `lib/shared/widgets/animated_button.dart`, `animated_input_field.dart` (new, retrofitted into existing Login page)
  - `lib/core/theme/app_theme.dart` (extended — `SystematicClarityTheme` added, legacy tokens untouched)
  - `lib/core/providers/auth_provider.dart` (extended — no breaking change to existing offline-fallback behavior)
- **Breaking changes:** none. Login's offline-fallback logic (per the existing offline-login design) is untouched; only its visual styling changes via the shared widgets. Signup is purely additive.
- **Out of scope:** real backend endpoints (tracked separately once backend is available — this change only defines the contract via `AuthApi`), password-reset flow, phone-based OTP, re-theming any screen outside the Auth flow.