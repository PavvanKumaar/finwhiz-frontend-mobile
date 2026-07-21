import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/models/transaction_model.dart';
import '../../core/providers/currency_provider.dart';
import '../../core/providers/finance_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/utils/category_ui.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/utils.dart';
import '../../shared/widgets/hover_scale_wrapper.dart';
import 'data/insights_api.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedBarIndex = 6; // Default selected is the most recent day
  int _selectedFilterIndex = 0;

  final _insightsApi = InsightsApi();
  String? _aiInsight;
  bool _isLoadingInsight = true;

  @override
  void initState() {
    super.initState();
    _loadInsight();
  }

  Future<void> _loadInsight() async {
    try {
      final insight = await _insightsApi.getLatestInsight();
      if (mounted) setState(() => _aiInsight = insight);
    } catch (_) {
      // Treated as "no insight available" — the data_mining service only
      // has results after an analysis run, which this app never triggers.
    } finally {
      if (mounted) setState(() => _isLoadingInsight = false);
    }
  }

  double _sumDebit(Iterable<TransactionModel> txs) =>
      txs.where((t) => t.debitCredit == 'debit').fold(0.0, (s, t) => s + t.amount);

  double _sumCredit(Iterable<TransactionModel> txs) =>
      txs.where((t) => t.debitCredit == 'credit').fold(0.0, (s, t) => s + t.amount);

  double _pctChange(double current, double previous) =>
      previous == 0 ? 0 : ((current - previous) / previous * 100);

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final theme = Theme.of(context);
    final txs = context.watch<FinanceProvider>().recentTransactions;
    final currencyFormat = context.watch<CurrencyProvider>().numberFormat;

    final now = DateTime.now();
    final lastMonthDate = DateTime(now.year, now.month - 1);
    final thisMonth = txs.where((t) => t.date.year == now.year && t.date.month == now.month);
    final lastMonth = txs.where(
        (t) => t.date.year == lastMonthDate.year && t.date.month == lastMonthDate.month);

    final expenditure = _sumDebit(thisMonth);
    final income = _sumCredit(thisMonth);
    final expenditureChange = _pctChange(expenditure, _sumDebit(lastMonth));
    final incomeChange = _pctChange(income, _sumCredit(lastMonth));

    final last7Days = List.generate(
        7, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)));
    final dailyTotals = last7Days
        .map((d) => _sumDebit(txs.where(
            (t) => t.date.year == d.year && t.date.month == d.month && t.date.day == d.day)))
        .toList();
    final maxDaily = dailyTotals.fold(0.0, (m, v) => v > m ? v : m);
    final chartData = List.generate(7, (i) {
      return {
        'day': DateFormat('E').format(last7Days[i]).substring(0, 1),
        'ratio': maxDaily > 0 ? (dailyTotals[i] / maxDaily).clamp(0.05, 1.0) : 0.05,
        'value': currencyFormat.format(dailyTotals[i]),
      };
    });

    final incomeByCategory = <String, double>{};
    for (final t in thisMonth.where((t) => t.debitCredit == 'credit')) {
      incomeByCategory[t.category] = (incomeByCategory[t.category] ?? 0) + t.amount;
    }
    final topIncome = incomeByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topIncomeEntries = topIncome.take(3).toList();

    final recentExpenses = txs.where((t) => t.debitCredit == 'debit').toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recentExpensesTop = recentExpenses.take(3).toList();

    // Colors adapted to theme
    final Color surface = theme.scaffoldBackgroundColor;
    final Color onSurface = theme.colorScheme.onSurface;
    final Color onSurfaceVariant = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF434654);
    final Color surfaceContainer = isDark ? const Color(0xFF1F2937) : const Color(0xFFEDEDF9);
    final Color surfaceContainerHighest = isDark ? const Color(0xFF374151) : const Color(0xFFE2E2EC);
    final Color outlineVariant = isDark ? const Color(0xFF4B5563) : const Color(0xFFC3C6D6);
    final Color primary = isDark ? const Color(0xFF60A5FA) : theme.colorScheme.primary;
    final Color expenditurePrimary = isDark ? const Color(0xFF93C5FD) : const Color(0xFF004AC6);
    final Color incomeSecondary = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF006B5F);
    final Color errorColor = isDark ? const Color(0xFFF87171) : theme.colorScheme.error;
    final Color cardSurface = theme.cardTheme.color ?? Colors.white;

    return Scaffold(
      backgroundColor: surface,
      appBar: const CustomAppBar(title: 'Analytics', centerTitle: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: surfaceContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      DateFormat('MMM yyyy').format(now).toUpperCase(),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: onSurfaceVariant,
                        letterSpacing: 0.05,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'SPENDING INTELLIGENCE',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: onSurfaceVariant,
                      letterSpacing: 0.05,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Time Filters
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      alignment: _selectedFilterIndex == 0
                          ? Alignment.centerLeft
                          : (_selectedFilterIndex == 1 ? Alignment.center : Alignment.centerRight),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      child: FractionallySizedBox(
                        widthFactor: 1 / 3,
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: cardSurface,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        _buildFilterTab(0, 'MONTHLY', primary, onSurfaceVariant),
                        _buildFilterTab(1, 'WEEKLY', primary, onSurfaceVariant),
                        _buildFilterTab(2, 'CUSTOM', primary, onSurfaceVariant),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Total Overview Card
              Row(
                children: [
                  Expanded(
                    child: _buildOverviewCard(
                      title: 'EXPENDITURE',
                      amount: currencyFormat.format(expenditure),
                      percentage: '${expenditureChange.abs().toStringAsFixed(1)}%',
                      isUp: expenditureChange >= 0,
                      color: expenditurePrimary,
                      outlineVariant: outlineVariant,
                      onSurfaceVariant: onSurfaceVariant,
                      cardSurface: cardSurface,
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOverviewCard(
                      title: 'TOTAL INCOME',
                      amount: currencyFormat.format(income),
                      percentage: '${incomeChange.abs().toStringAsFixed(1)}%',
                      isUp: incomeChange >= 0,
                      color: incomeSecondary,
                      outlineVariant: outlineVariant,
                      onSurfaceVariant: onSurfaceVariant,
                      cardSurface: cardSurface,
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // AI Insights (data_mining)
              if (!_isLoadingInsight) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardSurface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, size: 16, color: primary),
                          const SizedBox(width: 8),
                          Text(
                            'AI INSIGHTS',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: onSurfaceVariant,
                              letterSpacing: 0.05,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _aiInsight ??
                            'Not enough data yet — insights appear once spending analysis has run.',
                        style: GoogleFonts.inter(fontSize: 13, color: onSurface, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Spending Trend
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Spending Trend',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: onSurface,
                    ),
                  ),
                  Text(
                    'Last 7 Days',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 128,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(chartData.length, (index) {
                      final data = chartData[index];
                      final isSelected = _selectedBarIndex == index;
                      return _buildBar(
                        index: index,
                        day: data['day'] as String,
                        heightRatio: data['ratio'] as double,
                        color: isSelected ? primary : surfaceContainerHighest,
                        onSurfaceVariant: onSurfaceVariant,
                        tooltip: isSelected ? data['value'] as String : null,
                        onSurface: onSurface,
                        isDark: isDark,
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Income Sources
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Income Sources',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: onSurface,
                    ),
                  ),
                  Text(
                    'THIS MONTH',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: onSurfaceVariant,
                      letterSpacing: 0.02,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: topIncomeEntries.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('No income recorded this month.',
                            style: GoogleFonts.inter(fontSize: 13, color: onSurfaceVariant)),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < topIncomeEntries.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: outlineVariant),
                            _buildIncomeSourceRow(
                              icon: categoryIcon(topIncomeEntries[i].key),
                              title: topIncomeEntries[i].key,
                              subtitle:
                                  'THIS MONTH • ${income > 0 ? (topIncomeEntries[i].value / income * 100).toStringAsFixed(0) : 0}%',
                              amount: '+${currencyFormat.format(topIncomeEntries[i].value)}',
                              iconColor: onSurfaceVariant,
                              surfaceContainer: surfaceContainer,
                              outlineVariant: outlineVariant,
                              onSurface: onSurface,
                              onSurfaceVariant: onSurfaceVariant,
                              amountColor: incomeSecondary,
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 24),

              // Recent Expenses
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Expenses',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: onSurface,
                    ),
                  ),
                  InkWell(
                    onTap: () => showComingSoonSnackBar(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'VIEW ARCHIVE',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: recentExpensesTop.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('No expenses recorded yet.',
                            style: GoogleFonts.inter(fontSize: 13, color: onSurfaceVariant)),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < recentExpensesTop.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: outlineVariant),
                            _buildExpenseRow(
                              icon: categoryIcon(recentExpensesTop[i].category),
                              title: recentExpensesTop[i].title,
                              subtitle:
                                  '${DateFormat('MMM dd').format(recentExpensesTop[i].date)} • ${recentExpensesTop[i].category.toUpperCase()}',
                              amount: '-${currencyFormat.format(recentExpensesTop[i].amount)}',
                              iconColor: onSurfaceVariant,
                              surfaceContainer: surfaceContainer,
                              outlineVariant: outlineVariant,
                              onSurface: onSurface,
                              onSurfaceVariant: onSurfaceVariant,
                              amountColor: errorColor,
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCard({
    required String title,
    required String amount,
    required String percentage,
    required bool isUp,
    required Color color,
    required Color outlineVariant,
    required Color onSurfaceVariant,
    required Color cardSurface,
    required bool isDark,
  }) {
    return HoverScaleWrapper(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardSurface,
          borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: onSurfaceVariant,
              letterSpacing: 0.02,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isUp ? Icons.trending_up : Icons.trending_down,
                size: 12,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                percentage,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildFilterTab(int index, String title, Color primary, Color onSurfaceVariant) {
    final isSelected = _selectedFilterIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedFilterIndex = index;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.inter(
                color: isSelected ? primary : onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBar({
    required int index,
    required String day,
    required double heightRatio,
    required Color color,
    required Color onSurfaceVariant,
    required bool isDark,
    String? tooltip,
    Color? onSurface,
  }) {
    return Expanded(
      child: MouseRegion(
        onEnter: (_) => setState(() => _selectedBarIndex = index),
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedBarIndex = index;
            });
          },
          behavior: HitTestBehavior.opaque,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (tooltip != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: onSurface,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    tooltip,
                    style: GoogleFonts.inter(
                      color: isDark ? Colors.black : Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Flexible(
                child: FractionallySizedBox(
                  heightFactor: heightRatio,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                day,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomeSourceRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String amount,
    required Color iconColor,
    required Color surfaceContainer,
    required Color outlineVariant,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color amountColor,
  }) {
    return HoverScaleWrapper(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: surfaceContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Text(
            amount,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: amountColor,
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildExpenseRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String amount,
    required Color iconColor,
    required Color surfaceContainer,
    required Color outlineVariant,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color amountColor,
  }) {
    return HoverScaleWrapper(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: surfaceContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Text(
            amount,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: amountColor,
            ),
          ),
        ],
      ),
    ));
  }
}
