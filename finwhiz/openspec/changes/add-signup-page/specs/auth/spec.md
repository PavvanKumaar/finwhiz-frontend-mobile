## ADDED Requirements

### Requirement: Email Signup with OTP Verification
Users SHALL be able to create an account with name, email, and password, and MUST verify email ownership via a one-time passcode before the account is created.

#### Scenario: Valid email triggers OTP popup
- **WHEN** the user enters a syntactically valid email on the Signup page and moves focus away from the field
- **THEN** an OTP popup is displayed and a 6-digit code is sent to that email

#### Scenario: Correct OTP verifies the email
- **WHEN** the user enters the correct 6-digit OTP and taps "Verify"
- **THEN** the email is marked verified, the popup shows a success animation and auto-dismisses, and "Create Account" becomes enabled

#### Scenario: Incorrect OTP is rejected
- **WHEN** the user enters an incorrect OTP
- **THEN** the popup shows an inline error and shake animation, and the OTP field remains open for retry

#### Scenario: Editing a verified email resets verification
- **WHEN** the user changes the email after it has been verified
- **THEN** the verified state is cleared and a new OTP flow is triggered on next blur

#### Scenario: Account creation blocked until verified
- **WHEN** the email has not yet been verified
- **THEN** the "Create Account" button remains disabled

### Requirement: Google Signup
Users SHALL be able to create an account using Google OAuth as an alternative to email/password signup.

#### Scenario: Successful Google signup skips OTP
- **WHEN** the user taps "Sign up with Google" and completes OAuth successfully
- **THEN** the account is created without an OTP step, since the Google-provided email is treated as pre-verified

#### Scenario: Google signup fails or is cancelled
- **WHEN** the OAuth flow fails or is cancelled by the user
- **THEN** an inline, non-blocking error is shown and the Signup form remains usable

### Requirement: Consistent Animated Interactions
All interactive buttons on Login and Signup SHALL share the same tap-feedback and transition animations.

#### Scenario: Button tap feedback
- **WHEN** a user presses any primary, Google, verify, or resend button
- **THEN** the button scales down with a slight opacity dip on press and springs back on release

#### Scenario: Login-to-Signup navigation
- **WHEN** the user navigates from Login to Signup (or back)
- **THEN** a shared slide/fade page transition is used, matching the app's existing transition style

### Requirement: Backend-Agnostic Auth Contract
The Signup feature SHALL be implemented against an `AuthApi` interface so it can function against a stub implementation before the real backend exists, with no UI-layer changes required at migration time.

#### Scenario: Stub-backed signup works pre-backend
- **WHEN** the backend is unavailable or not yet implemented
- **THEN** `AuthApiStub` handles OTP send/verify and signup calls with simulated latency and canned responses, and the full UI flow remains functional

#### Scenario: Swapping to the real backend
- **WHEN** `AuthApiImpl` is implemented and bound in place of `AuthApiStub`
- **THEN** no changes are required in `signup_page.dart`, `otp_popup.dart`, or `google_signup_button.dart`