// lib/core/providers/auth_provider.dart

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/oauth_config.dart';
import '../../features/auth/data/session_api.dart';
import '../auth/auth_state.dart';
import '../auth/loading_key.dart';
import '../auth/user_cache_storage.dart';
import '../models/app_error.dart';
import '../models/user_model.dart';
import '../network/api_client.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthRepository? repository,
    AuthApi? authApi,
    Stream<void>? logoutStream,
    UserCacheStorage? userCacheStorage,
  })  : _repository = repository ?? AuthRepository(authApi: authApi),
        _authApi = authApi ?? AuthApi(),
        _userCacheStorage = userCacheStorage ?? UserCacheStorage.instance {
    final stream = logoutStream ?? ApiClient.instance.onLogoutStream;
    _logoutSub = stream.listen((_) {
      _state = const AuthUnauthenticated();
      _cachedUser = null;
      _userCacheStorage.clear();
      notifyListeners();
    });
  }

  final AuthRepository _repository;
  final AuthApi _authApi;
  final UserCacheStorage _userCacheStorage;
  late final StreamSubscription<void> _logoutSub;

  AuthState _state = const AuthInitial();
  AuthState get state => _state;

  UserModel? _cachedUser;
  UserModel? get currentUser => _state.user ?? _cachedUser;

  // Set right before loginWithOAuth/completeGoogleLogin return true — tells
  // the caller whether to route into profile completion (new account) or
  // straight home (existing account signing in again).
  bool _lastGoogleSignInWasNewUser = false;
  bool get lastGoogleSignInWasNewUser => _lastGoogleSignInWasNewUser;

  String? get errorMessage =>
      _state is AuthErrorState ? (_state as AuthErrorState).error.toString() : null;

  final Set<LoadingKey> _activeLoadingKeys = {};
  bool isLoadingFor(LoadingKey key) => _activeLoadingKeys.contains(key);

  Completer<dynamic>? _lock;
  Future<void>? _sessionFuture;
  Future<void> get sessionFuture => _sessionFuture ?? Future.value();

  void _startLoading(LoadingKey key) {
    _activeLoadingKeys.add(key);
    notifyListeners();
  }

  void _stopLoading(LoadingKey key) {
    _activeLoadingKeys.remove(key);
    notifyListeners();
  }

  String maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final name = parts[0];
    if (name.length <= 2) {
      return '${name[0]}***@${parts[1]}';
    }
    return '${name[0]}***${name[name.length - 1]}@${parts[1]}';
  }

  Future<void> validateSession() async {
    if (_lock != null && !_lock!.isCompleted) {
      await _lock!.future;
      return;
    }
    final completer = Completer<void>();
    _lock = completer;
    _sessionFuture = completer.future;

    _state = const AuthValidating();
    notifyListeners();
    try {
      final cached = await _userCacheStorage.getUser();
      if (cached != null && _state is! AuthAuthenticated) {
        _cachedUser = cached;
        notifyListeners();
      }
      final pair = await _repository.validateSession();
      _state = AuthAuthenticated(user: pair.user, session: pair.session);
      _cachedUser = pair.user;
      await _userCacheStorage.saveUser(pair.user);
    } catch (e) {
      _state = const AuthUnauthenticated();
      _cachedUser = null;
      await _userCacheStorage.clear();
    } finally {
      completer.complete();
      if (_lock == completer) _lock = null;
      notifyListeners();
    }
  }

  // ── Admin placeholder ─────────────────────────────────────────────────────
  // Hardcoded credentials for frontend-only development/demo.
  // No backend call is made; a fake AuthSessionPair is returned immediately.
  static const String _adminEmail    = 'admin@email.com';
  static const String _adminPassword = 'admin123';

  AuthSessionPair _buildAdminSession() {
    final user = UserModel(
      id: 0,
      email: _adminEmail,
      fullName: 'Admin User',
      avatarUrl: null,
      totpEnabled: false,
    );
    const session = SessionInfo(
      scopes: ['admin', 'read', 'write'],
      device: 'Admin Device',
    );
    return AuthSessionPair(user: user, session: session);
  }
  // ──────────────────────────────────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    if (_lock != null && !_lock!.isCompleted) {
      final res = await _lock!.future;
      return res is bool ? res : _state is AuthAuthenticated;
    }
    final completer = Completer<bool>();
    _lock = completer;

    _startLoading(LoadingKey.loginButton);
    _state = const AuthLoggingIn();
    notifyListeners();
    try {
      // ── Admin placeholder short-circuit ──────────────────────────────────
      if (email.trim().toLowerCase() == _adminEmail &&
          password == _adminPassword) {
        final pair = _buildAdminSession();
        _state = AuthAuthenticated(user: pair.user, session: pair.session);
        _cachedUser = pair.user;
        await _userCacheStorage.saveUser(pair.user);
        completer.complete(true);
        return true;
      }
      // ─────────────────────────────────────────────────────────────────────
      final result = await _repository.login(email: email, password: password);
      if (result.requiresTwoFactor) {
        _state = AuthRequires2FA(maskEmail(email));
        completer.complete(false);
        return false;
      }
      _state = AuthAuthenticated(
        user: result.pair!.user,
        session: result.pair!.session,
      );
      _cachedUser = result.pair!.user;
      await _userCacheStorage.saveUser(result.pair!.user);
      completer.complete(true);
      return true;
    } catch (e) {
      final appError = e is AppError ? e : ServerError(e.toString());
      _state = AuthErrorState(appError);
      completer.complete(false);
      return false;
    } finally {
      _stopLoading(LoadingKey.loginButton);
      if (_lock == completer) _lock = null;
      notifyListeners();
    }
  }

  Future<bool> verifyTwoFactor({
    required String email,
    required String password,
    required String code,
  }) async {
    _startLoading(LoadingKey.otpVerify);
    _state = const AuthLoggingIn();
    notifyListeners();
    try {
      final pair = await _repository.verifyTwoFactor(
        email: email,
        password: password,
        code: code,
      );
      _state = AuthAuthenticated(user: pair.user, session: pair.session);
      _cachedUser = pair.user;
      await _userCacheStorage.saveUser(pair.user);
      return true;
    } catch (e) {
      final appError = e is AppError ? e : ServerError(e.toString());
      _state = AuthErrorState(appError);
      return false;
    } finally {
      _stopLoading(LoadingKey.otpVerify);
    }
  }

  void cancelTwoFactorLogin() {
    _state = const AuthUnauthenticated();
    notifyListeners();
  }

  Future<bool> register(String email, String password, {String? fullName}) async {
    _startLoading(LoadingKey.loginButton);
    try {
      await _authApi.register(email: email, password: password, fullName: fullName);
      return await login(email, password);
    } catch (e) {
      final appError = e is AppError ? e : ServerError(e.toString());
      _state = AuthErrorState(appError);
      return false;
    } finally {
      _stopLoading(LoadingKey.loginButton);
    }
  }

  Future<void> logout() async {
    if (_lock != null && !_lock!.isCompleted) {
      final future = _lock!.future;
      try {
        await future;
      } catch (_) {}
      return;
    }
    final completer = Completer<void>();
    _lock = completer;

    _startLoading(LoadingKey.logoutButton);
    _state = const AuthLoggingOut();
    notifyListeners();
    try {
      await _repository.logout();
    } finally {
      _state = const AuthUnauthenticated();
      _cachedUser = null;
      await _userCacheStorage.clear();
      _stopLoading(LoadingKey.logoutButton);
      completer.complete();
      if (_lock == completer) _lock = null;
      notifyListeners();
    }
  }

  Future<void> logoutAll() async {
    _startLoading(LoadingKey.logoutButton);
    _state = const AuthLoggingOut();
    notifyListeners();
    try {
      await _repository.logoutAll();
    } finally {
      _state = const AuthUnauthenticated();
      _cachedUser = null;
      await _userCacheStorage.clear();
      _stopLoading(LoadingKey.logoutButton);
    }
  }

  Future<bool> loginWithOAuth(OAuthProviderConfig config) async {
    _startLoading(LoadingKey.googleOAuth);
    _state = const AuthLoggingIn();
    notifyListeners();
    try {
      final result = await _repository.loginWithOAuth(config);
      _state = AuthAuthenticated(user: result.pair.user, session: result.pair.session);
      _cachedUser = result.pair.user;
      _lastGoogleSignInWasNewUser = result.isNewUser;
      await _userCacheStorage.saveUser(result.pair.user);
      return true;
    } on GoogleSignInCancelledError {
      // User dismissed the picker — silently return to unauthenticated, no error shown
      _state = const AuthUnauthenticated();
      return false;
    } catch (e) {
      final appError = e is AppError ? e : ServerError(e.toString());
      _state = AuthErrorState(appError);
      return false;
    } finally {
      _stopLoading(LoadingKey.googleOAuth);
    }
  }

  /// Web counterpart to [loginWithOAuth] — the rendered Google button
  /// (google_web_button_web.dart) obtains its own idToken via
  /// GoogleSignIn.onCurrentUserChanged, so this just does the backend
  /// exchange + session sync, without invoking the picker itself.
  Future<bool> completeGoogleLogin(String idToken) async {
    _startLoading(LoadingKey.googleOAuth);
    _state = const AuthLoggingIn();
    notifyListeners();
    try {
      final result = await _repository.loginWithGoogleIdToken(idToken);
      _state = AuthAuthenticated(user: result.pair.user, session: result.pair.session);
      _cachedUser = result.pair.user;
      _lastGoogleSignInWasNewUser = result.isNewUser;
      await _userCacheStorage.saveUser(result.pair.user);
      return true;
    } catch (e) {
      final appError = e is AppError ? e : ServerError(e.toString());
      _state = AuthErrorState(appError);
      return false;
    } finally {
      _stopLoading(LoadingKey.googleOAuth);
    }
  }

  Future<void> updateProfile({String? fullName, String? email}) async {
    _startLoading(LoadingKey.profileUpdate);
    try {
      final updatedUser = await _authApi.updateProfile(fullName: fullName, email: email);
      if (_state is AuthAuthenticated) {
        final current = _state as AuthAuthenticated;
        _state = AuthAuthenticated(user: updatedUser, session: current.session);
        _cachedUser = updatedUser;
        await _userCacheStorage.saveUser(updatedUser);
        notifyListeners();
      }
    } finally {
      _stopLoading(LoadingKey.profileUpdate);
    }
  }

  /// Patches the cached user's `securityQuestionsSet` flag to `true` in place,
  /// without going through [validateSession]'s `AuthValidating` state — that
  /// state is treated by the router as "app initializing" and force-redirects
  /// to `/loading`, which then races with the caller's own navigation back to
  /// `/security-questions-setup` instead of wherever the caller intended.
  void markSecurityQuestionsConfigured() {
    if (_state is AuthAuthenticated) {
      final current = _state as AuthAuthenticated;
      final updatedUser = current.user.copyWith(securityQuestionsSet: true);
      _state = AuthAuthenticated(user: updatedUser, session: current.session);
      _cachedUser = updatedUser;
      unawaited(_userCacheStorage.saveUser(updatedUser));
      notifyListeners();
    }
  }

  Future<void> uploadAvatar({
    required Uint8List bytes,
    required String filename,
    required String contentType,
  }) async {
    _startLoading(LoadingKey.avatarUpload);
    try {
      final updatedUser = await _authApi.uploadAvatar(bytes: bytes, filename: filename, contentType: contentType);
      if (_state is AuthAuthenticated) {
        final current = _state as AuthAuthenticated;
        _state = AuthAuthenticated(user: updatedUser, session: current.session);
        _cachedUser = updatedUser;
        await _userCacheStorage.saveUser(updatedUser);
        notifyListeners();
      }
    } finally {
      _stopLoading(LoadingKey.avatarUpload);
    }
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
    try {
      final pair = await _repository.validateSession();
      _state = AuthAuthenticated(user: pair.user, session: pair.session);
      _cachedUser = pair.user;
      await _userCacheStorage.saveUser(pair.user);
      notifyListeners();
    } catch (_) {}
  }

  @override
  void dispose() {
    _logoutSub.cancel();
    super.dispose();
  }
}
