## Context

The FinWhiz Flutter app currently has a minimal login screen (`lib/features/auth/login_screen.dart`) that is purely a UI prototype with hardcoded navigation to `/home`. There is no form validation, no loading states, no authentication service, and no Google Sign-In integration. The app uses Provider for state management and GoRouter for navigation.

The goal is to transform this into a production-quality login experience with proper form handling, authentication flows, error management, animations, and secure token storage — all structured for seamless future backend integration and following the Systematic Clarity design language.

## Goals / Non-Goals

**Goals:**
- Production-quality login UI matching the Systematic Clarity design tokens
- Form validation with proper error feedback
- Google Sign-In integration with proper state management
- Authentication state model (Initial → Authenticating → Authenticated/Error) replacing simple loading flags
- Loading/disabled states during authentication with per-action guards to prevent duplicate requests
- Error handling for all failure modes with user-friendly messages
- Smooth animations and micro-interactions on all interactive components
- Responsive layout for Android screen sizes with accessibility support
- Abstract authentication API with stub implementation for backend-agnostic development
- Secure token storage preparation after successful authentication
- Modular architecture allowing future authentication providers with minimal changes

**Non-Goals:**
- Backend API implementation (frontend is prepared for it via abstract interface, but not built)
- iOS-specific Sign-In with Apple
- Biometric authentication
- Password reset flow (separate feature)
- Registration / signup flow (separate feature)
- OTP verification (separate feature)
- JWT generation or token refresh logic
- HTTP interceptor implementation
- Route guards or session management
- Database logic

## Decisions

### 1. Authentication State Model
**Decision**: Use a structured enum `AuthState` with states: `Initial`, `Authenticating`, `Authenticated`, `Error`.
**Why**: Replaces simple boolean loading flags with a state machine that makes lifecycle transitions explicit. The UI can pattern-match on the current state to render the appropriate view (idle form, loading overlay, error banner, success navigation). Adding `Authenticating` (not just `loading`) makes it clear that an auth operation is in flight.
**Alternatives considered**: Simple `isLoading` boolean + nullable error (loses state clarity), Bloc (more boilerplate, different paradigm).

### 2. Per-Action Loading Guards
**Decision**: Track which specific action is authenticating (`loginMethod: LoginMethod?`) rather than a single `isLoading` flag. Disable only the active button (e.g., Sign In during email login, Google button during Google Sign-In).
**Why**: Prevents duplicate requests while keeping the other action available. Users can cancel one flow and try the other. More polished UX than blanket-disabling all controls.
**Alternatives considered**: Single `isLoading` flag (disables both buttons, less responsive), mutex lock (unnecessary complexity for two actions).

### 3. Use Provider for auth state management
**Decision**: Use the existing Provider pattern for AuthProvider.
**Why**: The app already uses Provider (`finance_provider.dart`, `theme_provider.dart`, `tracker_provider.dart`). Staying consistent avoids introducing a new dependency and matches team familiarity.
**Alternatives considered**: Riverpod (more modern but introduces a new pattern), Bloc (more boilerplate, different paradigm).

### 4. Abstract Authentication API with Stub
**Decision**: Define an abstract `AuthApi` interface that AuthService depends on, with a `StubAuthApi` implementation for local development. When a real backend is available, implement a `RemoteAuthApi` without changing AuthService or AuthProvider.
**Why**: Decouples the service layer from the transport layer. Enables full UI/flow testing without a backend. Makes backend integration a single-file swap rather than a cross-cutting refactor.
**Alternatives considered**: Hardcoded mock inside AuthService (tight coupling), HTTP client directly in AuthService (no abstraction boundary).

### 5. Use `google_sign_in` package
**Decision**: Use the official `google_sign_in` package for Google Sign-In.
**Why**: It's the official Google package, well-maintained, and handles the native platform integration for Android. The app already targets Android.
**Alternatives considered**: `sign_in_with_google` (wrapper, adds unnecessary abstraction), manual OAuth flow (more complex, less secure).

### 6. Use `flutter_secure_storage` for token storage
**Decision**: Use `flutter_secure_storage` for storing authentication tokens.
**Why**: Provides platform-native secure storage (Android Keystore). More secure than SharedPreferences for sensitive tokens. Token storage is prepared but the actual backend token flow is out of scope.
**Alternatives considered**: SharedPreferences (not secure for tokens), Hive (adds overhead for simple key-value secure storage).

### 7. Service layer pattern with Result type
**Decision**: AuthService returns `AuthResult` (a sealed class / union type) with success, failure, or cancellation variants.
**Why**: Provides type-safe error handling without exceptions. The provider can pattern-match on the result to update state appropriately. This is a clean separation between service logic and state management.
**Alternatives considered**: Throwing exceptions (less explicit, harder to handle in UI), returning nullable values (loses error context).

### 8. Form validation using GlobalKey<FormState>
**Decision**: Use Flutter's built-in form validation with `TextFormField` and `Form` widget.
**Why**: Standard Flutter pattern, built-in support for validation messages, and integrates naturally with the form's validate method.
**Alternatives considered**: Manual validation (more code, no built-in error display), third-party form library (unnecessary for this complexity).

### 9. Animations using flutter_animate package
**Decision**: Use the existing `flutter_animate` package for login screen animations.
**Why**: Already a project dependency. Provides declarative animation API that's easy to chain and apply to widgets.
**Alternatives considered**: Manual AnimationController (more boilerplate), implicit animations only (less control).

### 10. Responsive layout using LayoutBuilder + ConstrainedBox
**Decision**: Use `LayoutBuilder` to detect screen size and `ConstrainedBox` to cap content width.
**Why**: Simple, no additional dependencies. Works well for a centered form layout that needs max-width constraints on larger screens.
**Alternatives considered**: MediaQuery-based approach (less flexible for layout decisions), third-party responsive packages (unnecessary weight).

## Systematic Clarity Design Tokens

The login screen will use these tokens from the existing design system:

**Colors** (from `AppColors` and `stitch_finwhiz_ui_ux_concept/systematic_clarity/DESIGN.md`):
- Primary: `#2563EB` (Blue-600) — buttons, focus rings, links
- Primary Dark: `#004AC6` (Blue-800) — hover states
- Surface: `#FFFFFF` — card backgrounds, input fields
- Background: `#FAF8FF` — scaffold background
- Text: `#020817` (Slate-900) — headings, primary text
- Text Muted: `#64748B` (Slate-500) — hints, secondary text
- Border: `#E2E8F0` (Slate-200) — input borders, dividers
- Error: `#DC2626` — validation errors, error messages
- Error Container: `#FFEBEE` — error banner background

**Typography** (from `AppTextStyles`, Inter font family):
- Headline: 28px / w800 — screen title "FinWhiz"
- Subtitle: 16px / w700 — tagline text
- Body: 14px / w500 — input labels, helper text
- Caption: 12px / w600 — error messages, hints

**Spacing** (4px base grid):
- Input field vertical gap: 16px (md)
- Button to field gap: 24px (lg)
- Screen horizontal margin: 16px (mobile) / 40px (desktop)
- Input field internal padding: 16px horizontal, 14px vertical

**Shapes** (rounded corners):
- Input fields: 12px (md)
- Buttons: 12px (md)
- Error banners: 8px (default)
- Google Sign-In button: 12px (md)

**Components**:
- Primary button: Blue-600 background, white text, 16px vertical padding
- Input fields: White surface, 1px Slate-200 border, 2px Blue-600 focus ring with offset
- Error display: Red-50 background, Red-600 text, Red-200 border, 8px radius

## Architecture Layers

```
┌─────────────────────────────────────────────────┐
│                PRESENTATION                      │
│  login_screen.dart + widgets/                    │
│  (Form, TextFields, Buttons, Animations)         │
└────────────────────┬────────────────────────────┘
                     │ reads state, calls methods
┌────────────────────▼────────────────────────────┐
│              PROVIDER / VIEWMODEL                │
│  auth_provider.dart                              │
│  (AuthState enum, loginWithEmail, loginWithGoogle│
│   logout, clearError, per-action loading guards) │
└────────────────────┬────────────────────────────┘
                     │ delegates to
┌────────────────────▼────────────────────────────┐
│           AUTHENTICATION SERVICE                 │
│  auth_service.dart                               │
│  (loginWithEmail, loginWithGoogle, storeToken,   │
│   getToken, clearToken — returns AuthResult)     │
└────────────────────┬────────────────────────────┘
                     │ depends on
┌────────────────────▼────────────────────────────┐
│              API LAYER (abstract)                │
│  auth_api.dart (interface)                       │
│  stub_auth_api.dart (local mock for dev)         │
│  remote_auth_api.dart (future backend)           │
└─────────────────────────────────────────────────┘
```

**Data flow for email login:**
1. User fills form, taps Sign In
2. Presentation validates form via `GlobalKey<FormState>`
3. Presentation calls `authProvider.loginWithEmail(email, password)`
4. Provider sets state to `Authenticating(loginMethod: LoginMethod.email)`, disables Sign In button
5. Provider calls `authService.loginWithEmail(email, password)`
6. Service calls `authApi.loginWithEmail(email, password)` (abstract → stub or remote)
7. Service receives `AuthResult`, stores token on success
8. Provider updates state to `Authenticated` or `Error`
9. Presentation navigates to Dashboard or shows error message

**Data flow for Google Sign-In:**
1. User taps "Continue with Google"
2. Provider sets state to `Authenticating(loginMethod: LoginMethod.google)`, disables Google button
3. Provider calls `authService.loginWithGoogle()`
4. Service invokes `google_sign_in` package, then calls `authApi.loginWithGoogle(idToken)`
5. On success, service stores token; on cancellation, returns `AuthResult.cancelled`
6. Provider updates state accordingly
7. Presentation navigates or returns to idle (for cancellation)

## Authentication State Model

```dart
enum AuthState { initial, authenticating, authenticated, error }

enum LoginMethod { email, google }
```

**State transitions:**
```
                    loginWithEmail / loginWithGoogle
    Initial ──────────────────────────────────────▶ Authenticating
       ▲                                                   │
       │                              ┌────────────────────┤
       │                              │                    │
       │              AuthResult.cancelled        AuthResult.success
       │                              │                    │
       │                              ▼                    ▼
       └────────────────────── Initial            Authenticated
                                                      │
                              AuthResult.failure        │
       ┌────────────────────────────────────────────────┘
       │
       ▼
     Error ──── clearError() ────▶ Initial
```

## File Structure

```
lib/
├── core/
│   ├── providers/
│   │   └── auth_provider.dart              # NEW: Auth state management
│   ├── services/
│   │   └── auth_service.dart               # NEW: Auth service with login, token storage
│   └── api/
│       ├── auth_api.dart                   # NEW: Abstract auth API interface
│       └── stub_auth_api.dart              # NEW: Stub/mock implementation
├── features/
│   └── auth/
│       ├── login_screen.dart               # REWRITE: Full login UI
│       └── widgets/                        # NEW: Login-specific widgets
│           ├── auth_text_field.dart         # Animated input with validation
│           ├── animated_auth_button.dart     # Animated primary button
│           ├── google_sign_in_button.dart    # Google Sign-In button
│           ├── auth_loading_overlay.dart     # Full-screen loading overlay
│           └── auth_error_display.dart       # Error message display
└── shared/
    └── models/
        └── auth_result.dart                # NEW: Auth result type + error types
```

## Risks / Trade-offs

- **[Risk] Google Sign-In requires proper SHA-1 fingerprint setup** → Mitigation: Document the required Android setup steps. The service layer will gracefully handle configuration errors.
- **[Risk] Token storage security depends on platform** → Mitigation: flutter_secure_storage uses Android Keystore by default. Production should also implement token expiry and refresh (out of scope).
- **[Risk] No actual backend to test against** → Mitigation: Abstract AuthApi interface with StubAuthApi allows full UI and flow testing without a backend. Backend integration is a single new file.
- **[Trade-off] Provider over Riverpod** → We accept slightly less type safety in exchange for zero new dependencies and team consistency.
- **[Trade-off] Result type over exceptions** → More explicit error handling but requires matching on all variants at call sites.
- **[Trade-off] Per-action guards over global loading** → Slightly more state complexity in exchange for a significantly better UX (users can try the other auth method while one is in progress).
