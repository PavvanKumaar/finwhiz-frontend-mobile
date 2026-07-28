## Why

The current login screen is a bare-bones prototype with hardcoded navigation, no form validation, no loading states, and no authentication integration. It lacks the visual polish of the Systematic Clarity design language, has no structured authentication lifecycle management, and cannot support real backend integration. It needs to be rebuilt as a production-quality login experience with proper UI, state management, service abstraction, and secure token handling — all while remaining focused exclusively on the frontend login flow.

## What Changes

- Redesign the login screen using the Systematic Clarity design tokens (Blue-600 primary, Inter typography, 4px spacing grid, rounded shapes) while preserving FinWhiz branding
- Introduce a frontend authentication state model (`Initial`, `Authenticating`, `Authenticated`, `Error`) to manage the login lifecycle instead of simple loading flags
- Structure the authentication feature using the project's layered architecture: Presentation → Provider → Authentication Service → API Layer
- Prepare the frontend for seamless backend integration through an abstract authentication API interface with stub/mock implementation for local development
- Add secure token storage preparation after successful authentication using `flutter_secure_storage`
- Support both Email/Password login and Google Sign-In using a backend-agnostic authentication flow
- Introduce reusable authentication widgets: animated buttons, animated input fields with validation, loading overlay, and Google Sign-In button
- Improve loading, validation, offline, and authentication error handling with user-friendly error messages
- Prevent duplicate authentication requests by disabling only the active authentication action (e.g., Sign In button during email login, Google button during Google Sign-In)
- Ensure responsive layouts, accessibility support (semantic labels, minimum touch targets), and smooth micro-interactions following Systematic Clarity principles
- Keep the implementation modular so additional authentication providers (e.g., Apple Sign-In, magic link) can be added in the future with minimal code changes

## Capabilities

### New Capabilities
- `auth-login`: Complete login page with Systematic Clarity design, form validation, Google Sign-In, loading/error states, animations, responsive layout, accessibility, and duplicate-request prevention
- `auth-service`: Abstract authentication service layer with email/password login, Google Sign-In, token storage, error handling, and stub implementation for backend-agnostic development
- `auth-provider`: Authentication state management using Provider pattern with a structured state model (Initial → Authenticating → Authenticated/Error) and per-action loading guards

### Modified Capabilities

None — this is a new capability set with no existing spec-level requirements to modify.

## Impact

- **Code**: `lib/features/auth/login_screen.dart` (full rewrite), new files in `lib/features/auth/widgets/`, `lib/core/services/`, and `lib/shared/models/`
- **Dependencies**: Will need `google_sign_in` and `flutter_secure_storage` packages
- **Router**: `/home` navigation path already exists in `app_router.dart` — no changes needed
- **Theme**: Uses existing `AppColors` and `AppTextStyles` from the Systematic Clarity design system
- **State Management**: Extends existing Provider pattern used throughout the app (`finance_provider.dart`, `theme_provider.dart`, `tracker_provider.dart`)
- **Registration**: `AuthProvider` will be added to the app's `MultiProvider` in `main.dart`
- **Scope**: Login feature only — no signup, OTP, password reset, backend implementation, JWT, database, HTTP interceptors, route guards, or session refresh
