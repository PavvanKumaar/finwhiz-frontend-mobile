import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _touchedIndex = -1;

  static const _weeklyData = [320.0, 480.0, 650.0, 290.0, 510.0, 380.0, 240.0];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static const _categories = [
    _Category('Food & Drink', 32, Color(0xFF2563EB)),
    _Category('Shopping',     27, Color(0xFF6366F1)),
    _Category('Transport',    18, Color(0xFF0D9488)),
    _Category('Bills',        15, Color(0xFF94A3B8)),
    _Category('Other',         8, Color(0xFFCBD5E1)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── App Bar ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Analytics', style: AppTextStyles.headlineLgMobile()),
                    _MonthSelector(),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 16),

                  // ── Weekly Bar Chart ───────────────────────────────────
                  FinancialCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Weekly Spending', style: AppTextStyles.titleLg()),
                        const SizedBox(height: 4),
                        Text('Oct 21 – Oct 27, 2024',
                            style: AppTextStyles.bodyMd()),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 180,
                          child: _WeeklyBarChart(data: _weeklyData, days: _days),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── KPI Summary ────────────────────────────────────────
                  FinancialCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _KpiRow(
                          label: 'Total Spent',
                          value: '\$4,250.00',
                          badge: StatusBadge.warning('+12% vs last month'),
                        ),
                        const Divider(height: 1, color: AppColors.divider),
                        _KpiRow(
                          label: 'Average / Day',
                          value: '\$607.14',
                          badge: StatusBadge.positive('On track'),
                        ),
                        const Divider(height: 1, color: AppColors.divider),
                        _KpiRow(
                          label: 'Largest Expense',
                          value: '\$850.00',
                          badge: StatusBadge.info('Salary category'),
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Spending by Category ───────────────────────────────
                  SectionHeader(title: 'Spending by Category'),
                  const SizedBox(height: 12),

                  FinancialCard(
                    child: Column(
                      children: [
                        // Donut + Legend row
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: _DonutChart(categories: _categories),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: _categories.map((c) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10, height: 10,
                                        decoration: BoxDecoration(
                                          color: c.color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(c.name, style: AppTextStyles.bodyMd()),
                                      ),
                                      Text('${c.percent}%',
                                          style: AppTextStyles.bodyMdSemiBold()),
                                    ],
                                  ),
                                )).toList(),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        const Divider(height: 1, color: AppColors.divider),
                        const SizedBox(height: 16),

                        // Per-category progress bars
                        ..._categories.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(c.name, style: AppTextStyles.bodyMdSemiBold()),
                                    Text('${c.percent}%', style: AppTextStyles.labelMd()),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0, end: c.percent / 100),
                                    duration: const Duration(milliseconds: 900),
                                    curve: Curves.easeOut,
                                    builder: (_, v, __) => LinearProgressIndicator(
                                      value: v,
                                      minHeight: 7,
                                      backgroundColor: const Color(0xFFE2E8F0),
                                      valueColor: AlwaysStoppedAnimation<Color>(c.color),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Month Selector widget
// ─────────────────────────────────────────────────────────────────────────────
class _MonthSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.chevron_left, size: 18, color: AppColors.outline),
          const SizedBox(width: 4),
          Text('October 2024', style: AppTextStyles.bodyMdSemiBold()),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, size: 18, color: AppColors.outline),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Weekly Bar Chart
// ─────────────────────────────────────────────────────────────────────────────
class _WeeklyBarChart extends StatelessWidget {
  const _WeeklyBarChart({required this.data, required this.days});
  final List<double> data;
  final List<String> days;

  @override
  Widget build(BuildContext context) {
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final peakIdx = data.indexOf(maxVal);

    return BarChart(
      BarChartData(
        maxY: maxVal * 1.25,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, _, rod, __) => BarTooltipItem(
              '\$${rod.toY.toStringAsFixed(0)}',
              const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= days.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    days[idx],
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      color: AppColors.outline,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: Color(0xFFE2E8F0), strokeWidth: 1,
          ),
        ),
        barGroups: data.asMap().entries.map((entry) {
          final isPeak = entry.key == peakIdx;
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value,
                width: 28,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                ),
                color: isPeak
                    ? const Color(0xFF1D4ED8) // darker blue for peak
                    : AppColors.primaryContainer,
              ),
            ],
          );
        }).toList(),
      ),
      duration: const Duration(milliseconds: 500),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Donut Chart
// ─────────────────────────────────────────────────────────────────────────────
class _DonutChart extends StatelessWidget {
  const _DonutChart({required this.categories});
  final List<_Category> categories;

  @override
  Widget build(BuildContext context) {
    return PieChart(
      PieChartData(
        centerSpaceRadius: 34,
        sectionsSpace: 2,
        sections: categories.map((c) => PieChartSectionData(
          value: c.percent.toDouble(),
          color: c.color,
          radius: 30,
          showTitle: false,
        )).toList(),
      ),
      duration: const Duration(milliseconds: 600),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// KPI Row
// ─────────────────────────────────────────────────────────────────────────────
class _KpiRow extends StatelessWidget {
  const _KpiRow({
    required this.label,
    required this.value,
    required this.badge,
    this.isLast = false,
  });

  final String label;
  final String value;
  final Widget badge;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 14, 16, isLast ? 14 : 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodyMd()),
                const SizedBox(height: 2),
                Text(value, style: AppTextStyles.balanceDisplay(
                    color: AppColors.onBackground).copyWith(fontSize: 20)),
              ],
            ),
          ),
          badge,
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Category data class
// ─────────────────────────────────────────────────────────────────────────────
class _Category {
  const _Category(this.name, this.percent, this.color);
  final String name;
  final int percent;
  final Color color;
}
