import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/models/user_model.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';

class AuthTokens {
  final String accessToken;
  final String refreshToken;
  // Only ever true from POST /auth/google, when the backend just created
  // the account. Absent (false) on every other token-issuing endpoint.
  final bool isNewUser;

  AuthTokens({required this.accessToken, required this.refreshToken, this.isNewUser = false});

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      isNewUser: json['is_new_user'] as bool? ?? false,
    );
  }
}

/// `POST /auth/login` returns either a token pair, or `{requires_2fa: true}`
/// with no tokens at all when the account has TOTP enabled.
class LoginResult {
  final bool requiresTwoFactor;
  final AuthTokens? tokens;

  LoginResult.tokens(AuthTokens this.tokens) : requiresTwoFactor = false;
  LoginResult.requiresTwoFactor()
      : requiresTwoFactor = true,
        tokens = null;
}

class TwoFactorSetup {
  final String secret;
  final String otpauthUrl;

  TwoFactorSetup({required this.secret, required this.otpauthUrl});

  factory TwoFactorSetup.fromJson(Map<String, dynamic> json) {
    return TwoFactorSetup(
      secret: json['secret'] as String,
      otpauthUrl: json['otpauth_url'] as String,
    );
  }
}

class AuthApi {
  Dio get _dio => ApiClient.instance.backend;

  Future<UserModel> register({
    required String email,
    required String password,
    String? fullName,
  }) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'email': email,
        'password': password,
        if (fullName != null && fullName.isNotEmpty) 'full_name': fullName,
      });
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      final data = response.data as Map<String, dynamic>;
      if (data['requires_2fa'] == true) {
        return LoginResult.requiresTwoFactor();
      }
      final tokens = AuthTokens.fromJson(data);
      await TokenStorage.instance.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return LoginResult.tokens(tokens);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// Exchanges a verified Google ID token for a real session — POSTs to
  /// `/auth/google`, which validates the token server-side and returns a
  /// token pair (the backend creates the user on first sign-in).
  Future<AuthTokens> loginWithGoogle(String idToken) async {
    try {
      final response = await _dio.post('/auth/google', data: {'id_token': idToken});
      final tokens = AuthTokens.fromJson(response.data as Map<String, dynamic>);
      await TokenStorage.instance.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<AuthTokens> verifyTwoFactorLogin({
    required String email,
    required String password,
    required String code,
  }) async {
    try {
      final response = await _dio.post('/auth/2fa/verify-login', data: {
        'email': email,
        'password': password,
        'code': code,
      });
      final tokens = AuthTokens.fromJson(response.data as Map<String, dynamic>);
      await TokenStorage.instance.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      return tokens;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<UserModel> me() async {
    try {
      final response = await _dio.get('/auth/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<UserModel> updateProfile({String? fullName, String? email}) async {
    try {
      final response = await _dio.put('/auth/me', data: {
        if (fullName != null) 'full_name': fullName,
        if (email != null) 'email': email,
      });
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<UserModel> uploadAvatar({
    required Uint8List bytes,
    required String filename,
    required String contentType,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/me/avatar',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes(bytes, filename: filename, contentType: DioMediaType.parse(contentType)),
        }),
      );
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<TwoFactorSetup> setup2FA() async {
    try {
      final response = await _dio.post('/auth/2fa/setup');
      return TwoFactorSetup.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<bool> confirm2FA(String code) async {
    try {
      final response = await _dio.post('/auth/2fa/confirm', data: {'code': code});
      return (response.data as Map<String, dynamic>)['totp_enabled'] as bool;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<bool> disable2FA(String code) async {
    try {
      final response = await _dio.post('/auth/2fa/disable', data: {'code': code});
      return (response.data as Map<String, dynamic>)['totp_enabled'] as bool;
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
