import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../features/auth/data/auth_api.dart';
import '../models/user_model.dart';
import '../network/api_client.dart';
import '../network/token_storage.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, requires2FA }

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthApi? authApi}) : _authApi = authApi ?? AuthApi() {
    ApiClient.instance.onUnauthenticated = logout;
  }

  final AuthApi _authApi;

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _currentUser;
  String? _errorMessage;
  bool _isLoading = false;

  // Held only in memory while a 2FA challenge is pending — never persisted.
  String? _pendingEmail;
  String? _pendingPassword;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> tryAutoLogin() async {
    final token = await TokenStorage.instance.accessToken;
    if (token == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      _currentUser = await _authApi.me();
      _status = AuthStatus.authenticated;
    } catch (_) {
      await TokenStorage.instance.clear();
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final result = await _authApi.login(email: email, password: password);
      if (result.requiresTwoFactor) {
        _pendingEmail = email;
        _pendingPassword = password;
        _status = AuthStatus.requires2FA;
        _errorMessage = null;
        return false;
      }
      _currentUser = await _authApi.me();
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      _pendingEmail = null;
      _pendingPassword = null;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Completes login after [login] returned `false` with `status ==
  /// AuthStatus.requires2FA`, using the code from the user's authenticator
  /// app plus the credentials captured on the first step.
  Future<bool> verifyTwoFactorLogin(String code) async {
    if (_pendingEmail == null || _pendingPassword == null) {
      _errorMessage = 'Session expired — please log in again.';
      notifyListeners();
      return false;
    }
    _setLoading(true);
    try {
      await _authApi.verifyTwoFactorLogin(
        email: _pendingEmail!,
        password: _pendingPassword!,
        code: code,
      );
      _currentUser = await _authApi.me();
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      _pendingEmail = null;
      _pendingPassword = null;
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void cancelTwoFactorLogin() {
    _pendingEmail = null;
    _pendingPassword = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> register(String email, String password, {String? fullName}) async {
    _setLoading(true);
    try {
      await _authApi.register(email: email, password: password, fullName: fullName);
      return await login(email, password);
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile({String? fullName, String? email}) async {
    _currentUser = await _authApi.updateProfile(fullName: fullName, email: email);
    notifyListeners();
  }

  Future<void> uploadAvatar({
    required Uint8List bytes,
    required String filename,
    required String contentType,
  }) async {
    _currentUser = await _authApi.uploadAvatar(bytes: bytes, filename: filename, contentType: contentType);
    notifyListeners();
  }

  Future<TwoFactorSetup> setup2FA() => _authApi.setup2FA();

  Future<void> confirm2FA(String code) async {
    await _authApi.confirm2FA(code);
    await _refreshCurrentUser();
  }

  Future<void> disable2FA(String code) async {
    await _authApi.disable2FA(code);
    await _refreshCurrentUser();
  }

  Future<void> _refreshCurrentUser() async {
    _currentUser = await _authApi.me();
    notifyListeners();
  }

  Future<void> logout() async {
    await TokenStorage.instance.clear();
    _currentUser = null;
    _pendingEmail = null;
    _pendingPassword = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
