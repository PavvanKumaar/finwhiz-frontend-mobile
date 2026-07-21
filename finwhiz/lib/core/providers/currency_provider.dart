import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final String label;
  final int decimalDigits;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.label,
    this.decimalDigits = 2,
  });
}

const List<CurrencyOption> supportedCurrencies = [
  CurrencyOption(code: 'USD', symbol: '\$', label: 'US Dollar'),
  CurrencyOption(code: 'EUR', symbol: '€', label: 'Euro'),
  CurrencyOption(code: 'GBP', symbol: '£', label: 'British Pound'),
  CurrencyOption(code: 'INR', symbol: '₹', label: 'Indian Rupee'),
  CurrencyOption(code: 'JPY', symbol: '¥', label: 'Japanese Yen', decimalDigits: 0),
];

/// App-wide currency preference, persisted locally (display-only — the
/// backend always stores raw numeric amounts with no currency of its own).
class CurrencyProvider extends ChangeNotifier {
  static const _prefsKey = 'currency_code_v1';

  CurrencyOption _currency = supportedCurrencies.first;

  CurrencyProvider() {
    _load();
  }

  CurrencyOption get currency => _currency;
  String get symbol => _currency.symbol;

  NumberFormat get numberFormat => NumberFormat.currency(
        symbol: _currency.symbol,
        decimalDigits: _currency.decimalDigits,
      );

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey);
    if (code != null) {
      _currency = supportedCurrencies.firstWhere(
        (c) => c.code == code,
        orElse: () => supportedCurrencies.first,
      );
      notifyListeners();
    }
  }

  Future<void> setCurrency(CurrencyOption option) async {
    _currency = option;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, option.code);
  }
}
