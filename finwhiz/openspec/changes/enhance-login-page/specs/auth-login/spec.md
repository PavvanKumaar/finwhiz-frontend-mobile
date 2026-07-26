## ADDED Requirements

### Requirement: Login screen follows Systematic Clarity design tokens
The login screen SHALL use the Systematic Clarity design tokens for all visual elements, including colors (Blue-600 primary, White surface, #FAF8FF background), typography (Inter font family), spacing (4px base grid), and shapes (12px rounded corners for inputs and buttons).

#### Scenario: Visual consistency with design system
- **WHEN** the user views the login screen
- **THEN** all elements use Systematic Clarity tokens: Blue-600 primary buttons, white input fields with Slate-200 borders, #FAF8FF background, Inter typography, and 12px rounded corners

#### Scenario: FinWhiz branding preserved
- **WHEN** the user views the login screen
- **THEN** the FinWhiz logo and tagline are displayed using the existing brand styling

### Requirement: Login screen displays email and password input fields
The login screen SHALL display an email input field and a password input field with proper labels and hint text using the `AuthTextField` reusable widget.

#### Scenario: Email and password fields are visible
- **WHEN** the user navigates to the login screen
- **THEN** the screen displays an email input field with email keyboard type and a password input field with obscure text

#### Scenario: Input fields have focus animation
- **WHEN** the user focuses on an input field
- **THEN** the field displays a 2px Blue-600 focus ring with offset, matching the Systematic Clarity input component spec

### Requirement: Email field validates input format
The email field SHALL validate that the input matches a valid email format before allowing submission.

#### Scenario: Invalid email format shows error
- **WHEN** the user enters an email that does not match a valid email format and attempts to submit
- **THEN** the email field displays a validation error message below the field

#### Scenario: Empty email shows error
- **WHEN** the user leaves the email field empty and attempts to submit
- **THEN** the email field displays a validation error message

### Requirement: Password field validates minimum length
The password field SHALL validate that the input meets a minimum length requirement before allowing submission.

#### Scenario: Short password shows error
- **WHEN** the user enters a password shorter than the minimum length and attempts to submit
- **THEN** the password field displays a validation error message

#### Scenario: Empty password shows error
- **WHEN** the user leaves the password field empty and attempts to submit
- **THEN** the password field displays a validation error message

### Requirement: Password field has visibility toggle
The password field SHALL include a toggle button that allows the user to show or hide the password text.

#### Scenario: Toggle password visibility
- **WHEN** the user taps the visibility toggle icon on the password field
- **THEN** the password text switches between obscured and visible state

### Requirement: Continue with Google button
The login screen SHALL display a "Continue with Google" button that initiates the Google Sign-In flow, styled with Google branding.

#### Scenario: Google Sign-In button is visible
- **WHEN** the user views the login screen
- **THEN** a "Continue with Google" button with Google logo is displayed below the Sign In button

#### Scenario: Google Sign-In button triggers flow
- **WHEN** the user taps "Continue with Google"
- **THEN** the Google Sign-In flow is initiated

### Requirement: Sign In button displays loading and disabled states
The Sign In button SHALL display a loading indicator and become disabled while email/password authentication is in progress.

#### Scenario: Loading state during email authentication
- **WHEN** the user taps Sign In and email authentication is in progress
- **THEN** the Sign In button shows a loading indicator and is disabled

#### Scenario: Button re-enabled after failure
- **WHEN** email authentication fails
- **THEN** the Sign In button returns to its enabled, non-loading state

### Requirement: Per-action duplicate request prevention
The login screen SHALL disable only the active authentication action while keeping the other action available.

#### Scenario: Sign In disabled during email auth, Google button remains enabled
- **WHEN** email authentication is in progress
- **THEN** the Sign In button is disabled but the Google Sign-In button remains enabled

#### Scenario: Google button disabled during Google auth, Sign In remains enabled
- **WHEN** Google Sign-In is in progress
- **THEN** the Google Sign-In button is disabled but the Sign In button remains enabled

### Requirement: Loading overlay during authentication
The login screen SHALL display a semi-transparent loading overlay with a centered spinner during the Authenticating state, blocking further user interaction with the form.

#### Scenario: Loading overlay appears during authentication
- **WHEN** the authentication state is Authenticating
- **THEN** a semi-transparent overlay with a spinner is displayed over the form

#### Scenario: Loading overlay disappears after authentication
- **WHEN** authentication completes (success, failure, or cancellation)
- **THEN** the loading overlay is removed

### Requirement: Error states for authentication failures
The login screen SHALL display appropriate, user-friendly error messages for invalid credentials, network failures, authentication failures, and Google Sign-In cancellation.

#### Scenario: Invalid credentials error
- **WHEN** the user submits invalid email/password credentials
- **THEN** a user-friendly error message indicating invalid credentials is displayed

#### Scenario: Network failure error
- **WHEN** a network failure occurs during authentication
- **THEN** a user-friendly error message indicating network failure is displayed

#### Scenario: Authentication failure error
- **WHEN** an authentication failure occurs
- **THEN** a user-friendly error message is displayed

#### Scenario: Google Sign-In cancellation
- **WHEN** the user cancels the Google Sign-In flow
- **THEN** the login screen returns to its initial state without an error message

### Requirement: Successful login navigates to Dashboard
Upon successful authentication, the login screen SHALL navigate the user to the Dashboard (home screen).

#### Scenario: Navigate to Dashboard after login
- **WHEN** authentication succeeds with valid credentials
- **THEN** the user is navigated to the Dashboard (/home route)

### Requirement: Smooth animations and micro-interactions
All interactive components SHALL have smooth animations following Systematic Clarity principles.

#### Scenario: Button press animation
- **WHEN** the user taps any button on the login screen
- **THEN** the button displays a smooth scale press/release animation

#### Scenario: Field focus animation
- **WHEN** the user focuses on an input field
- **THEN** the field border transitions smoothly to the Blue-600 focus ring

#### Scenario: Error shake animation
- **WHEN** an error message appears
- **THEN** the error display animates in with a subtle shake or slide effect

#### Scenario: Page transition animation
- **WHEN** the login screen transitions to the Dashboard
- **THEN** the transition uses a smooth animated transition

#### Scenario: Logo entrance animation
- **WHEN** the login screen appears
- **THEN** the FinWhiz logo animates in with a subtle entrance effect

### Requirement: Responsive layout across Android screen sizes
The login screen layout SHALL be responsive and display correctly across different Android screen sizes.

#### Scenario: Layout adapts to small screens
- **WHEN** the login screen is displayed on a small Android screen (e.g., 4.7 inch)
- **THEN** all elements are visible and properly spaced without overflow

#### Scenario: Layout adapts to large screens
- **WHEN** the login screen is displayed on a large Android screen (e.g., 6.7 inch)
- **THEN** the content is centered and properly constrained with appropriate max width

### Requirement: Accessibility support
The login screen SHALL support accessibility features including semantic labels, minimum touch targets, and sufficient color contrast.

#### Scenario: Semantic labels on interactive elements
- **WHEN** a screen reader is active
- **THEN** all interactive elements (buttons, input fields, toggle) have descriptive semantic labels

#### Scenario: Minimum touch target size
- **WHEN** the user interacts with any button or toggle
- **THEN** the touch target is at least 44x44px

#### Scenario: Sufficient color contrast
- **WHEN** the user views any text on the login screen
- **THEN** the text meets WCAG AA contrast ratio requirements against its background
