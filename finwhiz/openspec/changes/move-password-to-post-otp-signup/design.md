## Context

The signup wizard (`SignupProvider`) currently collects email + password + full name together on the Identity step, sends the password to `POST /auth/register` (which dispatches the OTP), verifies the OTP via `POST /auth/verify-otp`, then performs a follow-up `POST /auth/login` with the same password to obtain tokens. The backend's `RegisterRequest` mandates `password` at registration time.

The desired UX removes the password from Step 1 (Identity = Full Name + Email only) and adds a new "Create Password" step *after* OTP verification that shows the verified email and collects Password + Confirm Password. This is only feasible if the backend stops requiring the password at registration and instead lets the client set the password once the email is verified. The "no backend changes" constraint has been lifted for this change.

Current wizard steps (4): Identity(0) → Verification(1) → Security Questions(2) → Profile(3). Target: 5 steps with a new Create Password step after Verification.

## Goals / Non-Goals

**Goals:**
- Step 1 collects only Full Name + Email; no password field.
- OTP verification happens before any password is entered.
- A new "Create Password" step after verification displays the user's email and captures Password + Confirm Password (inline mismatch + minimum-length validation).
- The backend accepts password-less registration and allows setting the password after email verification, so the flow works end-to-end without hacks (no placeholder passwords).
- Google sign-in flow is unaffected (Google accounts have no password; they continue to skip straight to Profile).

**Non-Goals:**
- No changes to the login screen, forgot-password, session management, or 2FA flows.
- No change to Security Questions and Profile Details step content.
- No password-strength policy changes beyond the existing minimum length.
- No changes to the existing `POST /auth/login` contract.

## Decisions

### D1: Backend — make `POST /auth/register` password optional
`RegisterRequest.password` changes from required `str` to `Optional[str] = None`. `_create_pending_registration` hashes the password only when one is provided; otherwise `PendingRegistration.hashed_password` is `None`. The OTP-send contract is otherwise unchanged (email + optional full_name).
- **Rationale**: Registration and OTP dispatch are a single backend call; deferring the password means this call must accept a missing password.
- **Alternatives considered**: (a) Sending a placeholder password at register time — rejected, it would persist as the real account password (no backend endpoint exists to replace it cleanly, and it is a security hazard). (b) A brand-new "send OTP only" endpoint — rejected, it duplicates the existing register endpoint's pending-registration logic.

### D2: Backend — `POST /auth/verify-otp` issues a session (tokens)
`verify_otp` keeps `email` + `code` as its request, creates the user (with `hashed_password` copied from the pending row, i.e. possibly `None`), then creates a session and issues a token pair, returning them in the response instead of (or in addition to) the existing `VerifiedUserResponse`.
- **Rationale**: The client must be authenticated immediately after verification so it can call the new password-set endpoint. This mirrors the existing patterns in `login` and `google_login` (`create_session` + `issue_token_pair`).
- **Alternatives considered**: Returning no tokens and having the frontend call `POST /auth/login` afterward — rejected, because the user has no password yet, so login would fail. A one-time "setup token" — rejected as extra machinery when a normal session works.

### D3: Backend — new authenticated password-set endpoint
Add `POST /auth/me/password` (authenticated, requires the bearer token from D2) accepting `{"password": str}`, setting `user.hashed_password = hash_password(password)`.
- **Rationale**: This is the missing operation that makes "password after verification" possible. It is a natural companion to the existing reset-password path (which sets `hashed_password` the same way).
- **Alternatives considered**: Including the password inside `VerifyOtpRequest` — rejected, it contradicts the UX where OTP is verified first and password is entered on the *next* step. An unauthenticated "set password by email" endpoint — rejected as a spoofing risk.

### D4: Frontend — new wizard step order (5 steps)
`SignupProvider` steps become: Identity(0) → Verification(1) → Create Password(2) → Security Questions(3) → Profile(4). `totalSteps` becomes 5. The Google-resumed flow and `resumeAtProfileStep` target Profile, now step 4 instead of 3.
- **Rationale**: Inserting the new step immediately after Verification matches the requested flow and keeps backward navigation intuitive.
- **Alternatives considered**: Reusing the existing Security Questions step to host the password — rejected, Security Questions is skippable and semantically unrelated to credentials.

### D5: Frontend — `sendOtp`/`verifyOtp` stop carrying the password
`SignupProvider.sendOtp()` sends `OtpRequest(email, fullName)` with no password. `verifyOtp()` sends `OtpVerifyRequest(email, code)` and consumes the tokens returned by the backend (D2) instead of performing a follow-up `POST /auth/login`. The new Create Password step validates locally, stores the password in provider state, and submits it via the new `setPassword()` API call (D3).
- **Rationale**: Removes the dead follow-up-login workaround in `AuthApiImpl.verifyOtp` and keeps the password out of the first two steps entirely.
- **Alternatives considered**: Continuing to stash the password after step 2 and sending it in `completeSignup()` — rejected, the account already exists at that point; the password must reach the backend via the password-set endpoint.

### D6: Frontend — new `SignupStepPassword` widget and stub parity
New `signup_step_password.dart` shows the verified email (read-only), Password + Confirm Password fields with the same Stitch-styled `_StitchInputField`-equivalent, inline mismatch/min-length errors, and a scoped-loading submit (only the button disabled, per AUTH-009). `AuthApiStub` gains a matching `setPassword()` and updated `verifyOtp()` behavior so tests and stub-mode flows stay in sync with `AuthApiImpl`.
- **Rationale**: Keeps UI consistent with the existing step widgets and keeps the stub a faithful test double.

## Risks / Trade-offs

- **User exists with no password between verification and the Create Password step** → The token-issuing `verify-otp` (D2) means the session is live in this window; the window is short and same-device. Mitigation: password-set endpoint requires authentication; the frontend advances to Create Password immediately after verification.
- **Account left passwordless if the user abandons signup after verification** → The user cannot log in via password (their only auth channel for email signup). Mitigation: frontend treats the Create Password step as required (no skip); acceptable given the existing multi-step wizard can already be abandoned partway.
- **`verify-otp` response shape changes** → Existing consumers/tests of `VerifiedUserResponse` must adapt. Mitigation: keep `is_verified`/user fields in the response and add the token fields, so the change is additive.
- **Step index shifts ripple through Google-resumed flow** → `_currentStep = 3` becomes `4` in `signupWithGoogle`/`completeGoogleSignup`/`resumeAtProfileStep`. Mitigation: centralize the constant and update the top-bar display-step logic in `signup_page.dart`.

## Migration Plan

1. Backend (`finwhiz_backend` dev): apply D1–D3 (password optional at register, token-issuing verify-otp, `POST /auth/me/password`). Deploy/rebuild the `backend_service` container.
2. Frontend: update `signup_api.dart` (remove password from register payload; consume tokens from verify-otp; add `setPassword`), then `signup_provider.dart` (5 steps, no password in steps 0–1, new `setPassword`), then the new `signup_step_password.dart` and `signup_page.dart` wiring.
3. Update `AuthApiStub` and the auth/signup tests to the new contract.
4. Rollback: revert the frontend change; the backend changes are backward-compatible (password still accepted at register, verify-otp still accepts email+code), so no coordinated rollback is required.

## Open Questions

- Should `POST /auth/me/password` refuse to run when the account already has a password (strict "set once") or double as a change-password endpoint? Default assumed here: it sets the password for the authenticated user; a change-password flow can be layered later.
