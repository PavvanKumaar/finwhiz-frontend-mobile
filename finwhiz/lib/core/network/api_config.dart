import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

/// Base URLs for the FinWhiz backend services.
///
/// The Android emulator can't reach the host machine via `localhost`, so it
/// needs the special `10.0.2.2` alias; every other target we run against
/// (Windows/macOS/Linux desktop, Chrome/Edge web, iOS simulator) reaches the
/// host directly via `localhost`. Override at build/run time for a physical
/// device, e.g.:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.23:8001
class ApiConfig {
  static String get _hostAlias =>
      (!kIsWeb && Platform.isAndroid) ? '10.0.2.2' : 'localhost';

  static String get backendBaseUrl => const String.fromEnvironment(
        'API_BASE_URL',
      ).isNotEmpty
      ? const String.fromEnvironment('API_BASE_URL')
      : 'http://$_hostAlias:8001';

  static String get chatbotBaseUrl => const String.fromEnvironment(
        'CHATBOT_BASE_URL',
      ).isNotEmpty
      ? const String.fromEnvironment('CHATBOT_BASE_URL')
      : 'http://$_hostAlias:8003';

  static String get dataMiningBaseUrl => const String.fromEnvironment(
        'DATA_MINING_BASE_URL',
      ).isNotEmpty
      ? const String.fromEnvironment('DATA_MINING_BASE_URL')
      : 'http://$_hostAlias:8005';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// `ws://`/`wss://` form of [backendBaseUrl], for the live
  /// category-classifier websocket.
  static String get backendWsUrl =>
      backendBaseUrl.replaceFirst(RegExp(r'^http'), 'ws');
}
