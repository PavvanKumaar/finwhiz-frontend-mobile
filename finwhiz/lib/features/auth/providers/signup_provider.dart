// lib/features/auth/providers/signup_provider.dart
//
// §2.3  Multi-step SignupProvider — state owner for the signup wizard.
// Depends ONLY on [SignupApiInterface] — constructor-injected.
//
// Steps (aligned with Stitch Signup_page design):
//   0 → Form 1: Identity (email + full name — no password)
//   1 → Form 2: Email OTP Verification
//   2 → Form 3: Create Password (post-verification; sets password via API)
//   3 → Form 4: Security Questions (skippable — "Skip for now")
//   4 → Form 5: Profile Details & Preferences
//
// Google sign-in (signupWithGoogle/completeGoogleSignup/resumeAtProfileStep)
// jumps straight to step 4 for all of steps 0-3, since Google already
// verifies email and collects no password — those users are offered
// Security Questions later via the post-login setup prompt instead.

import 'dart:async';
import 'package:flutter/foundation.dart';

import '../data/signup_api.dart';
import '../../../core/models/user_model.dart';

// ---------------------------------------------------------------------------
// §2.2  State enums
// ---------------------------------------------------------------------------

enum EmailVerificationState {
  idle,        // no OTP sent yet
  sending,     // sendOtp() in flight
  sent,        // OTP email dispatched, waiting for user input
  verifying,   // verifyOtp() in flight
  verified,    // email is confirmed ✓
  failed,      // last OTP attempt failed (shows inline error)
}

// ---------------------------------------------------------------------------
// §2.1  SignupProvider
// ---------------------------------------------------------------------------

class SignupProvider extends ChangeNotifier {
  SignupProvider({SignupApiInterface? api})
      : _api = api ?? AuthApiImpl();

  final SignupApiInterface _api;

  // ── §4.1  Step navigation ──────────────────────────────────────────────────
  int _currentStep = 0;
  int get currentStep => _currentStep;
  static const int totalSteps = 5;

  // True when Google sign-in (from either button) skipped straight to
  // Profile Details for a new account — there's no Identity/Verification/
  // Create Password/Security step to go "back" to, and the top bar shows a
  // 2-step count ("Sign in with Google" → "Your Profile") instead of 5.
  bool _isGoogleResumedFlow = false;
  bool get isGoogleResumedFlow => _isGoogleResumedFlow;

  bool get canGoBack => _currentStep > 0 && !_isGoogleResumedFlow;
  bool get isLastStep => _currentStep == totalSteps - 1;

  void goToStep(int step) {
    assert(step >= 0 && step < totalSteps);
    _currentStep = step;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < totalSteps - 1) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  // ── Form 1: Identity ───────────────────────────────────────────────────────
  String email = '';
  String fullName = '';

  // ── Form 2: OTP / verification state ──────────────────────────────────────
  EmailVerificationState _verificationState = EmailVerificationState.idle;
  EmailVerificationState get verificationState => _verificationState;

  String? _otpError;          // shown inside OTP step
  String? get otpError => _otpError;

  String? _registrationToken; // opaque bearer token returned by verifyOtp(), consumed by setPassword()

  // ── §2.3  OTP resend cooldown ──────────────────────────────────────────────
  // Must match OTP_RESEND_COOLDOWN_SECONDS in auth_service.py — a shorter
  // client-side cooldown lets the user tap "Resend" before the backend will
  // actually accept it, producing a 429 the button shouldn't have allowed.
  static const _resendCooldownSeconds = 60;
  int _resendCooldown = 0;
  int get resendCooldown => _resendCooldown;
  Timer? _cooldownTimer;

  bool get canResend => _resendCooldown == 0 &&
      (_verificationState == EmailVerificationState.sent ||
       _verificationState == EmailVerificationState.failed);

  // ── Form 3: Create Password ────────────────────────────────────────────────
  String password = '';  // captured on the post-verification Create Password step

  // ── Form 4: Security ──────────────────────────────────────────────────────

  // ── Form 5: Profile Data ──────────────────────────────────────────────────
  String country = '';
  String language = '';
  String currency = '';
  List<String> usageGoals = [];

  // ── General signup loading/error ───────────────────────────────────────────
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _signupError;
  String? get signupError => _signupError;

  UserModel? _createdUser;
  UserModel? get createdUser => _createdUser;

  // Set by signupWithGoogle/completeGoogleSignup — true means the account
  // already existed, so the caller (signup_page.dart) should skip the
  // Profile Details step and just route straight home.
  bool _lastGoogleSignInWasExisting = false;
  bool get lastGoogleSignInWasExisting => _lastGoogleSignInWasExisting;

  // ── Derived helpers ────────────────────────────────────────────────────────
  bool get isEmailVerified => _verificationState == EmailVerificationState.verified;

  // ── Step 1 → 2: Send OTP ──────────────────────────────────────────────────

  /// Called when the user taps "Continue" on Identity form.
  /// No-op if [email] is empty/invalid.
  Future<void> sendOtp(String emailAddress) async {
    if (emailAddress.isEmpty) return;
    // Reset verified state if the email changed after verification
    if (email != emailAddress && isEmailVerified) {
      _resetVerification();
    }
    email = emailAddress;

    _verificationState = EmailVerificationState.sending;
    _otpError = null;
    notifyListeners();

    try {
      await _api.sendOtp(OtpRequest(email: emailAddress, fullName: fullName));
      _verificationState = EmailVerificationState.sent;
      _startCooldown();
    } catch (e) {
      _verificationState = EmailVerificationState.failed;
      _otpError = e.toString();
    }
    notifyListeners();
  }

  /// Re-send OTP (only when [canResend] is true).
  ///
  /// Uses the backend's dedicated resend endpoint, not [sendOtp] — a second
  /// POST /auth/register call for an email that already has an unexpired
  /// pending registration is rejected as "already registered".
  Future<void> resendOtp() async {
    if (!canResend) return;
    _verificationState = EmailVerificationState.sending;
    _otpError = null;
    notifyListeners();

    try {
      await _api.resendOtp(email);
      _verificationState = EmailVerificationState.sent;
      _startCooldown();
    } catch (e) {
      _verificationState = EmailVerificationState.failed;
      _otpError = e.toString();
    }
    notifyListeners();
  }

  /// Verify the 6-digit code entered by the user.
  /// Returns true on success — wizard advances to the Create Password step.
  Future<bool> verifyOtp(String code) async {
    _verificationState = EmailVerificationState.verifying;
    _otpError = null;
    notifyListeners();

    try {
      final resp = await _api.verifyOtp(OtpVerifyRequest(email: email, code: code));
      _registrationToken = resp.registrationToken;
      _verificationState = EmailVerificationState.verified;
      _cancelCooldown();
      notifyListeners();
      return true;
    } catch (e) {
      _verificationState = EmailVerificationState.failed;
      _otpError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Set the password chosen on the post-verification Create Password step.
  ///
  /// This is what actually creates the account — combining the password with
  /// the [_registrationToken] from [verifyOtp]. Nothing is written to the
  /// backend's users table before this call succeeds. Returns true on
  /// success — wizard advances to the Security Questions step.
  Future<bool> setPassword(String newPassword) async {
    if (newPassword.length < 8) {
      _signupError = 'Password must be at least 8 characters long.';
      notifyListeners();
      return false;
    }
    final registrationToken = _registrationToken;
    if (registrationToken == null) {
      _signupError = 'Your session expired. Please verify your email again.';
      notifyListeners();
      return false;
    }
    password = newPassword;
    _setLoading(true);
    try {
      await _api.completeRegistration(registrationToken: registrationToken, password: newPassword);
      _signupError = null;
      return true;
    } catch (e) {
      _signupError = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Persist the current email value and reset verification if it changed
  /// after a successful verification. Called on every keystroke so the value
  /// survives widget rebuilds (e.g. browser window resize on Flutter Web).
  void onEmailEdited(String newEmail) {
    if (isEmailVerified && newEmail != email) {
      _resetVerification();
      notifyListeners();
    }
    // Always keep the provider's email in sync — initState reads from here
    // so any rebuild will restore the correct text into the controller.
    email = newEmail;
  }

  // ── Step 5: Complete signup ────────────────────────────────────────────────

  /// Complete signup with all accumulated data (email-flow path).
  Future<bool> signupWithEmail({
    String? fullNameOverride,
  }) async {
    if (!isEmailVerified) {
      _signupError = 'Please verify your email first.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    try {
      _createdUser = await _api.signupWithEmail(SignupRequest(
        email: email,
        fullName: fullNameOverride ?? fullName,
        otpToken: _registrationToken,
      ));
      _signupError = null;
      return true;
    } catch (e) {
      _signupError = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sign up via Google OAuth — bypasses OTP, routes straight to Form 5 (Profile).
  /// §5.2: Pre-populates identity, sets verified, jumps to step 4 (Profile Details).
  Future<bool> signupWithGoogle() async {
    _setLoading(true);
    try {
      final result = await _api.signupWithGoogle();
      _createdUser = result.user;
      _lastGoogleSignInWasExisting = !result.isNewUser;
      // Pre-populate identity from Google result
      email = _createdUser!.email;
      fullName = _createdUser!.fullName ?? '';
      _signupError = null;
      _verificationState = EmailVerificationState.verified; // Google = pre-verified
      // Skip Identity (0) + Verification (1) + Create Password (2) + Security (3)
      // → jump to Profile (4) (an existing account skips this step entirely —
      // see lastGoogleSignInWasExisting)
      _isGoogleResumedFlow = result.isNewUser;
      _currentStep = 4;
      notifyListeners();
      return true;
    } catch (e) {
      _signupError = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Web counterpart to [signupWithGoogle] — the rendered Google button
  /// (google_web_button_web.dart) obtains its own idToken via
  /// GoogleSignIn.onCurrentUserChanged, so this just does the backend
  /// exchange + wizard state update, without invoking the picker itself.
  Future<bool> completeGoogleSignup(String idToken) async {
    _setLoading(true);
    try {
      final result = await _api.exchangeGoogleIdToken(idToken);
      _createdUser = result.user;
      _lastGoogleSignInWasExisting = !result.isNewUser;
      email = _createdUser!.email;
      fullName = _createdUser!.fullName ?? '';
      _signupError = null;
      _verificationState = EmailVerificationState.verified;
      _isGoogleResumedFlow = result.isNewUser;
      _currentStep = 4;
      notifyListeners();
      return true;
    } catch (e) {
      _signupError = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Entry point for a new account created via the *login* screen's Google
  /// button (google_login_button.dart) — that flow already completed the
  /// backend exchange + login via AuthProvider, so this just seeds the
  /// wizard's state and jumps straight to Profile Details, with no further
  /// API call of its own.
  void resumeAtProfileStep({required UserModel user}) {
    _createdUser = user;
    _lastGoogleSignInWasExisting = false;
    _isGoogleResumedFlow = true;
    email = user.email;
    fullName = user.fullName ?? '';
    _verificationState = EmailVerificationState.verified;
    _currentStep = 4;
    notifyListeners();
  }

  /// Complete final submission from Profile step.
  Future<bool> completeSignup() async {
    _setLoading(true);
    try {
      // For Google path: _createdUser is already set; just submit profile prefs.
      // For email path: submit combined payload.
      _createdUser ??= await _api.signupWithEmail(SignupRequest(
        email: email,
        fullName: fullName,
        otpToken: _registrationToken,
      ));
      _signupError = null;
      return true;
    } catch (e) {
      _signupError = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ── Internals ──────────────────────────────────────────────────────────────

  void _resetVerification() {
    _verificationState = EmailVerificationState.idle;
    _registrationToken = null;
    _otpError = null;
    _cancelCooldown();
  }

  void _startCooldown() {
    _resendCooldown = _resendCooldownSeconds;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_resendCooldown > 0) {
        _resendCooldown--;
        notifyListeners();
      } else {
        _cancelCooldown();
      }
    });
  }

  void _cancelCooldown() {
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    _resendCooldown = 0;
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelCooldown();
    super.dispose();
  }
}
