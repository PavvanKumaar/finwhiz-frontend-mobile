## Why

The existing login page supports email/password authentication but does not provide Google Sign-In, requiring additional frontend work before seamless backend integration. Users expect social login options for convenience, and the login experience should be enhanced to support Google Sign-In while remaining consistent with the existing FinWhiz UI and the stitch_finwhiz_ui_ux_concept design language.

## What Changes

- Preserve the existing email/password login flow and validation.
- Preserve the existing "Don't have an account? Sign Up" navigation.
- Add an official Material Design "Continue with Google" button.
- Integrate Flutter's official google_sign_in package so tapping the button launches the Google account picker.
- After successful Google authentication, retrieve the Google ID token and pass it to AuthService for future backend submission without implementing backend verification.
- Introduce an authentication state model (Initial, Authenticating, Authenticated, Error) instead of simple loading flags.
- Add loading, disabled, cancellation, network failure, and authentication error states.
- Keep authentication logic separated into Presentation, Provider, Repository, and AuthService layers.
- Follow the existing FinWhiz architecture and Systematic Clarity design language.
- Keep the implementation modular so future authentication providers can be added with minimal changes.

## Capabilities

### New Capabilities

- `google-signin-ui`: Frontend Google Sign-In flow with Google account picker and backend-ready ID token submission.
- `login-ui-enhancement`: Improved authentication states, loading, validation, animations, accessibility, and responsive layout.
- `user-auth`: Extend the existing login page to support both Email/Password and Google Sign-In without changing backend authentication contracts.

### Modified Capabilities

(No existing spec files to modify)

## Impact

- Update the existing login screen.
- Add Google Sign-In integration using Flutter's official google_sign_in package.
- Extend the authentication provider with Google authentication states.
- No backend API or database changes.
