// lib/features/auth/providers/forgot_password_provider.dart
//
// State owner for the forgot-password wizard. Kept separate from
// SignupProvider — unrelated flow, isolated state, disposed on route exit.
//
// Steps: email -> otp -> securityQuestions (skipped if the account has none
// configured — backend already tells us via hasSecurityQuestions) -> newPassword -> done.

import 'dart:async';
import 'package:flutter/foundation.dart';

import '../data/forgot_password_api.dart';
import '../data/security_questions_api.dart';

enum ForgotPasswordStep { email, otp, securityQuestions, newPassword, done }

class ForgotPasswordProvider extends ChangeNotifier {
  ForgotPasswordProvider({ForgotPasswordApiInterface? api})
      : _api = api ?? ForgotPasswordApiImpl();

  final ForgotPasswordApiInterface _api;

  ForgotPasswordStep _step = ForgotPasswordStep.email;
  ForgotPasswordStep get step => _step;

  String email = '';
  String? _resetToken;
  bool _hasSecurityQuestions = false;
  bool get hasSecurityQuestions => _hasSecurityQuestions;

  List<SecurityQuestionPrompt> securityQuestions = [];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // ── Resend cooldown — must match OTP_RESEND_COOLDOWN_SECONDS in auth_service.py ──
  static const _resendCooldownSeconds = 60;
  int _resendCooldown = 0;
  int get resendCooldown => _resendCooldown;
  Timer? _cooldownTimer;
  bool get canResend => _resendCooldown == 0;

  Future<bool> requestOtp(String emailAddress) async {
    if (emailAddress.isEmpty) return false;
    email = emailAddress;
    _setLoading(true);
    _error = null;
    try {
      await _api.requestOtp(emailAddress);
      _step = ForgotPasswordStep.otp;
      _startCooldown();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resendOtp() async {
    if (!canResend) return;
    _error = null;
    try {
      await _api.resendOtp(email);
      _startCooldown();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> verifyOtp(String code) async {
    _setLoading(true);
    _error = null;
    try {
      final result = await _api.verifyOtp(email, code);
      _resetToken = result.resetToken;
      _hasSecurityQuestions = result.hasSecurityQuestions;
      _cancelCooldown();
      if (_hasSecurityQuestions) {
        await _loadSecurityQuestions();
        _step = ForgotPasswordStep.securityQuestions;
      } else {
        _step = ForgotPasswordStep.newPassword;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadSecurityQuestions() async {
    securityQuestions = await _api.getSecurityQuestions(_resetToken!);
  }

  Future<bool> verifySecurityAnswers(Map<String, String> answers) async {
    _setLoading(true);
    _error = null;
    try {
      await _api.verifySecurityAnswers(
        _resetToken!,
        answers.entries.map((e) => SecurityQuestionAnswer(questionId: e.key, answer: e.value)).toList(),
      );
      _step = ForgotPasswordStep.newPassword;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resetPassword(String newPassword) async {
    _setLoading(true);
    _error = null;
    try {
      await _api.resetPassword(_resetToken!, newPassword);
      _step = ForgotPasswordStep.done;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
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
