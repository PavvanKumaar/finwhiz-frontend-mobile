## Context

The FinWhiz mobile application currently supports email/password authentication through a login page that follows the existing UI/UX design language. The authentication flow is structured with Presentation, Provider, Repository, and AuthService layers. The login page includes form validation, loading states, and navigation to signup.

The backend authentication APIs are not yet implemented, so the frontend currently uses mock authentication. The Google Sign-In integration will follow the same pattern - the frontend will obtain a Google ID token and pass it to AuthService for future backend submission.

## Goals / Non-Goals

**Goals:**
- Add Google Sign-In capability to the existing login page
- Maintain consistency with the FinWhiz design language and architecture
- Create modular authentication state management that can support future providers
- Provide clear user feedback for all authentication states (loading, success, error, cancellation)
- Keep the implementation backend-ready without implementing backend verification

**Non-Goals:**
- Backend authentication API implementation
- Google token verification on the client side
- JWT/session management
- Signup page modifications
- Password reset functionality
- Session refresh mechanisms
- Route guards or protected routes

## Decisions

### 1. Authentication State Model

**Decision**: Use a sealed class `AuthState` with states: `Initial`, `Authenticating`, `Authenticated`, `Error`

**Rationale**: 
- Replaces simple boolean `isLoading` flags with a more expressive model
- Each state can carry specific data (e.g., `Error` carries error message)
- Makes it easier to add new states later (e.g., `PasswordResetting`)
- Follows Flutter best practices for state management

**Alternatives Considered**:
- Using enum with separate data class: More verbose, harder to extend
- Using separate boolean flags: Less expressive, harder to manage multiple concurrent states

### 2. Google Sign-In Package

**Decision**: Use Flutter's official `google_sign_in` package

**Rationale**:
- Official Flutter package with good maintenance
- Provides cross-platform support (iOS, Android, Web)
- Handles Google account picker and token retrieval
- Well-documented and widely used

**Alternatives Considered**:
- `sign_in_with_apple`: Only for Apple Sign-In, not relevant here
- Custom OAuth implementation: More work, less reliable, harder to maintain

### 3. Button Design

**Decision**: Use Material Design "Continue with Google" button with official Google branding

**Rationale**:
- Follows Google's branding guidelines
- Consistent with user expectations for Google Sign-In
- Material Design fits the existing FinWhiz design language

**Alternatives Considered**:
- Custom styled button: Would require custom assets and branding approval
- Third-party widget: Additional dependency, less control

### 4. Error Handling Strategy

**Decision**: Map Google Sign-In errors to user-friendly messages

**Rationale**:
- Google Sign-In can fail for various reasons (network, cancellation, revoked access)
- Users need clear feedback about what went wrong
- Error messages should be actionable when possible

**Error Mapping**:
- `network_error` → "Network error. Please check your connection."
- `sign_in_canceled` → "Sign-in was canceled."
- `sign_in_failed` → "Sign-in failed. Please try again."
- `sign_in_required` → "Please sign in to continue."
- `invalid_server_auth_code` → "Authentication error. Please try again."
- Default → "An error occurred. Please try again."

### 5. Architecture Layers

**Decision**: Maintain existing layered architecture

**Rationale**:
- Presentation layer: Login page UI and user interactions
- Provider layer: AuthProvider manages authentication state
- Repository layer: AuthRepository handles data access
- Service layer: AuthService handles authentication logic

This separation allows:
- Easy testing of each layer
- Clear separation of concerns
- Future extension without modifying existing layers

## Risks / Trade-offs

### Risk: Google Sign-In Configuration Complexity

**Risk**: Each platform (iOS, Android, Web) requires specific configuration (OAuth client IDs, SHA-1 certificates, etc.)

**Mitigation**: 
- Document configuration steps in README
- Provide setup scripts or configuration templates
- Test on all target platforms before release

### Risk: Token Expiration and Refresh

**Risk**: Google ID tokens expire after 1 hour, requiring refresh

**Mitigation**:
- Since backend verification is out of scope, frontend will simply obtain new tokens when needed
- Document that backend will need to handle token refresh
- Keep token handling simple for now

### Risk: User Cancellation

**Risk**: Users may cancel Google Sign-In flow

**Mitigation**:
- Handle `sign_in_canceled` error gracefully
- Return to login page with appropriate message
- Don't show error for normal cancellation

### Trade-off: Mock vs Real Authentication

**Trade-off**: Using mock authentication instead of real backend

**Rationale**: Backend APIs are not implemented yet, so frontend uses mocks. This allows frontend development to proceed independently but means some features (like token refresh) cannot be fully tested.

## Migration Plan

Since this is a frontend-only change with no backend modifications, there is no migration plan needed. The feature will be available immediately after deployment.

## Open Questions

1. Should we add analytics tracking for Google Sign-In attempts and failures?
2. Do we need to support multiple Google accounts on a single device?
3. Should we store the Google account email for display on subsequent logins?
4. What is the expected timeline for backend authentication API implementation?
