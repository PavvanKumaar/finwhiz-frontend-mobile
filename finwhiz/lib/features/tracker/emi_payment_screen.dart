import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/models/tracker_models.dart';
import '../../core/providers/tracker_provider.dart';
import '../../shared/utils.dart';
import 'package:go_router/go_router.dart';
class EmiPaymentScreen extends StatelessWidget {
  const EmiPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracker  = Provider.of<TrackerProvider>(context);
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    // Payment progress: average of all loans' term progress
    final avgProgress = tracker.loans.isEmpty
        ? 0.0
        : tracker.loans
        .map((l) => l.progressRatio)
        .reduce((a, b) => a + b) /
        tracker.loans.length;

    return Scaffold(
      backgroundColor: TrackerColors.background,
      appBar: AppBar(
        backgroundColor: TrackerColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: TrackerColors.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Loan Management',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: TrackerColors.primary,
          ),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: TrackerColors.outlineVariant,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Summary ─────────────────────────────────────────────
            _DebtSummaryCard(
              totalPayable: tracker.totalOutstanding,
              progressRatio: avgProgress,
              currency: currency,
            ),
            const SizedBox(height: 24),

            // ── Active EMIs header ────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Active EMIs',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: TrackerColors.onSurface,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push('/add-emi'),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('ADD NEW'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: TrackerColors.primary,
                    side: const BorderSide(color: TrackerColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // ── Loan Cards ────────────────────────────────────────────────
            ...tracker.loans.map(
                  (loan) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _LoanCard(loan: loan, currency: currency),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Debt Summary Card
// ─────────────────────────────────────────────────────────────────────────────
class _DebtSummaryCard extends StatelessWidget {
  final double       totalPayable;
  final double       progressRatio;
  final NumberFormat currency;

  const _DebtSummaryCard({
    required this.totalPayable,
    required this.progressRatio,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (progressRatio * 100).toStringAsFixed(0);
    final monthLabel = DateFormat('MMM yyyy').format(DateTime.now());

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TrackerColors.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TrackerColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DEBT SUMMARY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.0,
                      color: TrackerColors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'TOTAL PAYABLE',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: TrackerColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: TrackerColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: TrackerColors.outlineVariant),
                ),
                child: Text(
                  monthLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: TrackerColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            currency.format(totalPayable),
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w700,
              color: TrackerColors.onSurface,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PAYMENT PROGRESS',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  color: TrackerColors.onSurfaceVariant,
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: TrackerColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$percent% COMPLETED',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: TrackerColors.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progressRatio,
              minHeight: 10,
              backgroundColor: TrackerColors.surfaceHighest,
              valueColor: const AlwaysStoppedAnimation<Color>(
                TrackerColors.primaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual Loan Card
// ─────────────────────────────────────────────────────────────────────────────
class _LoanCard extends StatelessWidget {
  final LoanModel    loan;
  final NumberFormat currency;

  const _LoanCard({required this.loan, required this.currency});

  @override
  Widget build(BuildContext context) {
    final daysLeft = loan.daysUntilDue;
    final String statusLabel;
    final Color statusBg;
    final Color statusFg;

    if (loan.isPaid) {
      statusLabel = 'PAID ${DateFormat('MMM dd').format(loan.nextDueDate).toUpperCase()}';
      statusBg = TrackerColors.secondaryContainer;
      statusFg = TrackerColors.onSecondaryContainer;
    } else if (daysLeft <= 0) {
      statusLabel = 'OVERDUE';
      statusBg = TrackerColors.error.withValues(alpha: 0.15);
      statusFg = TrackerColors.error;
    } else {
      statusLabel = 'DUE IN ${daysLeft}D';
      statusBg = TrackerColors.tertiaryContainer;
      statusFg = TrackerColors.onTertiaryContainer;
    }

    // Icon color based on index
    final iconBg    = loan.icon == Icons.home_outlined
        ? TrackerColors.primary.withValues(alpha: 0.10)
        : TrackerColors.tertiaryContainer.withValues(alpha: 0.12);
    final iconColor = loan.icon == Icons.home_outlined
        ? TrackerColors.primary
        : TrackerColors.tertiaryContainer;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TrackerColors.surfaceLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TrackerColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: icon + name + amount + badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(loan.icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: TrackerColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${loan.institution} · ${loan.loanId}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: TrackerColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currency.format(loan.emiAmount),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: TrackerColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: statusFg,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(
              height: 1, color: TrackerColors.outlineVariant),
          const SizedBox(height: 14),

          // Stats row
          Row(
            children: [
              _StatChip(
                label: 'REMAINING',
                value: '\$${_compact(loan.remainingBalance)}',
              ),
              const SizedBox(width: 24),
              _StatChip(
                label: 'RATE',
                value: '${loan.interestRate}%',
              ),
              const SizedBox(width: 24),
              _StatChip(
                label: 'TERM',
                value: '${loan.termPaid}/${loan.termTotal}m',
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _compact(double v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.6,
            color: TrackerColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: TrackerColors.onSurface,
          ),
        ),
      ],
    );
  }
}