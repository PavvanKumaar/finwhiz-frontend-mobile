## ADDED Requirements

### Requirement: Abstract authentication API interface
The AuthService SHALL depend on an abstract `AuthApi` interface rather than concrete implementations, enabling backend-agnostic development and easy integration swapping.

#### Scenario: AuthApi interface is defined
- **WHEN** the auth service layer is implemented
- **THEN** an abstract `AuthApi` interface exists with `loginWithEmail` and `loginWithGoogle` method signatures

#### Scenario: Stub implementation available
- **WHEN** no backend is configured
- **THEN** a `StubAuthApi` implementation provides simulated responses with configurable delays for local development

### Requirement: Email/password login service method
The AuthService SHALL provide a method to authenticate users with email and password, returning an `AuthResult` indicating success, failure, or cancellation.

#### Scenario: Successful email login
- **WHEN** the AuthService is called with valid email and password
- **THEN** it returns a success result with user data

#### Scenario: Failed email login
- **WHEN** the AuthService is called with invalid credentials
- **THEN** it returns a failure result with an error type of `invalidCredentials`

#### Scenario: Network error during login
- **WHEN** a network error occurs during email login
- **THEN** it returns a failure result with an error type of `networkError`

### Requirement: Google Sign-In service method
The AuthService SHALL provide a method to initiate Google Sign-In, returning an `AuthResult` indicating success, failure, or cancellation.

#### Scenario: Successful Google Sign-In
- **WHEN** the user completes Google Sign-In successfully
- **THEN** it returns a success result with user data

#### Scenario: Google Sign-In cancellation
- **WHEN** the user cancels the Google Sign-In flow
- **THEN** it returns a cancellation result (not an error)

#### Scenario: Google Sign-In failure
- **WHEN** Google Sign-In fails due to an error
- **THEN** it returns a failure result with an appropriate error type

### Requirement: Secure token storage
The AuthService SHALL provide methods to securely store and retrieve authentication tokens using `flutter_secure_storage`.

#### Scenario: Store auth token after successful authentication
- **WHEN** authentication succeeds
- **THEN** the auth token is stored securely using platform-native secure storage

#### Scenario: Retrieve stored token
- **WHEN** the app starts and a token exists
- **THEN** the AuthService can retrieve the stored token

#### Scenario: Clear token on logout
- **WHEN** the user logs out
- **THEN** the stored token is cleared from secure storage

### Requirement: Error type enumeration
The AuthService SHALL define an error type enum covering invalid credentials, network errors, authentication failures, configuration errors, and unknown errors.

#### Scenario: Error types are defined
- **WHEN** an auth operation fails
- **THEN** the error result includes one of the defined error types: `invalidCredentials`, `networkError`, `authFailure`, `configurationError`, `unknown`

#### Scenario: User-friendly error messages
- **WHEN** an auth operation fails
- **THEN** the error result includes a human-readable message suitable for display in the UI

### Requirement: Backend-agnostic authentication flow
The AuthService SHALL operate independently of the transport layer (HTTP, gRPC, etc.) by depending only on the abstract `AuthApi` interface.

#### Scenario: Swapping API implementation
- **WHEN** a new `RemoteAuthApi` implementation is created for a real backend
- **THEN** AuthService and AuthProvider require no code changes — only the API registration in the dependency graph changes
