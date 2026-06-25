import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/tracker_models.dart';
import '../../core/providers/tracker_provider.dart';
import '../../shared/utils.dart';
import '../../shared/widgets/custom_app_bar.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  bool _isWeekly = true; // 1W selected by default

  @override
  Widget build(BuildContext context) {
    final tracker  = Provider.of<TrackerProvider>(context);
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      backgroundColor: TrackerColors.background,
      appBar: CustomAppBar(
        title: 'Asset Tracker',
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/add-asset'),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('ADD ASSET'),
            style: TextButton.styleFrom(
              foregroundColor: TrackerColors.primary,
              side: const BorderSide(color: TrackerColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              textStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Portfolio Card ───────────────────────────────────────────
            _PortfolioCard(
              totalValue: tracker.totalPortfolio,
              currency: currency,
              isWeekly: _isWeekly,
              weeklyData: tracker.weeklyData,
              onToggle: (v) => setState(() => _isWeekly = v),
            ),
            const SizedBox(height: 16),

            // ── Bento Grid: Active Loan + Safety Net ─────────────────────
            Row(
              children: [
                Expanded(
                  child: _BentoCard(
                    label: 'ACTIVE LOAN',
                    badge: 'DUE',
                    badgeColor: TrackerColors.tertiaryContainer,
                    badgeTextColor: TrackerColors.onTertiaryContainer,
                    value: currency.format(tracker.totalOutstanding),
                    subLabel: '',
                    onTap: () => context.push('/emi-payment'),
                    progressValue: null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BentoCard(
                    label: 'SAFETY NET',
                    badge: 'SAFE',
                    badgeColor: TrackerColors.secondaryContainer,
                    badgeTextColor: TrackerColors.onSecondaryContainer,
                    value: currency.format(tracker.emergencyFund.totalSaved),
                    subLabel:
                    '${(tracker.emergencyFund.progressRatio * 100).toStringAsFixed(0)}% of '
                        '\$${(tracker.emergencyFund.targetAmount / 1000).toStringAsFixed(0)}k Target',
                    progressValue: tracker.emergencyFund.progressRatio,
                    onTap: () => context.push('/emergency-fund'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Asset Allocation ─────────────────────────────────────────
            const Text(
              'Asset Allocation',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: TrackerColors.onSurface,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),
            ...tracker.assets.map(
                  (a) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _AssetTile(asset: a, currency: currency),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Portfolio Card
// ─────────────────────────────────────────────────────────────────────────────
class _PortfolioCard extends StatelessWidget {
  final double totalValue;
  final NumberFormat currency;
  final bool isWeekly;
  final List<double> weeklyData;
  final ValueChanged<bool> onToggle;

  const _PortfolioCard({
    required this.totalValue,
    required this.currency,
    required this.isWeekly,
    required this.weeklyData,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TrackerColors.surfaceLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TrackerColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STOCK & FD PORTFOLIO',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.0,
              color: TrackerColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            currency.format(totalValue),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: TrackerColors.onSurface,
              letterSpacing: -0.5,
            ),
          ),
          Row(
            children: const [
              Icon(Icons.trending_up, size: 16, color: TrackerColors.secondary),
              SizedBox(width: 4),
              Text(
                '+\$1,240.50 (1.02%) Today',
                style: TextStyle(
                  fontSize: 14,
                  color: TrackerColors.secondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 1W / 1M toggle
          Row(
            children: [
              _ToggleChip(
                label: '1W',
                selected: isWeekly,
                onTap: () => onToggle(true),
              ),
              const SizedBox(width: 8),
              _ToggleChip(
                label: '1M',
                selected: !isWeekly,
                onTap: () => onToggle(false),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bar chart
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(weeklyData.length, (i) {
                final isFocus = i == 4; // Friday highlighted
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: weeklyData[i],
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOutCubic,
                                decoration: BoxDecoration(
                                  color: isFocus
                                      ? TrackerColors.primaryContainer
                                      : TrackerColors.primaryContainer
                                      .withValues(alpha: 0.25 + weeklyData[i] * 0.3),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isFocus ? FontWeight.w700 : FontWeight.w400,
                            color: isFocus
                                ? TrackerColors.primaryContainer
                                : TrackerColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bento Card (Active Loan / Safety Net)
// ─────────────────────────────────────────────────────────────────────────────
class _BentoCard extends StatelessWidget {
  final String  label;
  final String  badge;
  final Color   badgeColor;
  final Color   badgeTextColor;
  final String  value;
  final String  subLabel;
  final double? progressValue;
  final VoidCallback onTap;

  const _BentoCard({
    required this.label,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.value,
    required this.subLabel,
    required this.onTap,
    required this.progressValue,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: TrackerColors.surfaceLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: TrackerColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.8,
                    color: TrackerColors.onSurfaceVariant,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: badgeTextColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: TrackerColors.onSurface,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subLabel,
              style: const TextStyle(
                fontSize: 11,
                color: TrackerColors.onSurfaceVariant,
              ),
            ),
            if (progressValue != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 5,
                  backgroundColor: TrackerColors.outlineVariant,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    TrackerColors.secondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Asset Tile
// ─────────────────────────────────────────────────────────────────────────────
class _AssetTile extends StatelessWidget {
  final AssetModel    asset;
  final NumberFormat currency;

  const _AssetTile({required this.asset, required this.currency});

  @override
  Widget build(BuildContext context) {
    final isPositive = asset.changePercent >= 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: TrackerColors.surfaceLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TrackerColors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _iconBg(asset.type),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(asset.type.icon, color: _iconColor(asset.type), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  asset.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: TrackerColors.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _subtitle(asset),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.4,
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
                currency.format(asset.currentValue),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: TrackerColors.onSurface,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${isPositive ? '+' : ''}${asset.changePercent.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isPositive ? TrackerColors.secondary : TrackerColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _subtitle(AssetModel a) {
    switch (a.type) {
      case AssetType.stock:
        return 'TECH · ${a.units} UNITS';
      case AssetType.fixedDeposit:
        final mat = a.maturityDate != null
            ? DateFormat('MMM yyyy').format(a.maturityDate!)
            : 'N/A';
        return 'MAT: $mat';
      case AssetType.crypto:
        return 'HIGH RISK · ${a.ticker ?? ''}';
      default:
        return a.type.label.toUpperCase();
    }
  }

  Color _iconBg(AssetType t) {
    switch (t) {
      case AssetType.stock:        return TrackerColors.primary.withValues(alpha: 0.10);
      case AssetType.fixedDeposit: return TrackerColors.surfaceHighest;
      case AssetType.crypto:       return TrackerColors.tertiaryContainer.withValues(alpha: 0.12);
      default:                     return TrackerColors.surfaceLow;
    }
  }

  Color _iconColor(AssetType t) {
    switch (t) {
      case AssetType.stock:        return TrackerColors.primary;
      case AssetType.fixedDeposit: return TrackerColors.onSurfaceVariant;
      case AssetType.crypto:       return TrackerColors.tertiaryContainer;
      default:                     return TrackerColors.primary;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Small helpers
// ─────────────────────────────────────────────────────────────────────────────
class _ToggleChip extends StatelessWidget {
  final String label;
  final bool   selected;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? TrackerColors.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? null
              : Border.all(color: TrackerColors.outlineVariant),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : TrackerColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}