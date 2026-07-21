import 'package:flutter/material.dart';

/// Maps a transaction category name (as returned by the backend's
/// `/transactions/categories`) to a display icon/color. Backend categories
/// are not guaranteed to match this list exactly, so an unknown category
/// falls back to a neutral default rather than throwing.
const Map<String, IconData> _categoryIcons = {
  'Food & Dining': Icons.restaurant,
  'Groceries': Icons.shopping_cart,
  'Entertainment': Icons.movie,
  'Shopping': Icons.shopping_bag,
  'Income': Icons.account_balance_wallet,
  'Transportation': Icons.directions_car,
  'Travel': Icons.flight,
  'Utilities': Icons.bolt,
  'Rent': Icons.home,
  'Healthcare': Icons.local_hospital,
  'Education': Icons.school,
  'Subscriptions': Icons.subscriptions,
  'Investments': Icons.trending_up,
  'Salary': Icons.payments,
  'Transfer': Icons.swap_horiz,
};

const Map<String, Color> _categoryColors = {
  'Food & Dining': Color(0xFFFFE0B2),
  'Groceries': Color(0xFFB2DFDB),
  'Entertainment': Color(0xFFFFCDD2),
  'Shopping': Color(0xFFBBDEFB),
  'Income': Color(0xFFC8E6C9),
  'Transportation': Color(0xFFD1C4E9),
  'Travel': Color(0xFFB3E5FC),
  'Utilities': Color(0xFFFFF9C4),
  'Rent': Color(0xFFD7CCC8),
  'Healthcare': Color(0xFFF8BBD0),
  'Education': Color(0xFFC5CAE9),
  'Subscriptions': Color(0xFFE1BEE7),
  'Investments': Color(0xFFA5D6A7),
  'Salary': Color(0xFFA5D6A7),
  'Transfer': Color(0xFFCFD8DC),
};

IconData categoryIcon(String category) => _categoryIcons[category] ?? Icons.receipt_long;

Color categoryColor(String category) => _categoryColors[category] ?? const Color(0xFFE0E0E0);
