import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/tracker_models.dart';
import '../../core/providers/currency_provider.dart';
import '../../core/providers/tracker_provider.dart';

class EmergencyFundScreen extends StatelessWidget {
  const EmergencyFundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracker  = Provider.of<TrackerProvider>(context);
    final fund     = tracker.emergencyFund;
    final currency = context.watch<CurrencyProvider>().numberFormat;

    return Scaffold(
      backgroundColor: TrackerColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: TrackerColors.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Emergency Fund',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: TrackerColors.onSurface,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: TrackerColors.onSurfaceVariant),
            onPressed: () {},
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: TrackerColors.outlineVariant),
        ),
      ),
      body: tracker.isLoading && fund.totalSaved == 0 && fund.contributions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero: Total Saved ────────────────────────────────────────
            _HeroSavedCard(fund: fund, currency: currency),
            const SizedBox(height: 12),

            // ── Runway + Quick Add row ───────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _RunwayCard(fund: fund),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAddCard(
                    onTap: () => context.push('/add-emergency-fund'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Contribution History ─────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Contribution History',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: TrackerColors.onSurface,
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: const Text(
                    'EXPORT CSV',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: TrackerColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: TrackerColors.outlineVariant),
              ),
              child: Column(
                children: List.generate(fund.contributions.length, (i) {
                  final c = fund.contributions[i];
                  final isLast = i == fund.contributions.length - 1;
                  return Column(
                    children: [
                      _ContributionRow(
                          contribution: c, currency: currency),
                      if (!isLast)
                        const Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: TrackerColors.outlineVariant),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero Saved Card
// ─────────────────────────────────────────────────────────────────────────────
class _HeroSavedCard extends StatelessWidget {
  final EmergencyFundModel fund;
  final NumberFormat       currency;

  const _HeroSavedCard({required this.fund, required this.currency});

  @override
  Widget build(BuildContext context) {
    final pct = (fund.progressRatio * 100).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TrackerColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.account_balance_wallet_outlined,
                      size: 16, color: TrackerColors.onSurfaceVariant),
                  SizedBox(width: 6),
                  Text(
                    'TOTAL SAVED',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                      color: TrackerColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.trending_up,
                      size: 14, color: TrackerColors.secondary),
                  const SizedBox(width: 4),
                  Text(
                    '${fund.growthPercent.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: TrackerColors.secondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(
                '\$',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: TrackerColors.onSurfaceVariant,
                ),
              ),
              Text(
                NumberFormat('#,##0.00').format(fund.totalSaved),
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: TrackerColors.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fund.progressRatio,
              minHeight: 8,
              backgroundColor: TrackerColors.surfaceHighest,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  TrackerColors.primary),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TARGET: ${currency.format(fund.targetAmount)}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: TrackerColors.onSurfaceVariant,
                ),
              ),
              Text(
                '${currency.format(fund.amountLeft)} LEFT',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: TrackerColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Runway Card
// ─────────────────────────────────────────────────────────────────────────────
class _RunwayCard extends StatelessWidget {
  final EmergencyFundModel fund;

  const _RunwayCard({required this.fund});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TrackerColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.schedule_outlined,
                  size: 16, color: TrackerColors.onSurfaceVariant),
              SizedBox(width: 6),
              Text(
                'RUNWAY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                  color: TrackerColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${fund.monthsCovered.toStringAsFixed(1)} Months',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: TrackerColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Target: 12.0m',
            style: TextStyle(
              fontSize: 10,
              color: TrackerColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick Add Card
// ─────────────────────────────────────────────────────────────────────────────
class _QuickAddCard extends StatelessWidget {
  final VoidCallback onTap;

  const _QuickAddCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: TrackerColors.outline,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                Icon(Icons.add_circle_outline,
                    size: 16, color: TrackerColors.primary),
                SizedBox(width: 6),
                Text(
                  'QUICK ADD',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: TrackerColors.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Deposit funds\ninstantly',
              style: TextStyle(
                fontSize: 11,
                color: TrackerColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contribution Row
// ─────────────────────────────────────────────────────────────────────────────
class _ContributionRow extends StatelessWidget {
  final ContributionModel contribution;
  final NumberFormat      currency;

  const _ContributionRow(
      {required this.contribution, required this.currency});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: TrackerColors.surfaceContainer,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: TrackerColors.outlineVariant),
            ),
            child: Icon(contribution.icon,
                color: TrackerColors.onSurfaceVariant, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contribution.source,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: TrackerColors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMM dd • hh:mm a').format(contribution.date),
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
                '+${currency.format(contribution.amount)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: TrackerColors.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: TrackerColors.surfaceLow,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: TrackerColors.outlineVariant),
                ),
                child: const Text(
                  'SETTLED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: TrackerColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}