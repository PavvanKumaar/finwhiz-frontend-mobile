import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/network/api_config.dart';

class CategoryPrediction {
  final String? category;
  final double confidence;

  const CategoryPrediction({required this.category, required this.confidence});

  factory CategoryPrediction.fromJson(Map<String, dynamic> json) {
    return CategoryPrediction(
      category: json['category'] as String?,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Wraps the backend's `ws://.../ws/classify-category` — a stateful
/// connection the caller keeps open and sends one JSON frame per keystroke
/// (debounced), receiving a category suggestion after each frame. Unlike
/// the REST endpoints, this one is unauthenticated on the backend.
class CategoryClassifierClient {
  WebSocketChannel? _channel;
  StreamController<CategoryPrediction>? _controller;
  Timer? _debounce;

  Stream<CategoryPrediction> get predictions =>
      (_controller ??= StreamController<CategoryPrediction>.broadcast()).stream;

  void connect() {
    if (_channel != null) return;
    _channel = WebSocketChannel.connect(Uri.parse('${ApiConfig.backendWsUrl}/ws/classify-category'));
    _channel!.stream.listen(
      (raw) {
        try {
          final json = jsonDecode(raw as String) as Map<String, dynamic>;
          if (json['error'] != null) return;
          _controller?.add(CategoryPrediction.fromJson(json));
        } catch (_) {
          // Malformed frame — ignore, the suggestion is best-effort.
        }
      },
      onError: (_) {},
      cancelOnError: false,
    );
  }

  /// Debounced so a fast typist doesn't send a frame per keystroke.
  void classifyDebounced({
    required String paidTo,
    String eventName = '',
    String notes = '',
    required String debitCredit,
    required double amount,
  }) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final channel = _channel;
      if (channel == null) return;
      channel.sink.add(jsonEncode({
        'paid_to': paidTo,
        'event_name': eventName,
        'notes': notes,
        'debit_credit': debitCredit,
        'amount': amount,
      }));
    });
  }

  void dispose() {
    _debounce?.cancel();
    _channel?.sink.close();
    _controller?.close();
    _channel = null;
    _controller = null;
  }
}
