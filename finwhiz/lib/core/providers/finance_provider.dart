import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final IconData icon;
  final Color color;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.icon,
    required this.color,
  });
}

class Asset {
  final String name;
  final String type;
  final double value;
  final double changePercentage;
  final IconData icon;

  Asset({
    required this.name,
    required this.type,
    required this.value,
    required this.changePercentage,
    required this.icon,
  });
}

class BudgetCategory {
  final String name;
  final double spent;
  final double total;
  final IconData icon;
  final Color color;

  BudgetCategory({
    required this.name,
    required this.spent,
    required this.total,
    required this.icon,
    required this.color,
  });

  double get percentage => spent / total;
}

class FinanceProvider extends ChangeNotifier {
  double _balance = 12450.00;
  double _spentThisMonth = 3120.50;
  
  double get balance => _balance;
  double get spentThisMonth => _spentThisMonth;

  final List<Transaction> _transactions = [
    Transaction(
      id: 't1',
      title: 'Starbucks Coffee',
      amount: -5.40,
      date: DateTime.now(),
      category: 'Food & Dining',
      icon: Icons.restaurant,
      color: Colors.orange.shade100,
    ),
    Transaction(
      id: 't2',
      title: 'Apple Store',
      amount: -120.00,
      date: DateTime.now().subtract(const Duration(days: 1)),
      category: 'Shopping',
      icon: Icons.shopping_bag,
      color: Colors.blue.shade100,
    ),
    Transaction(
      id: 't3',
      title: 'Freelance Payment',
      amount: 850.00,
      date: DateTime.now().subtract(const Duration(days: 3)),
      category: 'Income',
      icon: Icons.account_balance_wallet,
      color: Colors.green.shade100,
    ),
  ];

  List<Transaction> get recentTransactions => [..._transactions];

  final List<Asset> _assets = [
    Asset(name: 'AAPL Stock', type: 'Tech Sector', value: 45230.00, changePercentage: 2.4, icon: Icons.apple),
    Asset(name: 'Chase Fixed Deposit', type: 'Matures in 120 Days', value: 50000.00, changePercentage: 5.5, icon: Icons.account_balance),
    Asset(name: 'Crypto Portfolio', type: 'High Risk', value: 29362.00, changePercentage: -1.2, icon: Icons.currency_bitcoin),
  ];

  List<Asset> get assets => [..._assets];

  final List<BudgetCategory> _budgets = [
    BudgetCategory(name: 'Food & Dining', spent: 600, total: 800, icon: Icons.restaurant, color: Colors.blue),
    BudgetCategory(name: 'Groceries', spent: 200, total: 500, icon: Icons.shopping_cart, color: Colors.teal),
    BudgetCategory(name: 'Entertainment', spent: 285, total: 300, icon: Icons.movie, color: Colors.red),
  ];

  List<BudgetCategory> get budgets => [..._budgets];

  void addTransaction(Transaction transaction) {
    _transactions.insert(0, transaction);
    _balance += transaction.amount;
    
    if (transaction.amount < 0) {
      _spentThisMonth += transaction.amount.abs();
      
      // Update budget if matching category exists
      final index = _budgets.indexWhere((b) => b.name == transaction.category);
      if (index != -1) {
        final existing = _budgets[index];
        _budgets[index] = BudgetCategory(
          name: existing.name,
          spent: existing.spent + transaction.amount.abs(),
          total: existing.total,
          icon: existing.icon,
          color: existing.color,
        );
      }
    }
    
    notifyListeners();
  }
}
