## ADDED Requirements

### Requirement: Multi-Step Registration Sequence
The system SHALL provide a structured 4-step user registration workflow consisting of Identity, Verification, Security, and Profile Details forms.

#### Scenario: Step progression from Identity to Verification
- **WHEN** the user enters a valid Name and Email on Form 1 and clicks continue
- **THEN** the system stores the inputs and transitions to the email verification step while triggering the OTP verification popup

#### Scenario: Backward navigation between form steps
- **WHEN** the user is on Step 2, 3, or 4 and clicks the back button
- **THEN** the system navigates to the previous step without losing previously entered form data

### Requirement: Interactive Email Verification Modal Popup
The system SHALL display a modal popup dialog for entering an OTP code when the user proceeds to verifying their email address.

#### Scenario: OTP popup submission with valid code
- **WHEN** the user enters the correct 6-digit OTP code in the verification modal and submits
- **THEN** the system marks the email as verified, dismisses the modal, and advances to the Security form (Step 3)

#### Scenario: OTP popup resend action
- **WHEN** the user clicks the "Resend Code" option inside the OTP popup modal
- **THEN** the system initiates a request to resend the verification code and provides visual confirmation to the user

### Requirement: Security Password Confirmation
The system SHALL require the user to enter and confirm a secure password on Step 3 before proceeding.

#### Scenario: Password mismatch validation
- **WHEN** the user enters different strings in the password and confirm password fields and attempts to continue
- **THEN** the system displays an inline validation error and prevents progression to Step 4

#### Scenario: Successful password confirmation
- **WHEN** the user enters matching valid passwords and clicks continue
- **THEN** the system securely caches the credentials in memory and advances to the Profile Details form (Step 4)

### Requirement: Profile Details Customization Form
The system SHALL collect user onboarding preferences on Step 4, including Country, Language, Currency, and a multi-select selection of intended FinWhiz usage goals.

#### Scenario: Multi-select usage goal selection
- **WHEN** the user taps one or more usage goal chips (e.g., Budgeting, Investment Tracking, Expense Analysis)
- **THEN** the system toggles the active state of each selected chip and updates the user's profile preferences array

#### Scenario: Registration completion with full onboarding profile
- **WHEN** the user completes all required profile fields on Step 4 and taps "Complete Registration"
- **THEN** the system submits the full onboarding payload to the backend service and navigates the user to the application home dashboard upon success

### Requirement: UI/UX Aesthetic and Animation Alignment
The system SHALL style all registration forms according to the "Systematic Clarity" design system, using `#f7f9fb` background, `#004ede` primary blue, Hanken Grotesk / Inter typography, and smooth micro-animations on all interactive buttons.

#### Scenario: Button hover and press micro-animation
- **WHEN** the user hovers over or taps any primary action button in the sign-up flow
- **THEN** the button executes a smooth scaling and shadow animation without layout jank
