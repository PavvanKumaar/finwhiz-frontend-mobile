// lib/core/storage/safe_secure_storage.dart
//
// flutter_secure_storage, made safe for local builds:
//  • On macOS it uses the login keychain instead of the data-protection
//    keychain, which needs a `keychain-access-groups` entitlement (and so a
//    signing team) — without it every call fails with -34018.
//  • If the platform keychain still refuses (unsigned build, missing
//    plugin in tests, ...), values are kept in memory for the app session
//    instead of crashing; the user just has to sign in again next launch.

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const FlutterSecureStorage appSecureStorage = FlutterSecureStorage(
  mOptions: MacOsOptions(useDataProtectionKeyChain: false),
);

class SafeSecureStorage {
  SafeSecureStorage(this._storage);

  final FlutterSecureStorage _storage;
  static final Map<String, String?> _memory = {};
  static bool _warned = false;

  void _fallback(Object e) {
    if (_warned) return;
    _warned = true;
    debugPrint(
        '[storage] secure storage unavailable ($e); keeping values in memory');
  }

  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key) ?? _memory[key];
    } catch (e) {
      _fallback(e);
      return _memory[key];
    }
  }

  Future<void> write(String key, String? value) async {
    try {
      await _storage.write(key: key, value: value);
      _memory.remove(key);
    } catch (e) {
      _fallback(e);
      _memory[key] = value;
    }
  }

  Future<void> delete(String key) async {
    _memory.remove(key);
    try {
      await _storage.delete(key: key);
    } catch (e) {
      _fallback(e);
    }
  }
}
