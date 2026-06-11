import 'package:flutter/material.dart';
import '../models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────────────────────────
// FinancialCard — white card with Slate-200 border & subtle shadow (Level 2)
// ─────────────────────────────────────────────────────────────────────────────
class FinancialCard extends StatelessWidget {
  const FinancialCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 16.0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 6,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: padding,
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// StatusBadge — pill-shaped tinted badge (teal success, orange warning, etc.)
// ─────────────────────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.bgColor = const Color(0xFFECFDF5),
    this.textColor = const Color(0xFF0F766E),
  });

  final String label;
  final Color bgColor;
  final Color textColor;

  factory StatusBadge.positive(String label) => StatusBadge(
        label: label,
        bgColor: const Color(0xFFECFDF5),
        textColor: const Color(0xFF0F766E),
      );

  factory StatusBadge.warning(String label) => StatusBadge(
        label: label,
        bgColor: const Color(0xFFFFF7ED),
        textColor: const Color(0xFFC2410C),
      );

  factory StatusBadge.danger(String label) => StatusBadge(
        label: label,
        bgColor: const Color(0xFFFFF1F2),
        textColor: const Color(0xFFBE123C),
      );

  factory StatusBadge.info(String label) => StatusBadge(
        label: label,
        bgColor: const Color(0xFFEFF6FF),
        textColor: const Color(0xFF1D4ED8),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label, style: AppTextStyles.labelMd(color: textColor)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SectionHeader — title + optional trailing action link
// ─────────────────────────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.titleLg()),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: AppTextStyles.bodyMdSemiBold(
                  color: AppColors.primaryContainer),
            ),
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// TransactionTile — single row in a transaction list
// ─────────────────────────────────────────────────────────────────────────────
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.showDivider = true});

  final Transaction transaction;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final amountColor = isIncome ? AppColors.incomeGreen : AppColors.expenseRed;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              // Category icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: transaction.iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(transaction.icon, color: transaction.iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              // Title & category
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(transaction.title,
                        style: AppTextStyles.bodyLgSemiBold()),
                    const SizedBox(height: 2),
                    Text(
                      '${transaction.category} · ${_formatDate(transaction.date)}',
                      style: AppTextStyles.bodyMd(),
                    ),
                  ],
                ),
              ),
              // Amount
              Text(
                transaction.formattedAmount,
                style: AppTextStyles.bodyLgSemiBold(color: amountColor),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.divider),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BudgetCategoryCard — per-category card with accent stripe + progress bar
// ─────────────────────────────────────────────────────────────────────────────
class BudgetCategoryCard extends StatelessWidget {
  const BudgetCategoryCard({super.key, required this.category});

  final BudgetCategory category;

  Color get _barColor {
    switch (category.status) {
      case BudgetStatus.exceeded:
      case BudgetStatus.critical:
        return AppColors.expenseRed;
      case BudgetStatus.warning:
        return AppColors.warningAmber;
      case BudgetStatus.safe:
        return category.accentColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(color: Color(0x0A0F172A), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Left accent stripe
            Container(width: 4, color: category.accentColor),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: category.accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(category.icon, color: category.accentColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(category.name, style: AppTextStyles.bodyLgSemiBold()),
                              const SizedBox(height: 2),
                              Text(
                                'Spent \$${category.spent.toStringAsFixed(0)} of \$${category.total.toStringAsFixed(0)}',
                                style: AppTextStyles.bodyMd(),
                              ),
                            ],
                          ),
                        ),
                        // Percentage + warning icon
                        Row(
                          children: [
                            if (category.status == BudgetStatus.critical ||
                                category.status == BudgetStatus.exceeded)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.warning_amber_rounded,
                                    color: AppColors.expenseRed, size: 16),
                              ),
                            Text(
                              '${category.percentage}%',
                              style: AppTextStyles.bodyMdSemiBold(
                                color: category.status == BudgetStatus.safe
                                    ? AppColors.onSurface
                                    : _barColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: category.progress),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOut,
                        builder: (_, value, __) => LinearProgressIndicator(
                          value: value,
                          minHeight: 7,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(_barColor),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${category.remaining.toStringAsFixed(0)} remaining',
                      style: AppTextStyles.labelMd(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FilterChipRow — horizontal scrolling filter chips (Monthly / Weekly / Daily)
// ─────────────────────────────────────────────────────────────────────────────
class FilterChipRow extends StatelessWidget {
  const FilterChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(opt),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryContainer
                      : AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  opt,
                  style: AppTextStyles.labelMd(
                    color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SettingsTile — row used in Profile settings sections
// ─────────────────────────────────────────────────────────────────────────────
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
    this.iconBg = const Color(0xFFEFF6FF),
    this.iconColor = AppColors.primaryContainer,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color iconBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: AppTextStyles.bodyLg()),
            ),
            if (value != null)
              Text(value!, style: AppTextStyles.bodyMd()),
            if (trailing != null) trailing!,
            if (trailing == null && value == null)
              const Icon(Icons.chevron_right, color: AppColors.outline, size: 20),
          ],
        ),
      ),
    );
  }
}
