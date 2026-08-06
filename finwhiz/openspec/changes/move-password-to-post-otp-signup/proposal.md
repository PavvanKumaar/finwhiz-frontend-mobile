## Why

The signup wizard currently collects the password on Step 1 (Identity) alongside Full Name and Email, before the email is verified. We want to remove the password from the first step and ask for it only after the OTP is verified: Step 1 becomes just Full Name + Email, and a new step after verification displays the user's verified email and asks for Password + Confirm Password. This reduces upfront friction and avoids holding a password before the email is confirmed.

The backend currently requires `password` at `POST /auth/register` (the same call that dispatches the OTP), which makes "password after verification" impossible as-is. The backend constraint is now lifted: the backend will be adjusted so registration can proceed without a password and the password can be set after verification.

## What Changes

- **Frontend signup wizard** — remove the password field from the Identity step; add a new post-OTP "Create Password" step that displays the verified email (read-only) and collects Password + Confirm Password with inline mismatch validation. Registration becomes a 5-step sequence: Identity → Verification → Create Password → Security Questions → Profile Details.
- **`SignupProvider`** — no longer stores a password at the OTP-send time; captures it from the new password step; `sendOtp()` submits email + full name only; `verifyOtp()` no longer passes a password; a new password-set operation submits the chosen password to the backend after verification.
- **`signup_api.dart`** — `OtpRequest.password` is no longer sent to `/auth/register`; `verifyOtp` consumes the session issued by the backend's verification response; a new set-password call is added.
- **Backend (finwhiz_backend, dev)** — `POST /auth/register` makes `password` optional; `POST /auth/verify-otp` accepts an optional password and issues a session (tokens) so the client is authenticated after verification; a new authenticated password-set endpoint is added for the post-verification step.
- **Tests** — update signup flow tests to the new step order and password timing.

## Capabilities

### New Capabilities
- `signup-password-setup`: The post-OTP password creation step — shows the verified email, collects Password + Confirm Password, validates mismatch and minimum length, persists the password in provider state, and submits it to the backend after verification.

### Modified Capabilities
- `user-signup-flow`: Registration step ordering changes — password is removed from the Identity step and a new "Create Password" step is inserted after email verification, changing the sequence from 4 steps to 5.

## Impact

- **Frontend**: `signup_step_identity.dart` (drop password field), `signup_page.dart` (step routing, labels, totals), new `signup_step_password.dart`, `signup_provider.dart` (state + API orchestration), `signup_api.dart` (request/response contract), and associated tests.
- **Backend (finwhiz_backend)**: `auth_controller.py` — `RegisterRequest.password` optional, `VerifyOtpRequest.password` optional + session issuance, new authenticated password-set endpoint; pending-registration handling for password-less signup. The `AuthApiStub` in the frontend is updated to match.
- **Existing specs**: `user-signup-flow` (reordered steps), and the OTP/session behavior in the `frontend-auth-alignment` auth spec (verify-otp now returns tokens instead of relying on a follow-up login).
