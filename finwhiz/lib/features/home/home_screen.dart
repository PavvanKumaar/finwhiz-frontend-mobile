import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/transaction_model.dart';
import '../../core/models/user_model.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/currency_provider.dart';
import '../../core/providers/finance_provider.dart';
import '../transactions/add_transaction_sheet.dart';

String _greetingName(UserModel? user) {
  final fullName = user?.fullName?.trim();
  if (fullName != null && fullName.isNotEmpty) return fullName.split(' ').first;
  final email = user?.email;
  if (email != null && email.isNotEmpty) return email.split('@').first;
  return 'there';
}

// FinWhiz design tokens (matches Google Stitch design)
class _FinWhizColors {
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFC3C6D7);
  static const Color success = Color(0xFF14B8A6);
  static const Color error = Color(0xFFBA1A1A);
  static const Color textPrimary = Color(0xFF191B24);
  static const Color textSecondary = Color(0xFF434655);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final greetingName = _greetingName(context.watch<AuthProvider>().currentUser);
    final currencyFormat = context.watch<CurrencyProvider>().numberFormat;

    final double income = provider.recentTransactions
        .where((tx) => tx.debitCredit == 'credit')
        .fold(0.0, (sum, tx) => sum + tx.amount);
    final double expenses = provider.spentThisMonth;

    return Scaffold(
      backgroundColor: _FinWhizColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransaction(context),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _TopAppBar(
              onProfileTap: () => context.push('/profile'),
            ),
            if (provider.isLoading && provider.recentTransactions.isEmpty)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => provider.loadTransactions(),
                child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    const Text(
                      'Good Morning,',
                      style: TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        color: _FinWhizColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      greetingName,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 28 / 20,
                        fontWeight: FontWeight.w600,
                        color: _FinWhizColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Balance Card
                    _BalanceCard(
                      balance: provider.balance,
                      currencyFormat: currencyFormat,
                    ),
                    const SizedBox(height: 16),

                    // Income / Expenses
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryCard(
                            icon: Icons.arrow_downward,
                            iconBackground: _FinWhizColors.success.withValues(alpha: 0.15),
                            iconColor: _FinWhizColors.success,
                            label: 'Income',
                            value: currencyFormat.format(income),
                            valueColor: const Color(0xFF006F64),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _SummaryCard(
                            icon: Icons.arrow_upward,
                            iconBackground: _FinWhizColors.error.withValues(alpha: 0.12),
                            iconColor: _FinWhizColors.error,
                            label: 'Expenses',
                            value: currencyFormat.format(expenses),
                            valueColor: _FinWhizColors.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Spending Overview
                    const _SpendingOverviewCard(),
                    const SizedBox(height: 24),

                    // Recent Transactions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Transactions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: _FinWhizColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => context.push('/transactions'),
                          child: const Text(
                            'See All',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: _FinWhizColors.primaryBlue,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.recentTransactions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final tx = provider.recentTransactions[index];
                        return _TransactionTile(
                          tx: tx,
                          currencyFormat: currencyFormat,
                        );
                      },
                    ),
                  ],
                ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTransaction(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const AddTransactionSheet(),
    );
  }
}

class _TopAppBar extends StatelessWidget {
  final VoidCallback onProfileTap;

  const _TopAppBar({required this.onProfileTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: _FinWhizColors.surface,
        border: Border(
          bottom: BorderSide(color: _FinWhizColors.border, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet, color: _FinWhizColors.primaryBlue),
              const SizedBox(width: 8),
              const Text(
                'FinWhiz',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _FinWhizColors.primaryBlue,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: _FinWhizColors.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onProfileTap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE7E7F4),
                    border: Border.all(color: _FinWhizColors.border, width: 1),
                  ),
                  child: const Icon(
                    Icons.account_circle,
                    color: _FinWhizColors.primaryBlue,
                    size: 32,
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

class _BalanceCard extends StatelessWidget {
  final double balance;
  final NumberFormat currencyFormat;

  const _BalanceCard({required this.balance, required this.currencyFormat});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _FinWhizColors.primaryBlue,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _FinWhizColors.primaryBlue.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      // Clip the full card bounds FIRST, so the glow circle is softened
      // into the rounded corner instead of showing as a hard-edged box,
      // and padding is applied to the inner content only (not the clip
      // region) so the corner radius never overlaps the text.
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Decorative glow
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.16),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL BALANCE',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormat.format(balance),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.trending_up, size: 14, color: Colors.white),
                            SizedBox(width: 2),
                            Text(
                              '+2.4%',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;

  const _SummaryCard({
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _FinWhizColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _FinWhizColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconBackground,
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.5,
                    color: _FinWhizColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: valueColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendingOverviewCard extends StatefulWidget {
  const _SpendingOverviewCard();

  @override
  State<_SpendingOverviewCard> createState() => _SpendingOverviewCardState();
}

class _SpendingOverviewCardState extends State<_SpendingOverviewCard> {
  bool _isMonthly = true;

  // Bar heights mirror the Stitch design proportions (0-1 of maxY).
  static const List<double> _monthlyHeights = [0.40, 0.65, 0.50, 0.80, 0.60, 0.95];
  static const List<double> _weeklyHeights = [0.55, 0.35, 0.70, 0.45, 0.85, 0.60];

  @override
  Widget build(BuildContext context) {
    final heights = _isMonthly ? _monthlyHeights : _weeklyHeights;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _FinWhizColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _FinWhizColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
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
              const Text(
                'Spending Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: _FinWhizColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F2FF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    _SegmentButton(
                      label: 'Monthly',
                      selected: _isMonthly,
                      onTap: () => setState(() => _isMonthly = true),
                    ),
                    _SegmentButton(
                      label: 'Weekly',
                      selected: !_isMonthly,
                      onTap: () => setState(() => _isMonthly = false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 128,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                minY: 0,
                barTouchData: BarTouchData(enabled: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                barGroups: List.generate(heights.length, (i) {
                  final isLast = i == heights.length - 1;
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: heights[i] * 100,
                        width: 28,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        color: isLast
                            ? _FinWhizColors.primaryBlue
                            : _FinWhizColors.primaryBlue.withValues(alpha: 0.3 + (heights[i] * 0.4)),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? _FinWhizColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : _FinWhizColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  final NumberFormat currencyFormat;

  const _TransactionTile({required this.tx, required this.currencyFormat});

  @override
  Widget build(BuildContext context) {
    final double amount = tx.signedAmount;
    final bool isPositive = amount > 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _FinWhizColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _FinWhizColors.border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isPositive
                  ? _FinWhizColors.success.withValues(alpha: 0.15)
                  : const Color(0xFFE7E7F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              tx.icon,
              color: isPositive ? _FinWhizColors.success : _FinWhizColors.primaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _FinWhizColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMM dd').format(tx.date),
                  style: const TextStyle(
                    fontSize: 12,
                    color: _FinWhizColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isPositive ? '+' : ''}${currencyFormat.format(amount)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isPositive ? const Color(0xFF006F64) : _FinWhizColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}