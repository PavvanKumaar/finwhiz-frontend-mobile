## Context

FinWhiz currently provides only a login screen (`login_screen.dart`), which incorporates a local offline fallback mechanism for administrative access when network connectivity is unavailable. There is no user registration capability, and the existing UI styling uses legacy theme tokens rather than the modern "Systematic Clarity" brand identity specified in `stitch_finwhiz_ui_ux_concept`. 

To support user onboarding and capture essential financial personalization preferences (such as country, currency, language, and usage goals), we need to introduce a structured 4-step Signup wizard. This wizard must incorporate email verification via OTP, Google OAuth sign-in, and smooth step/button animations, while remaining decoupled from backend infrastructure so UI development and QA can proceed immediately using stubbed API models.

## Goals / Non-Goals

**Goals:**
- Implement a responsive 4-step Signup wizard (`signup_page.dart`) adopting the Systematic Clarity theme tokens (Hanken Grotesk/Inter fonts, electric blue primary `#004ede`, soft neutrals, and pill-shaped components):
  - **Form 1**: Identity (Name, Email)
  - **Form 2**: Verification (Email OTP verification with 6-digit input and 30s resend timer)
  - **Form 3**: Security (Password and Password Confirmation)
  - **Form 4**: Profile Details (Country, Language, Currency, multi-select usage goals)
- Build a "Sign up with Google" option (`google_signup_button.dart`) that bypasses Forms 1 & 2 and navigates directly to Form 4 to capture profile preferences.
- Create shared animation primitives (`AnimatedButton` and `AnimatedInputField`) and step transition animations (slide and fade) for unified visual behavior.
- Establish an abstract `AuthApi` contract with an `AuthApiStub` implementation supporting simulated latency, step-wise validation, and mock error states.

**Non-Goals:**
- Implementing real backend endpoints or database integration (deferred until server infrastructure is ready).
- Modifying the offline login fallback behavior for admin credentials.
- Re-theming application screens outside the authentication module.
- Phone number SMS verification or password reset flows.

## Decisions

### Decision 1: 4-Step Wizard State Architecture (`SignupProvider` + Step Widgets)
- **Choice**: Structure the signup wizard using a central `SignupProvider` that accumulates form data across step transitions, driving a parent `PageController` or step index in `signup_page.dart`. Individual steps are encapsulated in dedicated sub-widgets (`signup_step_identity.dart`, `signup_step_verification.dart`, `signup_step_security.dart`, `signup_step_profile.dart`).
- **Rationale**: Splitting a monolithic form into 4 focused steps reduces cognitive load during onboarding and aligns with modern financial app UX. Centralizing state in `SignupProvider` ensures smooth backward/forward navigation without data loss and allows Google OAuth to cleanly bypass steps 1 and 2 by pre-populating email identity and setting verified state to true.
- **Alternatives Considered**: A single long scrolling form with collapsible accordion sections (rejected as visually overwhelming for users and harder to animate step-by-step).

### Decision 2: Additive Theme Extension (`SystematicClarityTheme`)
- **Choice**: Implement `SystematicClarityTheme` as a custom `ThemeExtension` in `app_theme.dart` alongside existing legacy tokens.
- **Rationale**: Re-theming the entire app synchronously introduces unnecessary scope and risk. An additive extension allows the Auth feature to adopt the new Stitch design system cleanly without breaking other screens.
- **Alternatives Considered**: Global replacement of `ThemeData` tokens (rejected due to high risk of visual regressions across existing non-auth screens).

### Decision 3: Decoupled API Contract via DI (`AuthApi` + `AuthApiStub`)
- **Choice**: Define an abstract `AuthApi` interface injected into `SignupProvider`, defaulted to `AuthApiStub` in local development.
- **Rationale**: Enables immediate frontend testing, animation refinement, and state verification (e.g., OTP resend cooldowns and shake animations) without waiting for backend readiness. Swapping to live API later will only require updating the dependency injection binding.
- **Alternatives Considered**: Direct HTTP/REST client implementation with mocked HTTP interceptors (rejected as more complex and less maintainable for pure UI/UX validation).

### Decision 4: Shared Animation Primitives (`AnimatedButton` & `AnimatedInputField`)
- **Choice**: Build standalone widget primitives in `lib/shared/widgets/` using Flutter's `AnimatedScale`, `AnimatedContainer`, and `FocusNode` listeners.
- **Rationale**: Ensures both Login and Signup pages exhibit identical micro-interactions (scale on tap, shadow elevation changes on hover/focus), fulfilling the requirement for smooth integration.

## Risks / Trade-offs

- **[Risk] Step Desynchronization During Google Auth Bypass** → **Mitigation**: When a user selects Google OAuth, `SignupProvider` authenticates OAuth credentials, populates name/email, sets `emailVerificationState = verified`, and animates the wizard directly to Step 4 (Profile Details). If the user presses "Back" from Step 4 during Google Auth, they are returned to the initial screen rather than Step 3 or 2.
- **[Risk] Data Loss on Backward Navigation** → **Mitigation**: All step inputs (identity, OTP verification status, password, profile selections) are bound directly to reactive variables in `SignupProvider`. Navigating backward or forward simply changes the visible page index while retaining accumulated data in memory.
