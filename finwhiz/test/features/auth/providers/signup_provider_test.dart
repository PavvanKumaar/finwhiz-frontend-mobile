import 'package:finwhiz/core/models/user_model.dart';
import 'package:finwhiz/features/auth/data/signup_api.dart';
import 'package:finwhiz/features/auth/providers/signup_provider.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingSignupApi implements SignupApiInterface {
  OtpRequest? lastSendOtp;
  OtpVerifyRequest? lastVerifyOtp;
  String? setPasswordPassword;
  String? lastRegistrationToken;
  int setPasswordCallCount = 0;
  Object? errorToThrow;

  @override
  Future<void> sendOtp(OtpRequest request) async {
    lastSendOtp = request;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> resendOtp(String email) async {}

  @override
  Future<OtpVerifyResponse> verifyOtp(OtpVerifyRequest request) async {
    lastVerifyOtp = request;
    if (errorToThrow != null) throw errorToThrow!;
    return const OtpVerifyResponse(
      verified: true,
      registrationToken: 'registration-token',
    );
  }

  @override
  Future<void> completeRegistration({required String registrationToken, required String password}) async {
    setPasswordCallCount++;
    setPasswordPassword = password;
    lastRegistrationToken = registrationToken;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<UserModel> signupWithEmail(SignupRequest request) async {
    return UserModel(id: 2, email: request.email);
  }

  @override
  Future<GoogleAuthResult> signupWithGoogle() async {
    return GoogleAuthResult(
      user: UserModel(id: 3, email: 'google@example.com'),
      isNewUser: true,
    );
  }

  @override
  Future<GoogleAuthResult> exchangeGoogleIdToken(String idToken) async {
    return GoogleAuthResult(
      user: UserModel(id: 3, email: 'google@example.com'),
      isNewUser: true,
    );
  }
}

void main() {
  late RecordingSignupApi api;
  late SignupProvider provider;

  setUp(() {
    api = RecordingSignupApi();
    provider = SignupProvider(api: api);
  });

  tearDown(() {
    provider.dispose();
  });

  test('wizard exposes 5 steps in the new order', () {
    expect(SignupProvider.totalSteps, 5);
    expect(provider.currentStep, 0);
    // Identity(0) → Verification(1) → Create Password(2) → Security(3) → Profile(4)
    provider.goToStep(2);
    expect(provider.currentStep, 2);
    provider.nextStep();
    expect(provider.currentStep, 3);
    provider.nextStep();
    expect(provider.currentStep, 4);
    expect(provider.isLastStep, isTrue);
  });

  test('sendOtp sends email + fullName and never touches the password', () async {
    provider.fullName = 'Jane Doe';
    await provider.sendOtp('jane@example.com');

    expect(api.lastSendOtp!.email, 'jane@example.com');
    expect(api.lastSendOtp!.fullName, 'Jane Doe');
    expect(provider.password, isEmpty);
    expect(provider.verificationState, EmailVerificationState.sent);
  });

  test('verifyOtp verifies without a password and stores the session token', () async {
    provider.email = 'jane@example.com';
    provider.password = ''; // no password captured on steps 0-1
    final success = await provider.verifyOtp('123456');

    expect(success, isTrue);
    expect(api.lastVerifyOtp!.email, 'jane@example.com');
    expect(provider.isEmailVerified, isTrue);
    expect(api.setPasswordCallCount, 0);
    expect(provider.password, isEmpty);
  });

  test('setPassword rejects a short password without calling the API', () async {
    final success = await provider.setPassword('short');

    expect(success, isFalse);
    expect(provider.signupError, 'Password must be at least 8 characters long.');
    expect(api.setPasswordCallCount, 0);
    expect(provider.password, isEmpty);
  });

  test('setPassword rejects without calling the API if OTP was never verified', () async {
    final success = await provider.setPassword('SecurePass123');

    expect(success, isFalse);
    expect(provider.signupError, 'Your session expired. Please verify your email again.');
    expect(api.setPasswordCallCount, 0);
  });

  test('setPassword stores the password and submits it (with the registration token) after verification', () async {
    provider.email = 'jane@example.com';
    await provider.verifyOtp('123456');
    final success = await provider.setPassword('SecurePass123');

    expect(success, isTrue);
    expect(provider.password, 'SecurePass123');
    expect(api.setPasswordCallCount, 1);
    expect(api.setPasswordPassword, 'SecurePass123');
    expect(api.lastRegistrationToken, 'registration-token');
  });

  test('setPassword surfaces API errors as signupError', () async {
    provider.email = 'jane@example.com';
    await provider.verifyOtp('123456');
    api.errorToThrow = const WeakPasswordError();
    final success = await provider.setPassword('SecurePass123');

    expect(success, isFalse);
    expect(provider.signupError, isNotEmpty);
  });

  test('full email flow advances Identity -> Verification -> Create Password', () async {
    await provider.sendOtp('jane@example.com');
    expect(provider.currentStep, 0);

    provider.nextStep(); // -> Verification
    expect(provider.currentStep, 1);

    await provider.verifyOtp('123456');
    provider.nextStep(); // -> Create Password
    expect(provider.currentStep, 2);
    expect(provider.isEmailVerified, isTrue);

    await provider.setPassword('SecurePass123');
    provider.nextStep(); // -> Security Questions
    expect(provider.currentStep, 3);
  });

  test('Google signup jumps straight to Profile (step 4)', () async {
    final success = await provider.signupWithGoogle();

    expect(success, isTrue);
    expect(provider.currentStep, 4);
    expect(provider.isGoogleResumedFlow, isTrue);
    expect(provider.isEmailVerified, isTrue);
    expect(provider.password, isEmpty);
  });
}
