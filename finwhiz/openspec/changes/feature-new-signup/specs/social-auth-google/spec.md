## ADDED Requirements

### Requirement: Google OAuth Sign-Up Integration
The system SHALL provide a "Sign up with Google" action button on the initial sign-up screen to enable social authentication.

#### Scenario: Triggering Google OAuth registration
- **WHEN** the user clicks the "Sign up with Google" button on Step 1 of the sign-up flow
- **THEN** the system initiates the OAuth authentication handshake with Google and displays visual loading feedback

#### Scenario: Successful Google social sign-up
- **WHEN** the OAuth provider returns a valid authentication token and user identity (Name, Email)
- **THEN** the system pre-populates the user's identity data, bypasses manual email OTP verification, and transitions directly to the Profile Details onboarding step

#### Scenario: Google sign-up error or cancellation handling
- **WHEN** the OAuth handshake fails or is cancelled by the user during sign-up
- **THEN** the system returns the user to the initial sign-up form and displays an informative error message without application crash

### Requirement: Visual Alignment with Existing Login Page
The system SHALL style the Google sign-up button with identical spacing, typography, borders, and micro-animations as the existing social login buttons on the login page.

#### Scenario: Rendering Google button styling
- **WHEN** the sign-up page is rendered
- **THEN** the Google button displays a standard 1px `#e0e3e5` border, 8px rounded corners, and a smooth hover/press scale animation consistent with the login screen
