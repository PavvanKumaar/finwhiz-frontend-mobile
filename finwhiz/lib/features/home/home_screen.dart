import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/models/models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedPeriod = 'Monthly';

  // Spending data per period (Mon–Sun)
  static const _spendingData = {
    'Monthly': [480.0, 320.0, 650.0, 290.0, 510.0, 380.0, 240.0],
    'Weekly':  [80.0,  55.0,  120.0, 40.0,  95.0,  70.0,  30.0],
    'Daily':   [12.0,  8.0,   18.0,  5.0,   14.0,  11.0,  4.0],
  };

  @override
  Widget build(BuildContext context) {
    final transactions = Transaction.sampleData.take(4).toList();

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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Good Morning,',
                            style: AppTextStyles.bodyMd()),
                        Text('Pavvan 👋',
                            style: AppTextStyles.headlineLgMobile()),
                      ],
                    ),
                    Stack(
                      children: [
                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed,
                              borderRadius: BorderRadius.circular(99),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: AppColors.primaryContainer,
                              size: 22,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.expenseRed,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 16),

                  // ── Total Balance Card ─────────────────────────────────
                  _TotalBalanceCard(),

                  const SizedBox(height: 16),

                  // ── Income / Expense Quick Stats ───────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _QuickStatCard(
                          label: 'Income',
                          amount: '\$5,200.00',
                          icon: Icons.arrow_downward_rounded,
                          iconBg: const Color(0xFFF0FDF4),
                          iconColor: AppColors.incomeGreen,
                          amountColor: AppColors.incomeGreen,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickStatCard(
                          label: 'Expenses',
                          amount: '\$1,840.00',
                          icon: Icons.arrow_upward_rounded,
                          iconBg: const Color(0xFFFFF1F2),
                          iconColor: AppColors.expenseRed,
                          amountColor: AppColors.expenseRed,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Spending Overview Chart ────────────────────────────
                  FinancialCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Spending Overview',
                                style: AppTextStyles.titleLg()),
                          ],
                        ),
                        const SizedBox(height: 12),
                        FilterChipRow(
                          options: const ['Monthly', 'Weekly', 'Daily'],
                          selected: _selectedPeriod,
                          onSelected: (v) => setState(() => _selectedPeriod = v),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 160,
                          child: _SpendingLineChart(
                            data: _spendingData[_selectedPeriod]!,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Recent Transactions ────────────────────────────────
                  SectionHeader(
                    title: 'Recent Transactions',
                    actionLabel: 'See All',
                    onAction: () {},
                  ),

                  const SizedBox(height: 12),

                  FinancialCard(
                    padding: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          ...transactions.asMap().entries.map(
                            (entry) => TransactionTile(
                              transaction: entry.value,
                              showDivider: entry.key < transactions.length - 1,
                            ),
                          ),
                        ],
                      ),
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
// Total Balance Card
// ─────────────────────────────────────────────────────────────────────────────
class _TotalBalanceCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FinancialCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Balance', style: AppTextStyles.bodyMd()),
              StatusBadge.positive('+2.4% this month'),
            ],
          ),
          const SizedBox(height: 8),
          Text('\$24,850.00', style: AppTextStyles.balanceDisplay()),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.credit_card_outlined,
                  color: AppColors.outline, size: 16),
              const SizedBox(width: 6),
              Text('•••• •••• •••• 4291',
                  style: AppTextStyles.bodyMd()),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Oct 2024', style: AppTextStyles.labelMd()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Quick Stat Card (Income / Expense)
// ─────────────────────────────────────────────────────────────────────────────
class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.amountColor,
  });

  final String label;
  final String amount;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    return FinancialCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelMd()),
                const SizedBox(height: 2),
                Text(amount,
                    style: AppTextStyles.bodyLgSemiBold(color: amountColor),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Spending Line Chart
// ─────────────────────────────────────────────────────────────────────────────
class _SpendingLineChart extends StatelessWidget {
  const _SpendingLineChart({required this.data});
  final List<double> data;

  @override
  Widget build(BuildContext context) {
    final spots = data.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: data.reduce((a, b) => a > b ? a : b) / 4,
          getDrawingHorizontalLine: (_) => const FlLine(
            color: Color(0xFFE2E8F0),
            strokeWidth: 1,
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
                const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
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
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.35,
            color: AppColors.primaryContainer,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primaryContainer.withOpacity(0.18),
                  AppColors.primaryContainer.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 400),
    );
  }
}
