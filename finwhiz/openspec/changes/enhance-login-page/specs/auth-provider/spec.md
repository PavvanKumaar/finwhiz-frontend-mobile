## ADDED Requirements

### Requirement: AuthProvider manages authentication state
The AuthProvider SHALL extend ChangeNotifier and manage the current authentication state using a structured state model: `Initial`, `Authenticating`, `Authenticated`, `Error`.

#### Scenario: Initial state on creation
- **WHEN** the AuthProvider is created
- **THEN** the state is `Initial` with no error and no loading

#### Scenario: State transitions to Authenticating on login attempt
- **WHEN** the user attempts to log in (email or Google)
- **THEN** the state transitions to `Authenticating` with the active `LoginMethod` recorded

#### Scenario: State transitions to Authenticated on success
- **WHEN** authentication succeeds
- **THEN** the state transitions to `Authenticated`

#### Scenario: State transitions to Error on failure
- **WHEN** authentication fails
- **THEN** the state transitions to `Error` with an error message and error type

#### Scenario: State returns to Initial on Google Sign-In cancellation
- **WHEN** the user cancels Google Sign-In
- **THEN** the state returns to `Initial` without an error

### Requirement: Per-action loading guards
The AuthProvider SHALL track which specific authentication action is in progress using a `LoginMethod?` field, enabling per-action disabling in the UI.

#### Scenario: Email login in progress
- **WHEN** `loginWithEmail` is called
- **THEN** the active method is set to `LoginMethod.email` while the Sign In button is loading

#### Scenario: Google login in progress
- **WHEN** `loginWithGoogle` is called
- **THEN** the active method is set to `LoginMethod.google` while the Google button is loading

#### Scenario: Only active action is disabled
- **WHEN** email authentication is in progress
- **THEN** only the Sign In button is disabled; the Google Sign-In button remains enabled

### Requirement: AuthProvider exposes login methods
The AuthProvider SHALL expose `loginWithEmail` and `loginWithGoogle` methods that delegate to AuthService and update state accordingly.

#### Scenario: loginWithEmail updates state
- **WHEN** loginWithEmail is called with email and password
- **THEN** the provider sets state to `Authenticating(loginMethod: LoginMethod.email)`, calls AuthService, and updates state to `Authenticated` or `Error`

#### Scenario: loginWithGoogle updates state
- **WHEN** loginWithGoogle is called
- **THEN** the provider sets state to `Authenticating(loginMethod: LoginMethod.google)`, calls AuthService, and updates state to `Authenticated`, `Error`, or `Initial` (if cancelled)

### Requirement: AuthProvider exposes logout method
The AuthProvider SHALL expose a `logout` method that clears the stored token and resets state to `Initial`.

#### Scenario: Logout resets state
- **WHEN** the user logs out
- **THEN** the token is cleared and state returns to `Initial`

### Requirement: AuthProvider exposes clearError method
The AuthProvider SHALL expose a `clearError` method that resets the error state back to `Initial`.

#### Scenario: Clear error
- **WHEN** clearError is called after an error
- **THEN** the state returns to `Initial` with no error message

### Requirement: AuthProvider is registered in app provider tree
The AuthProvider SHALL be registered in the app's `MultiProvider` in `main.dart` so it is accessible throughout the widget tree.

#### Scenario: Provider is available
- **WHEN** the app starts
- **THEN** `AuthProvider` is accessible via `Provider.of<AuthProvider>(context)` or `context.watch<AuthProvider>()` from any screen
