import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/transactions/data/transaction_api.dart';
import '../models/transaction_model.dart';

/// A budget target the user has set for a category, joined against real
/// spend computed from this month's transactions. The backend has no
/// budget API, so targets are persisted locally (SharedPreferences) while
/// `spent` always reflects real transaction data.
class BudgetCategoryView {
  final String name;
  final double spent;
  final double total;

  BudgetCategoryView({required this.name, required this.spent, required this.total});

  double get percentage => total == 0 ? 0 : spent / total;
}

class FinanceProvider extends ChangeNotifier {
  FinanceProvider({TransactionApi? transactionApi})
      : _api = transactionApi ?? TransactionApi();

  final TransactionApi _api;
  static const _budgetLimitsPrefsKey = 'budget_limits_v1';

  List<TransactionModel> _transactions = [];
  List<String> _categories = [];
  Map<String, double> _budgetLimits = {};

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<TransactionModel> get recentTransactions => List.unmodifiable(_transactions);
  List<String> get categories => List.unmodifiable(_categories);

  /// No backend "balance" endpoint exists — balance is the net sum of
  /// every transaction's signed amount.
  double get balance =>
      _transactions.fold(0.0, (sum, tx) => sum + tx.signedAmount);

  double get spentThisMonth {
    final now = DateTime.now();
    return _transactions
        .where((tx) =>
            tx.debitCredit == 'debit' &&
            tx.date.year == now.year &&
            tx.date.month == now.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  List<BudgetCategoryView> get budgets {
    final now = DateTime.now();
    final spentByCategory = <String, double>{};
    for (final tx in _transactions) {
      if (tx.debitCredit != 'debit') continue;
      if (tx.date.year != now.year || tx.date.month != now.month) continue;
      spentByCategory[tx.category] = (spentByCategory[tx.category] ?? 0) + tx.amount;
    }
    return _budgetLimits.entries
        .map((e) => BudgetCategoryView(
              name: e.key,
              spent: spentByCategory[e.key] ?? 0.0,
              total: e.value,
            ))
        .toList();
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getTransactions(),
        _api.getCategories(),
      ]);
      _transactions = results[0] as List<TransactionModel>;
      _categories = results[1] as List<String>;
      await _loadBudgetLimits();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final created = await _api.createTransaction(transaction);
    _transactions.insert(0, created);
    notifyListeners();
  }

  Future<void> setBudgetLimit(String category, double limit) async {
    _budgetLimits[category] = limit;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_budgetLimitsPrefsKey, jsonEncode(_budgetLimits));
  }

  Future<void> _loadBudgetLimits() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_budgetLimitsPrefsKey);
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _budgetLimits = decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
    } else if (_budgetLimits.isEmpty) {
      // Sensible starter defaults so the Budget screen isn't empty on
      // first run, before the user configures real targets.
      _budgetLimits = {
        'Food & Dining': 800,
        'Groceries': 500,
        'Entertainment': 300,
      };
    }
  }
}
