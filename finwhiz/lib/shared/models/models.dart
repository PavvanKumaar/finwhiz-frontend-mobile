import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum TransactionType { income, expense }

class Transaction {
  const Transaction({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
  });

  final String title;
  final String subtitle;
  final double amount;
  final TransactionType type;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  String get formattedAmount {
    final sign = type == TransactionType.income ? '+' : '-';
    return '$sign\$${amount.toStringAsFixed(2)}';
  }
}

class BudgetCategory {
  const BudgetCategory({
    required this.name,
    required this.spent,
    required this.total,
    required this.icon,
    required this.color,
  });

  final String name;
  final double spent;
  final double total;
  final IconData icon;
  final Color color;

  double get progress => (spent / total).clamp(0, 1).toDouble();
  int get percent => (progress * 100).round();
  double get remaining => (total - spent).clamp(0, total).toDouble();
}

class AssetItem {
  const AssetItem({
    required this.name,
    required this.value,
    required this.note,
    required this.icon,
    required this.color,
  });

  final String name;
  final String value;
  final String note;
  final IconData icon;
  final Color color;
}

abstract final class DemoData {
  static const transactions = [
    Transaction(
      title: 'Starbucks Coffee',
      subtitle: 'Today, 09:41 AM',
      amount: 5.40,
      type: TransactionType.expense,
      icon: Icons.restaurant,
      iconColor: AppColors.warning,
      iconBackground: AppColors.warningPale,
    ),
    Transaction(
      title: 'Apple Store',
      subtitle: 'Yesterday, 04:20 PM',
      amount: 120.00,
      type: TransactionType.expense,
      icon: Icons.shopping_bag,
      iconColor: AppColors.primary,
      iconBackground: AppColors.primaryPale,
    ),
    Transaction(
      title: 'Freelance Payment',
      subtitle: 'Oct 24, 11:00 AM',
      amount: 850.00,
      type: TransactionType.income,
      icon: Icons.payments,
      iconColor: AppColors.income,
      iconBackground: Color(0xFFEAFBF2),
    ),
    Transaction(
      title: 'Netflix Subscription',
      subtitle: 'Oct 21',
      amount: 15.99,
      type: TransactionType.expense,
      icon: Icons.subscriptions,
      iconColor: AppColors.expense,
      iconBackground: AppColors.dangerPale,
    ),
  ];

  static const budgets = [
    BudgetCategory(
      name: 'Food & Dining',
      spent: 600,
      total: 800,
      icon: Icons.restaurant,
      color: AppColors.primary,
    ),
    BudgetCategory(
      name: 'Groceries',
      spent: 200,
      total: 500,
      icon: Icons.shopping_cart,
      color: AppColors.secondaryDark,
    ),
    BudgetCategory(
      name: 'Entertainment',
      spent: 285,
      total: 300,
      icon: Icons.movie,
      color: AppColors.expense,
    ),
    BudgetCategory(
      name: 'Shopping',
      spent: 920,
      total: 1000,
      icon: Icons.shopping_bag,
      color: AppColors.lavender,
    ),
    BudgetCategory(
      name: 'Bills',
      spent: 1500,
      total: 1500,
      icon: Icons.receipt_long,
      color: AppColors.slate,
    ),
  ];

  static const assets = [
    AssetItem(
      name: 'AAPL Stock',
      value: '\$45,230.00',
      note: '+2.4%',
      icon: Icons.account_balance_wallet,
      color: AppColors.secondaryDark,
    ),
    AssetItem(
      name: 'Chase Fixed Deposit',
      value: '\$50,000.00',
      note: '5.5% APY',
      icon: Icons.account_balance,
      color: AppColors.primary,
    ),
    AssetItem(
      name: 'Crypto Portfolio',
      value: '\$29,362.00',
      note: '-1.2%',
      icon: Icons.currency_bitcoin,
      color: AppColors.warning,
    ),
  ];
}
