import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';

class SessionInfo {
  final DateTime? expiry;
  final List<String> scopes;
  final String? device;

  const SessionInfo({this.expiry, this.scopes = const [], this.device});

  factory SessionInfo.fromJson(Map<String, dynamic> json) {
    return SessionInfo(
      expiry: (json['expiry'] ?? json['expires_at']) != null
          ? DateTime.tryParse((json['expiry'] ?? json['expires_at']).toString())
          : null,
      scopes: json['scopes'] is List ? (json['scopes'] as List).map((e) => e.toString()).toList() : const [],
      device: json['device']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    if (expiry != null) 'expiry': expiry!.toIso8601String(),
    'scopes': scopes,
    if (device != null) 'device': device,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionInfo &&
          runtimeType == other.runtimeType &&
          expiry == other.expiry &&
          device == other.device;

  @override
  int get hashCode => expiry.hashCode ^ device.hashCode;
}

class ActiveSession {
  final String id;
  final String deviceName;
  final String platform;
  final DateTime? lastSeen;
  final String? location;
  final bool isCurrent;

  const ActiveSession({
    required this.id,
    required this.deviceName,
    required this.platform,
    this.lastSeen,
    this.location,
    this.isCurrent = false,
  });

  factory ActiveSession.fromJson(Map<String, dynamic> json) {
    return ActiveSession(
      id: json['id']?.toString() ?? '',
      deviceName: json['device_name']?.toString() ?? json['deviceName']?.toString() ?? 'Unknown Device',
      platform: json['platform']?.toString() ?? 'web',
      lastSeen: json['last_seen'] != null ? DateTime.tryParse(json['last_seen'].toString()) : null,
      location: json['location']?.toString(),
      isCurrent: json['is_current'] == true || json['isCurrent'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'device_name': deviceName,
    'platform': platform,
    if (lastSeen != null) 'last_seen': lastSeen!.toIso8601String(),
    if (location != null) 'location': location,
    'is_current': isCurrent,
  };
}

abstract class SessionApiInterface {
  Future<SessionInfo> getSession();
  Future<List<ActiveSession>> listSessions();
  Future<void> revokeSession(String sessionId);
  Future<void> revokeAllSessions();
}

class SessionApi implements SessionApiInterface {
  SessionApi({Dio? dio}) : _dio = dio ?? ApiClient.instance.backend;
  final Dio _dio;

  @override
  Future<SessionInfo> getSession() async {
    try {
      final response = await _dio.get('/auth/session');
      return SessionInfo.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<List<ActiveSession>> listSessions() async {
    try {
      final response = await _dio.get('/auth/sessions');
      final list = response.data as List;
      return list.whereType<Map>().map((item) => ActiveSession.fromJson(Map<String, dynamic>.from(item))).toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> revokeSession(String sessionId) async {
    try {
      await _dio.delete('/auth/sessions/$sessionId');
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> revokeAllSessions() async {
    try {
      await _dio.post('/auth/logout-all');
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}

class SessionApiStub implements SessionApiInterface {
  final List<ActiveSession> _sessions = [
    ActiveSession(
      id: 'session-1',
      deviceName: 'Chrome on macOS',
      platform: 'web',
      lastSeen: DateTime.now().subtract(const Duration(minutes: 5)),
      location: 'San Francisco, CA',
      isCurrent: true,
    ),
    ActiveSession(
      id: 'session-2',
      deviceName: 'Pixel 8 Pro',
      platform: 'android',
      lastSeen: DateTime.now().subtract(const Duration(hours: 3)),
      location: 'San Francisco, CA',
      isCurrent: false,
    ),
  ];

  @override
  Future<SessionInfo> getSession() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return SessionInfo(
      expiry: DateTime.now().add(const Duration(days: 7)),
      scopes: const ['read', 'write'],
      device: 'Chrome on macOS',
    );
  }

  @override
  Future<List<ActiveSession>> listSessions() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return List.unmodifiable(_sessions);
  }

  @override
  Future<void> revokeSession(String sessionId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    _sessions.removeWhere((s) => s.id == sessionId);
  }

  @override
  Future<void> revokeAllSessions() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _sessions.removeWhere((s) => !s.isCurrent);
  }
}
