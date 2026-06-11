import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/widgets.dart';
import '../../shared/models/models.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  static const double _totalBudget = 6000;

  double get _totalSpent => BudgetCategory.sampleData
      .fold(0, (sum, c) => sum + c.spent);

  double get _overallProgress => (_totalSpent / _totalBudget).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final categories = BudgetCategory.sampleData;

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
                        Text('Budget', style: AppTextStyles.headlineLgMobile()),
                        const SizedBox(height: 2),
                        Text('October 2024',
                            style: AppTextStyles.bodyMd()),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showAddBudgetSheet(context),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Budget'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        textStyle: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 8),

                  // ── Total Budget Summary Card ───────────────────────────
                  FinancialCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total Budget',
                                style: AppTextStyles.bodyMd()),
                            StatusBadge(
                              label:
                                  '${(_overallProgress * 100).toStringAsFixed(0)}% used',
                              bgColor: const Color(0xFFEFF6FF),
                              textColor: AppColors.primaryContainer,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '\$${_totalBudget.toStringAsFixed(0)}',
                          style: AppTextStyles.balanceDisplay(),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${_totalSpent.toStringAsFixed(0)} spent · '
                          '\$${(_totalBudget - _totalSpent).toStringAsFixed(0)} remaining',
                          style: AppTextStyles.bodyMd(),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: _overallProgress),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOut,
                            builder: (_, v, __) => LinearProgressIndicator(
                              value: v,
                              minHeight: 10,
                              backgroundColor: const Color(0xFFE2E8F0),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.successTeal),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  SectionHeader(title: 'Budget Categories'),

                  const SizedBox(height: 12),

                  // ── Category Cards ─────────────────────────────────────
                  ...categories.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: BudgetCategoryCard(category: c),
                    ),
                  ),

                  const SizedBox(height: 80), // FAB clearance
                ]),
              ),
            ),
          ],
        ),
      ),

      // ── FAB ───────────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionSheet(context),
        tooltip: 'Add Transaction',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddBudgetSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddBudgetSheet(),
    );
  }

  void _showAddTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddTransactionSheet(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add Budget Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────
class _AddBudgetSheet extends StatelessWidget {
  const _AddBudgetSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Add Budget', style: AppTextStyles.titleLg()),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Category', style: AppTextStyles.labelMd()),
          const SizedBox(height: 8),
          TextFormField(
            decoration: const InputDecoration(
              hintText: 'e.g. Food & Drink',
              prefixIcon: Icon(Icons.category_outlined),
            ),
          ),
          const SizedBox(height: 16),
          Text('Budget Amount (₹)', style: AppTextStyles.labelMd()),
          const SizedBox(height: 8),
          TextFormField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '0.00',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Save Budget'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add Transaction Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────
class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet();

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  String _type = 'Expense';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Add Transaction', style: AppTextStyles.titleLg()),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Type toggle
          Row(
            children: ['Expense', 'Income'].map((t) {
              final isSelected = t == _type;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(t),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _type = t),
                  selectedColor: _type == 'Income'
                      ? const Color(0xFFF0FDF4)
                      : const Color(0xFFFFF1F2),
                  labelStyle: AppTextStyles.labelMd(
                    color: isSelected
                        ? (_type == 'Income'
                            ? AppColors.incomeGreen
                            : AppColors.expenseRed)
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '0.00',
              prefixIcon: Icon(Icons.currency_rupee),
              labelText: 'Amount',
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            decoration: const InputDecoration(
              hintText: 'e.g. Starbucks',
              prefixIcon: Icon(Icons.edit_outlined),
              labelText: 'Description',
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Add Transaction'),
            ),
          ),
        ],
      ),
    );
  }
}
