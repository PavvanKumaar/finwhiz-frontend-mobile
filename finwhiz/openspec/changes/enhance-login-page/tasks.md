## 1. Dependencies & Setup

- [ ] 1.1 Add `google_sign_in` and `flutter_secure_storage` dependencies to `pubspec.yaml`
- [ ] 1.2 Create `lib/shared/models/auth_result.dart` with `AuthResult` sealed class, `AuthErrorType` enum, and `AuthState` / `LoginMethod` enums

## 2. Abstract Authentication API

- [ ] 2.1 Create `lib/core/api/auth_api.dart` with abstract `AuthApi` interface defining `loginWithEmail` and `loginWithGoogle` methods
- [ ] 2.2 Create `lib/core/api/stub_auth_api.dart` implementing `AuthApi` with simulated delays and mock responses for local development

## 3. Auth Service Layer

- [ ] 3.1 Create `lib/core/services/auth_service.dart` with `AuthService` class depending on abstract `AuthApi`
- [ ] 3.2 Implement `loginWithEmail(String email, String password)` method returning `AuthResult`
- [ ] 3.3 Implement `loginWithGoogle()` method returning `AuthResult`
- [ ] 3.4 Implement `storeToken(String token)` and `getToken()` methods using `flutter_secure_storage`
- [ ] 3.5 Implement `clearToken()` method for logout

## 4. Auth State Management

- [ ] 4.1 Create `lib/core/providers/auth_provider.dart` extending `ChangeNotifier`
- [ ] 4.2 Implement `AuthState` state transitions: `Initial` → `Authenticating` → `Authenticated` / `Error`
- [ ] 4.3 Implement per-action loading guard using `LoginMethod?` to track which action is in progress
- [ ] 4.4 Implement `loginWithEmail` method that delegates to `AuthService`, sets `Authenticating(loginMethod: LoginMethod.email)`, and updates state on result
- [ ] 4.5 Implement `loginWithGoogle` method that delegates to `AuthService`, sets `Authenticating(loginMethod: LoginMethod.google)`, and updates state on result (returns to `Initial` on cancellation)
- [ ] 4.6 Implement `logout` method that clears token and resets state to `Initial`
- [ ] 4.7 Implement `clearError` method that resets `Error` state back to `Initial`
- [ ] 4.8 Register `AuthProvider` in the app's `MultiProvider` tree in `main.dart`

## 5. Login UI Widgets

- [ ] 5.1 Create `lib/features/auth/widgets/auth_text_field.dart` — reusable animated text field with validation, focus animation, and Systematic Clarity styling (white surface, 1px Slate-200 border, 2px Blue-600 focus ring)
- [ ] 5.2 Create `lib/features/auth/widgets/animated_auth_button.dart` — animated primary button with loading indicator, scale-on-press animation, and disabled state styling
- [ ] 5.3 Create `lib/features/auth/widgets/google_sign_in_button.dart` — Google-branded Sign-In button with Google logo, "Continue with Google" text, and disabled state during Google auth
- [ ] 5.4 Create `lib/features/auth/widgets/auth_loading_overlay.dart` — semi-transparent loading overlay with centered spinner, blocks interaction during authentication
- [ ] 5.5 Create `lib/features/auth/widgets/auth_error_display.dart` — animated error banner with Systematic Clarity error styling (Red-50 background, Red-600 text) and dismiss action

## 6. Login Screen Rewrite

- [ ] 6.1 Rewrite `lib/features/auth/login_screen.dart` with `Form`, `TextFormField` for email/password using `AuthTextField` widget
- [ ] 6.2 Apply Systematic Clarity design tokens: background `#FAF8FF`, input fields white with Slate-200 border, primary Blue-600 buttons, Inter typography
- [ ] 6.3 Add email validation (format, required) and password validation (min length, required) with inline error messages
- [ ] 6.4 Add password visibility toggle (show/hide) on password field
- [ ] 6.5 Add "Continue with Google" button using `GoogleSignInButton` widget
- [ ] 6.6 Wire login screen to `AuthProvider` for state-driven UI updates (form → loading overlay → error → success)
- [ ] 6.7 Add `AuthErrorDisplay` widget for all error types with user-friendly messages
- [ ] 6.8 Implement per-action disabling: Sign In button disabled only during email auth, Google button disabled only during Google auth
- [ ] 6.9 Add `AuthLoadingOverlay` during `Authenticating` state
- [ ] 6.10 Add smooth animations using `flutter_animate`: button press scale, field focus glow, error shake, page transition, logo entrance
- [ ] 6.11 Make layout responsive with `LayoutBuilder` and `ConstrainedBox` for different screen sizes
- [ ] 6.12 Add accessibility: semantic labels on all interactive elements, minimum 44x44px touch targets, sufficient color contrast ratios
- [ ] 6.13 Navigate to Dashboard (`/home`) on `Authenticated` state

## 7. Integration & Polish

- [ ] 7.1 Verify Google Sign-In works on Android (SHA-1 fingerprint, google-services.json)
- [ ] 7.2 Test all error scenarios display correct user-friendly messages
- [ ] 7.3 Test responsive layout on small (4.7") and large (6.7") Android screens
- [ ] 7.4 Verify animations are smooth and don't block user interaction
- [ ] 7.5 Verify accessibility: screen reader labels, touch target sizes, color contrast
- [ ] 7.6 Verify per-action disabling prevents duplicate requests while keeping the other action available
