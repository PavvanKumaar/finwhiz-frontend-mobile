import 'package:flutter_test/flutter_test.dart';
import 'package:finwhiz/features/auth/data/session_api.dart';

void main() {
  group('SessionInfo and ActiveSession models', () {
    test('SessionInfo round-trips from json', () {
      final now = DateTime.now().toUtc();
      final json = {
        'expiry': now.toIso8601String(),
        'scopes': ['read', 'write'],
        'device': 'macOS Chrome',
      };
      final info = SessionInfo.fromJson(json);
      expect(info.expiry, now);
      expect(info.scopes, ['read', 'write']);
      expect(info.device, 'macOS Chrome');
      expect(info.toJson()['device'], 'macOS Chrome');
    });

    test('ActiveSession round-trips from json', () {
      final json = {
        'id': 'sess-123',
        'device_name': 'iPhone 15 Pro',
        'platform': 'ios',
        'is_current': true,
        'location': 'New York, NY',
      };
      final session = ActiveSession.fromJson(json);
      expect(session.id, 'sess-123');
      expect(session.deviceName, 'iPhone 15 Pro');
      expect(session.platform, 'ios');
      expect(session.isCurrent, isTrue);
      expect(session.location, 'New York, NY');
    });
  });

  group('SessionApiStub', () {
    late SessionApiStub stub;

    setUp(() {
      stub = SessionApiStub();
    });

    test('getSession returns canned SessionInfo', () async {
      final session = await stub.getSession();
      expect(session.device, 'Chrome on macOS');
      expect(session.scopes, ['read', 'write']);
    });

    test('listSessions returns canned sessions', () async {
      final sessions = await stub.listSessions();
      expect(sessions.length, 2);
      expect(sessions[0].id, 'session-1');
      expect(sessions[0].isCurrent, isTrue);
    });

    test('revokeSession removes session by id', () async {
      await stub.revokeSession('session-2');
      final sessions = await stub.listSessions();
      expect(sessions.length, 1);
      expect(sessions[0].id, 'session-1');
    });

    test('revokeAllSessions removes non-current sessions', () async {
      await stub.revokeAllSessions();
      final sessions = await stub.listSessions();
      expect(sessions.length, 1);
      expect(sessions[0].isCurrent, isTrue);
    });
  });
}
