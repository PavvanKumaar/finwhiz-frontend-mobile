## ADDED Requirements

### Requirement: Password Creation After OTP Verification
The system SHALL present a "Create Password" step immediately after email verification, displaying the user's verified email address and requiring Password and Confirm Password fields before proceeding. The password SHALL NOT be collected in the Identity step.

#### Scenario: Password step shows verified email
- **WHEN** the user successfully verifies their email via OTP on the Verification step
- **THEN** the wizard advances to the Create Password step which displays the verified email address (read-only) alongside Password and Confirm Password fields

#### Scenario: Password mismatch validation
- **WHEN** the user enters different strings in the Password and Confirm Password fields and attempts to continue
- **THEN** the system displays an inline validation error and prevents progression to the next step

#### Scenario: Password minimum length validation
- **WHEN** the user enters a password shorter than the minimum required length and attempts to continue
- **THEN** the system displays an inline validation error and prevents progression

#### Scenario: Password submitted after verification
- **WHEN** the user enters matching valid passwords and clicks continue
- **THEN** the system stores the password in the signup provider state and submits it to the backend password-set operation after email verification

#### Scenario: Password set operation loading state
- **WHEN** the password-set request is in flight
- **THEN** only the submit button shows a spinner and is disabled; the password fields remain interactive per the scoped-loading policy
