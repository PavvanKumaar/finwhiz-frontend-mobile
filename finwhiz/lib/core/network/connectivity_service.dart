import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConnectivityServiceInterface {
  Stream<bool> get onlineStream;
  bool get isOnline;
}

class ConnectivityService implements ConnectivityServiceInterface {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity() {
    _init();
  }

  final Connectivity _connectivity;
  final _controller = StreamController<bool>.broadcast();
  bool _isOnline = true;

  @override
  bool get isOnline => _isOnline;

  @override
  Stream<bool> get onlineStream => _controller.stream;

  void _init() {
    _connectivity.onConnectivityChanged.listen((results) {
      _updateStatus(results);
    });
    _connectivity.checkConnectivity().then((results) {
      _updateStatus(results);
    });
  }

  void _updateStatus(List<ConnectivityResult> results) {
    final online = results.isNotEmpty && !results.contains(ConnectivityResult.none);
    if (_isOnline != online) {
      _isOnline = online;
      _controller.add(_isOnline);
    }
  }

  void dispose() {
    _controller.close();
  }
}

class FakeConnectivityService implements ConnectivityServiceInterface {
  FakeConnectivityService({bool initialOnline = true}) : _isOnline = initialOnline;

  bool _isOnline;
  final _controller = StreamController<bool>.broadcast();

  @override
  bool get isOnline => _isOnline;

  @override
  Stream<bool> get onlineStream => _controller.stream;

  void setOnline(bool online) {
    if (_isOnline != online) {
      _isOnline = online;
      _controller.add(_isOnline);
    }
  }

  void dispose() {
    _controller.close();
  }
}
