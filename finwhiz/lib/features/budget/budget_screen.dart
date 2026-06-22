import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/providers/finance_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/widgets/hover_scale_wrapper.dart';
import '../../shared/utils.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Budget Analysis',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // High Density Header
            HoverScaleWrapper(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                  
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.account_balance_wallet, size: 20, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Text('TOTAL BUDGET', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1.2)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('MONTHLY', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: theme.primaryColor)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('\$', style: GoogleFonts.inter(fontSize: 20, color: theme.colorScheme.onSurfaceVariant)),
                        Text('5,000.00', style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface, letterSpacing: -0.5)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: HoverScaleWrapper(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.event_repeat, size: 18, color: theme.colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text('SPENT', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1.2)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('\$3,759.50', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                              const SizedBox(width: 4),
                              Text('75.1% of Total', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: HoverScaleWrapper(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.payments, size: 18, color: theme.colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text('REMAINING', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1.2)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('\$1,240.50', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF006B5F))),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF006B5F), shape: BoxShape.circle)),
                              const SizedBox(width: 4),
                              Text('12 Days Left', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF006B5F))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Functional AI Insights (Data-Driven)
            HoverScaleWrapper(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.analytics, color: theme.primaryColor),
                            const SizedBox(width: 8),
                            Text('Budget Health', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                          ],
                        ),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(text: '84', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF006B5F))),
                              TextSpan(text: '/100', style: GoogleFonts.inter(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 80,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildBar(0.4, theme.colorScheme.surfaceContainerHighest, false),
                          const SizedBox(width: 8),
                          _buildBar(0.55, theme.colorScheme.surfaceContainerHighest, false),
                          const SizedBox(width: 8),
                          _buildBar(0.3, theme.colorScheme.surfaceContainerHighest, false),
                          const SizedBox(width: 8),
                          _buildBar(0.85, theme.primaryColor, true),
                          const SizedBox(width: 8),
                          _buildBar(0.45, theme.colorScheme.surfaceContainerHighest, false),
                          const SizedBox(width: 8),
                          _buildBar(0.6, theme.colorScheme.surfaceContainerHighest, false),
                          const SizedBox(width: 8),
                          _buildBar(0.35, theme.colorScheme.surfaceContainerHighest, false),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => showComingSoonSnackBar(context),
                      icon: const Icon(Icons.auto_awesome, size: 16),
                      label: Text('INSIGHTS', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                        foregroundColor: theme.primaryColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: BorderSide(color: theme.colorScheme.outlineVariant),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning, size: 18, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.inter(fontSize: 11, color: theme.colorScheme.onSurfaceVariant, height: 1.4),
                                children: [
                                  TextSpan(text: 'Predictive Insight: ', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                                  TextSpan(text: 'Dining Out is projected to exceed limit by '),
                                  TextSpan(text: '\$45.00', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.red)),
                                  TextSpan(text: ' by month-end.'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // High Density Category List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Allocations', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                TextButton(
                  onPressed: () => showComingSoonSnackBar(context),
                  child: Text('CONFIGURE', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provider.budgets.length,
              itemBuilder: (context, index) {
                final budget = provider.budgets[index];
                final isWarning = budget.percentage > 0.8;
                return HoverScaleWrapper(
                  onTap: () => showComingSoonSnackBar(context),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(budget.name, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(currencyFormat.format(budget.spent), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: isWarning ? Colors.red : theme.colorScheme.onSurface)),
                                const SizedBox(width: 4),
                                Text('/ ${currencyFormat.format(budget.total)}', style: GoogleFonts.inter(fontSize: 10, color: theme.colorScheme.onSurfaceVariant)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: budget.percentage,
                          backgroundColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                          color: isWarning ? Colors.red : (index == 1 ? const Color(0xFF006B5F) : theme.primaryColor),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(double heightFactor, Color color, bool isPrimary) {
    return Expanded(
      child: Container(
        height: 80 * heightFactor,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
        ),
      ),
    );
  }
}
