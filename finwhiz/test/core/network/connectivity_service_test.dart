import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwhiz/core/models/app_error.dart';
import 'package:finwhiz/core/network/api_client.dart';
import 'package:finwhiz/core/network/connectivity_service.dart';

void main() {
  group('ConnectivityService and OfflineError mapping', () {
    test('FakeConnectivityService toggles online/offline state', () async {
      final fake = FakeConnectivityService(initialOnline: true);
      expect(fake.isOnline, isTrue);

      final streamEvents = <bool>[];
      final sub = fake.onlineStream.listen(streamEvents.add);

      fake.setOnline(false);
      await Future.delayed(Duration.zero);
      expect(fake.isOnline, isFalse);
      expect(streamEvents, [false]);

      fake.setOnline(true);
      await Future.delayed(Duration.zero);
      expect(fake.isOnline, isTrue);
      expect(streamEvents, [false, true]);

      await sub.cancel();
      fake.dispose();
    });

    test('OfflineError wrapped in DioException maps to OfflineError, not NetworkError', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.unknown,
        error: const OfflineError('No internet connection'),
      );

      final appError = mapDioError(dioException);
      expect(appError, isA<OfflineError>());
      expect(appError.isRetryable, isTrue);
      expect(appError.userMessage, 'No internet connection');
    });
  });
}
