import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens — Stitch "Systematic Clarity" brand palette
//   Primary   #2563EB  (brand blue)
//   Secondary #14B8A6  (brand teal)
//   Tertiary  #BC4800  (brand orange)
//   Neutral   #757681
// ─────────────────────────────────────────────────────────────────────────────
class TrackerColors {
  TrackerColors._();

  // ── Brand primaries ────────────────────────────────────────────────────────
  static const Color primary           = Color(0xFF2563EB); // #2563EB ✓
  static const Color primaryContainer  = Color(0xFF1D4ED8); // darker shade for pressed/containers
  static const Color onPrimary         = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFFEEEFFF);

  // ── Brand secondary (teal) ─────────────────────────────────────────────────
  static const Color secondary           = Color(0xFF14B8A6); // #14B8A6 ✓
  static const Color secondaryContainer  = Color(0xFF99F6E4); // light teal tint
  static const Color onSecondaryContainer = Color(0xFF005048);

  // ── Brand tertiary (orange) ────────────────────────────────────────────────
  static const Color tertiary            = Color(0xFFBC4800); // #BC4800 ✓
  static const Color tertiaryContainer   = Color(0xFFBC4800);
  static const Color onTertiaryContainer = Color(0xFFFFEDE6);

  // ── Neutrals (#757681 base) ────────────────────────────────────────────────
  static const Color outline           = Color(0xFF757681); // #757681 ✓
  static const Color outlineVariant    = Color(0xFFC3C6D7);
  static const Color onSurface        = Color(0xFF191B24);
  static const Color onSurfaceVariant  = Color(0xFF434655);

  // ── Surfaces ───────────────────────────────────────────────────────────────
  static const Color background        = Color(0xFFFAF8FF);
  static const Color surfaceLowest     = Color(0xFFFFFFFF);
  static const Color surfaceLow        = Color(0xFFF3F2FF);
  static const Color surfaceContainer  = Color(0xFFEDEDF9);
  static const Color surfaceHigh       = Color(0xFFE7E7F4);
  static const Color surfaceHighest    = Color(0xFFE2E1EE);

  // ── Error ──────────────────────────────────────────────────────────────────
  static const Color error             = Color(0xFFBA1A1A);
  static const Color errorContainer    = Color(0xFFFFDAD6);
}

// ─────────────────────────────────────────────────────────────────────────────
// Enums
// ─────────────────────────────────────────────────────────────────────────────
enum AssetType { stock, fixedDeposit, crypto, property, bonds }

extension AssetTypeX on AssetType {
  String get label {
    switch (this) {
      case AssetType.stock:        return 'Stock';
      case AssetType.fixedDeposit: return 'Fixed Deposit';
      case AssetType.crypto:       return 'Crypto';
      case AssetType.property:     return 'Property';
      case AssetType.bonds:        return 'Bonds';
    }
  }

  IconData get icon {
    switch (this) {
      case AssetType.stock:        return Icons.candlestick_chart;
      case AssetType.fixedDeposit: return Icons.account_balance;
      case AssetType.crypto:       return Icons.currency_bitcoin;
      case AssetType.property:     return Icons.home;
      case AssetType.bonds:        return Icons.receipt_long;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Loan / EMI model
// ─────────────────────────────────────────────────────────────────────────────
class LoanModel {
  final String id;
  final String name;
  final String institution;
  final String loanId;
  final double emiAmount;
  final double remainingBalance;
  final double totalLoan;
  final double interestRate;
  final int termPaid;   // months already paid
  final int termTotal;  // total loan months
  final DateTime nextDueDate;
  final bool isPaid;    // current month EMI status
  final IconData icon;

  const LoanModel({
    required this.id,
    required this.name,
    required this.institution,
    required this.loanId,
    required this.emiAmount,
    required this.remainingBalance,
    required this.totalLoan,
    required this.interestRate,
    required this.termPaid,
    required this.termTotal,
    required this.nextDueDate,
    required this.isPaid,
    required this.icon,
  });

  double get progressRatio => (termPaid / termTotal).clamp(0.0, 1.0);
  int    get termRemaining  => termTotal - termPaid;

  /// Days until / since next due date
  int get daysUntilDue => nextDueDate.difference(DateTime.now()).inDays;
}

// ─────────────────────────────────────────────────────────────────────────────
// Emergency Fund models
// ─────────────────────────────────────────────────────────────────────────────
class ContributionModel {
  final String   id;
  final String   source;
  final double   amount;
  final DateTime date;
  final IconData icon;

  const ContributionModel({
    required this.id,
    required this.source,
    required this.amount,
    required this.date,
    required this.icon,
  });
}

class EmergencyFundModel {
  final double                 totalSaved;
  final double                 targetAmount;
  final double                 monthlyExpense;
  final List<ContributionModel> contributions;

  const EmergencyFundModel({
    required this.totalSaved,
    required this.targetAmount,
    required this.monthlyExpense,
    required this.contributions,
  });

  double get progressRatio  => (totalSaved / targetAmount).clamp(0.0, 1.0);
  double get monthsCovered  => monthlyExpense > 0 ? totalSaved / monthlyExpense : 0;
  double get amountLeft     => (targetAmount - totalSaved).clamp(0, double.infinity);
  double get growthPercent  {
    // Simplified: assume base was ~15 % of target
    final base = targetAmount * 0.15;
    return base > 0 ? ((totalSaved - base) / base * 100) : 0;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Asset model
// ─────────────────────────────────────────────────────────────────────────────
class AssetModel {
  final String    id;
  final String    name;
  final AssetType type;
  final double    currentValue;
  final String    institution;
  final double    changePercent;
  final DateTime? maturityDate;
  final String?   ticker;
  final int?      units;

  const AssetModel({
    required this.id,
    required this.name,
    required this.type,
    required this.currentValue,
    required this.institution,
    required this.changePercent,
    this.maturityDate,
    this.ticker,
    this.units,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Placeholder stock-API service
// ─────────────────────────────────────────────────────────────────────────────
class StockApiService {
  StockApiService._();

  /// Simulates a network call; swap for real API later.
  static Future<Map<String, double>> fetchPrices(List<String> tickers) async {
    await Future.delayed(const Duration(milliseconds: 800));
    return {
      'AAPL': 189.5,
      'GOOGL': 175.2,
      'MSFT': 415.8,
      'BTC':  67300.0,
    };
  }
}