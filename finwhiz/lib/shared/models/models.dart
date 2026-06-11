import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Transaction Model
// ─────────────────────────────────────────────────────────────────────────────
enum TransactionType { income, expense }

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  final String id;
  final String title;
  final String category;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  String get formattedAmount {
    final prefix = type == TransactionType.income ? '+' : '-';
    return '$prefix\$${amount.toStringAsFixed(2)}';
  }

  static final List<Transaction> sampleData = [
    Transaction(
      id: '1',
      title: 'Starbucks',
      category: 'Food & Drink',
      amount: 5.40,
      type: TransactionType.expense,
      date: DateTime(2024, 10, 24),
      icon: Icons.coffee_outlined,
      iconBg: const Color(0xFFFFF7ED),
      iconColor: const Color(0xFFF97316),
    ),
    Transaction(
      id: '2',
      title: 'Apple Store',
      category: 'Electronics',
      amount: 120.00,
      type: TransactionType.expense,
      date: DateTime(2024, 10, 23),
      icon: Icons.devices_outlined,
      iconBg: const Color(0xFFEFF6FF),
      iconColor: const Color(0xFF2563EB),
    ),
    Transaction(
      id: '3',
      title: 'Freelance Payment',
      category: 'Salary',
      amount: 850.00,
      type: TransactionType.income,
      date: DateTime(2024, 10, 22),
      icon: Icons.work_outline,
      iconBg: const Color(0xFFF0FDF4),
      iconColor: const Color(0xFF16A34A),
    ),
    Transaction(
      id: '4',
      title: 'Netflix',
      category: 'Subscription',
      amount: 15.99,
      type: TransactionType.expense,
      date: DateTime(2024, 10, 21),
      icon: Icons.play_circle_outline,
      iconBg: const Color(0xFFFFF1F2),
      iconColor: const Color(0xFFE11D48),
    ),
    Transaction(
      id: '5',
      title: 'Uber',
      category: 'Transport',
      amount: 12.50,
      type: TransactionType.expense,
      date: DateTime(2024, 10, 20),
      icon: Icons.directions_car_outlined,
      iconBg: const Color(0xFFF0FDFA),
      iconColor: const Color(0xFF0D9488),
    ),
    Transaction(
      id: '6',
      title: 'Salary Credit',
      category: 'Income',
      amount: 4500.00,
      type: TransactionType.income,
      date: DateTime(2024, 10, 1),
      icon: Icons.account_balance_outlined,
      iconBg: const Color(0xFFF0FDF4),
      iconColor: const Color(0xFF16A34A),
    ),
  ];
}

// ─────────────────────────────────────────────────────────────────────────────
// Budget Category Model
// ─────────────────────────────────────────────────────────────────────────────
enum BudgetStatus { safe, warning, critical, exceeded }

class BudgetCategory {
  const BudgetCategory({
    required this.id,
    required this.name,
    required this.spent,
    required this.total,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String name;
  final double spent;
  final double total;
  final IconData icon;
  final Color accentColor;

  double get progress => (spent / total).clamp(0.0, 1.0);
  double get remaining => (total - spent).clamp(0.0, total);
  int get percentage => (progress * 100).round();

  BudgetStatus get status {
    if (progress >= 1.0) return BudgetStatus.exceeded;
    if (progress >= 0.9) return BudgetStatus.critical;
    if (progress >= 0.7) return BudgetStatus.warning;
    return BudgetStatus.safe;
  }

  static final List<BudgetCategory> sampleData = [
    BudgetCategory(
      id: '1',
      name: 'Food & Drink',
      spent: 1360,
      total: 2000,
      icon: Icons.restaurant_outlined,
      accentColor: const Color(0xFF2563EB),
    ),
    BudgetCategory(
      id: '2',
      name: 'Transport',
      spent: 225,
      total: 500,
      icon: Icons.directions_bus_outlined,
      accentColor: const Color(0xFF0D9488),
    ),
    BudgetCategory(
      id: '3',
      name: 'Shopping',
      spent: 920,
      total: 1000,
      icon: Icons.shopping_bag_outlined,
      accentColor: const Color(0xFF6366F1),
    ),
    BudgetCategory(
      id: '4',
      name: 'Bills',
      spent: 1500,
      total: 1500,
      icon: Icons.receipt_long_outlined,
      accentColor: const Color(0xFF64748B),
    ),
    BudgetCategory(
      id: '5',
      name: 'Entertainment',
      spent: 300,
      total: 1000,
      icon: Icons.movie_outlined,
      accentColor: const Color(0xFF9333EA),
    ),
  ];
}
