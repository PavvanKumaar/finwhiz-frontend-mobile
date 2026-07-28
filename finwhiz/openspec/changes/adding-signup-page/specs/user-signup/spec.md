## ADDED Requirements

### Requirement: 4-Step Signup Wizard Structure
The system SHALL provide a structured 4-step registration wizard (`signup_page.dart`) adopting the Systematic Clarity design tokens (Hanken Grotesk headlines, Inter labels, pill-shaped inputs, and soft neutral backgrounds). The wizard MUST guide users sequentially through Identity (Form 1), Email Verification (Form 2), Password Security (Form 3), and Profile Details (Form 4), with smooth slide-and-fade step transitions.

#### Scenario: Advancing through wizard steps
- **WHEN** the user completes all required fields on a form step and presses the "Next" or "Continue" action
- **THEN** the system validates the inputs, updates step progress, and executes a smooth animation to transition to the subsequent form step

#### Scenario: Navigating backward in the wizard
- **WHEN** the user presses the back navigation button while on Step 2, Step 3, or Step 4
- **THEN** the system transitions smoothly to the previous step while preserving all previously entered form data

### Requirement: Form 1 - Identity Collection
The system SHALL collect the user's Full Name and Email Address in Step 1 (Form 1) of the signup wizard.

#### Scenario: Valid identity submission
- **WHEN** the user provides a non-empty name and a valid email format and clicks "Continue"
- **THEN** the system initiates the email OTP delivery code and advances to Form 2 (Email Verification)

### Requirement: Form 2 - Email OTP Verification
The system SHALL require email ownership verification in Step 2 (Form 2) via a 6-digit OTP code input. The step MUST provide a resend option regulated by a 30-second cooldown timer.

#### Scenario: Successful OTP verification
- **WHEN** the user inputs the correct 6-digit verification code
- **THEN** the system displays a success animation, marks the email address as verified, and advances the wizard to Form 3 (Password Security)

#### Scenario: Incorrect OTP entered
- **WHEN** the user inputs an incorrect 6-digit verification code
- **THEN** the system triggers a shake error animation and displays an inline error message (#ba1a1a) without clearing form inputs or advancing

#### Scenario: Email address modified after verification
- **WHEN** the user returns to Form 1 and changes their email address after having verified it
- **THEN** the system revokes the verification status and requires completing Form 2 again for the new address

### Requirement: Form 3 - Password Security Setup
The system SHALL collect a Password and Password Confirmation in Step 3 (Form 3) of the wizard, enforcing strong password requirements and matching validation.

#### Scenario: Matching and valid passwords submitted
- **WHEN** the user enters matching passwords that satisfy length and complexity requirements and clicks "Continue"
- **THEN** the system securely stores the password in state and advances to Form 4 (Profile Details)

#### Scenario: Mismatched passwords entered
- **WHEN** the user enters passwords that do not match
- **THEN** the system displays an inline validation error and prevents advancing to Form 4

### Requirement: Form 4 - Profile Details and Preferences
The system SHALL collect financial personalization data in Step 4 (Form 4) of the wizard, including Country selection, Language preference, Currency selection, and a multi-select questionnaire for "How do you want to use FinWhiz?".

#### Scenario: Completing profile questionnaire
- **WHEN** the user selects their country, language, currency, and one or more usage goals (e.g., Personal Budgeting, Expense Tracking, Investment Monitoring, Small Business) and clicks "Complete Signup"
- **THEN** the system bundles all data across Forms 1-4 into a complete signup payload and submits it to the authentication API

### Requirement: Google OAuth Social Signup
The system SHALL provide a "Sign up with Google" button on the initial screen styled to match primary button sizing with standard Google icon branding.

#### Scenario: Social signup execution
- **WHEN** the user taps "Sign up with Google" and authenticates successfully via OAuth
- **THEN** the system bypasses Form 1 (Identity) and Form 2 (OTP Verification) and transitions directly to Form 4 (Profile Details) to capture necessary financial preferences

### Requirement: Shared Smooth Button and Input Animations
The system SHALL provide shared animation primitives (`AnimatedButton` and `AnimatedInputField`) that apply smooth scaling, shadow transitions, and focus border animations across both the existing Login page and all steps of the new Signup wizard.

#### Scenario: User interacts with action buttons
- **WHEN** the user presses or hovers over buttons on Login or Signup wizard screens
- **THEN** the button executes a smooth scale-down tap animation and subtle elevation shadow lift

### Requirement: Backend-Agnostic API Readiness
The authentication layer SHALL interact with an abstract `AuthApi` interface rather than direct network calls, with an `AuthApiStub` providing simulated latency and configurable responses for multi-step data accumulation, OTP sending/verifying, and profile registration.

#### Scenario: Offline or stubbed API execution
- **WHEN** the app runs against `AuthApiStub` prior to live backend availability
- **THEN** all multi-step signup wizard actions execute with simulated network latency and realistic response models
