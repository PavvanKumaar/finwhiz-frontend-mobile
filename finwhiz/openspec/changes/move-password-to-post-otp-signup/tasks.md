## 1. Backend — Registration without password

- [x] 1.1 Make `RegisterRequest.password` optional (`Optional[str] = None`) in `auth_controller.py`
- [x] 1.2 Update `_create_pending_registration` to hash the password only when provided (store `hashed_password=None` otherwise)
- [x] 1.3 Add a backend test that `POST /auth/register` succeeds without a password and creates the pending registration

## 2. Backend — Token-issuing verify-otp + password-set endpoint

- [x] 2.1 Change `verify_otp` to create a session and issue a token pair after creating the user, returning tokens in the response (keep user fields additive)
- [x] 2.2 Add authenticated `POST /auth/me/password` endpoint accepting `{"password": str}` that sets `user.hashed_password = hash_password(password)`
- [x] 2.3 Add backend tests: verify-otp returns tokens; password-set updates the hash and the user can then log in with the new password

## 3. Frontend — API layer (`signup_api.dart`)

- [x] 3.1 Stop sending `password` in `OtpRequest` register payload; keep `fullName`
- [x] 3.2 Update `AuthApiImpl.verifyOtp` to consume tokens from the verify-otp response instead of the follow-up `POST /auth/login`
- [x] 3.3 Add `setPassword(String password)` to `SignupApiInterface` and `AuthApiImpl` calling `POST /auth/me/password`
- [x] 3.4 Mirror the contract changes in `AuthApiStub` (verify-otp returns tokens; add `setPassword`)

## 4. Frontend — `SignupProvider` (5-step wizard)

- [x] 4.1 Reorder steps: Identity(0) → Verification(1) → Create Password(2) → Security Questions(3) → Profile(4); set `totalSteps = 5`
- [x] 4.2 Remove password from `sendOtp()` (no password in `OtpRequest`)
- [x] 4.3 Update `verifyOtp()` to verify without a password and store the returned session token
- [x] 4.4 Add `setPassword(String password)` that validates locally, stores the password, and submits via the API
- [x] 4.5 Update Google-resumed flow + `resumeAtProfileStep` to target Profile (step 4)

## 5. Frontend — Create Password step widget + wiring

- [x] 5.1 Create `signup_step_password.dart`: read-only verified email display + Password + Confirm Password fields, inline mismatch/min-length errors, scoped-loading submit (Stitch styling)
- [x] 5.2 Wire the new step into `signup_page.dart` (`_stepLabels`, `_buildStep`, top-bar step counts, display-step logic)
- [x] 5.3 Remove the password field from `signup_step_identity.dart` and its focus/controller/validation state

## 6. Verification

- [x] 6.1 Update/extend auth signup widget tests and provider tests for the new step order and password timing
- [x] 6.2 Run `flutter analyze` and the auth test suite; confirm no new failures
- [ ] 6.3 Rebuild the backend container and manually verify the full email signup flow end-to-end (register → OTP → create password → security questions → profile)
