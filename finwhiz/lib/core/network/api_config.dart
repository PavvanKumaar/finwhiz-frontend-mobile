/// Base URLs for the FinWhiz backend services.
///
/// Defaults target the Android emulator's alias for the host machine
/// (10.0.2.2). Override at build/run time for a physical device, e.g.:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.23:8001
class ApiConfig {
  static const String backendBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8001',
  );

  static const String chatbotBaseUrl = String.fromEnvironment(
    'CHATBOT_BASE_URL',
    defaultValue: 'http://10.0.2.2:8003',
  );

  static const String dataMiningBaseUrl = String.fromEnvironment(
    'DATA_MINING_BASE_URL',
    defaultValue: 'http://10.0.2.2:8005',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  /// `ws://`/`wss://` form of [backendBaseUrl], for the live
  /// category-classifier websocket.
  static String get backendWsUrl =>
      backendBaseUrl.replaceFirst(RegExp(r'^http'), 'ws');
}
