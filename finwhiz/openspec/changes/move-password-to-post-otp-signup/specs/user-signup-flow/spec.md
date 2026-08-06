## MODIFIED Requirements

---

### Requirement: Multi-Step Registration Sequence
The system SHALL provide a structured 5-step user registration workflow consisting of Identity, Verification, Create Password, Security Questions, and Profile Details forms.

#### Scenario: Step progression from Identity to Verification
- **WHEN** the user enters a valid Name and Email on Form 1 and clicks continue
- **THEN** the system stores the inputs and transitions to the email verification step while triggering the OTP verification popup

#### Scenario: Password not collected on Identity step
- **WHEN** the Identity form renders with valid Name and Email
- **THEN** no password field is present on the Identity form

#### Scenario: Backward navigation between form steps
- **WHEN** the user is on Step 2, 3, 4, or 5 and clicks the back button
- **THEN** the system navigates to the previous step without losing previously entered form data

---

### Requirement: Security Password Creation Step
The system SHALL require the user to enter and confirm a secure password on a "Create Password" step that appears after email verification and before the Security Questions step. The step SHALL display the user's verified email address.

#### Scenario: Step order after OTP verification
- **WHEN** the user successfully verifies their email on the Verification step
- **THEN** the wizard advances to the Create Password step (Step 3 of 5), which shows the verified email address and Password + Confirm Password fields

#### Scenario: Password mismatch validation
- **WHEN** the user enters different strings in the password and confirm password fields and attempts to continue
- **THEN** the system displays an inline validation error and prevents progression to the Security Questions step

#### Scenario: Successful password confirmation
- **WHEN** the user enters matching valid passwords and clicks continue
- **THEN** the system securely caches the credentials in memory and advances to the Security Questions form (Step 4 of 5)
