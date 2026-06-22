import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/providers/theme_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/utils.dart';
import '../../shared/widgets/hover_scale_wrapper.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedBarIndex = 4; // Default selected is Friday

  // Data for bars
  final List<Map<String, dynamic>> _chartData = [
    {'day': 'M', 'ratio': 0.3, 'value': '\$45'},
    {'day': 'T', 'ratio': 0.5, 'value': '\$60'},
    {'day': 'W', 'ratio': 0.4, 'value': '\$50'},
    {'day': 'T', 'ratio': 0.7, 'value': '\$85'},
    {'day': 'F', 'ratio': 0.9, 'value': '\$110'},
    {'day': 'S', 'ratio': 0.6, 'value': '\$75'},
    {'day': 'S', 'ratio': 0.45, 'value': '\$55'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final theme = Theme.of(context);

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
                      'OCT 2023',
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
                      amount: '\$4,250',
                      percentage: '12.4%',
                      isUp: true,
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
                      amount: '\$5,200',
                      percentage: '8.2%',
                      isUp: true,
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
                  Row(
                    children: [
                      Text(
                        'Week',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: onSurfaceVariant,
                        ),
                      ),
                      Icon(Icons.expand_more, size: 14, color: onSurfaceVariant),
                    ],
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
                    children: List.generate(_chartData.length, (index) {
                      final data = _chartData[index];
                      final isSelected = _selectedBarIndex == index;
                      return _buildBar(
                        index: index,
                        day: data['day'],
                        heightRatio: data['ratio'],
                        color: isSelected ? primary : surfaceContainerHighest,
                        onSurfaceVariant: onSurfaceVariant,
                        tooltip: isSelected ? data['value'] : null,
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
                child: Column(
                  children: [
                    _buildIncomeSourceRow(
                      icon: Icons.work,
                      title: 'Salary',
                      subtitle: 'OCT 2023 • 86%',
                      amount: '+\$4,500.00',
                      iconColor: onSurfaceVariant,
                      surfaceContainer: surfaceContainer,
                      outlineVariant: outlineVariant,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                      amountColor: incomeSecondary,
                    ),
                    Divider(height: 1, color: outlineVariant),
                    _buildIncomeSourceRow(
                      icon: Icons.laptop_mac,
                      title: 'Freelance',
                      subtitle: 'OCT 2023 • 10%',
                      amount: '+\$500.00',
                      iconColor: onSurfaceVariant,
                      surfaceContainer: surfaceContainer,
                      outlineVariant: outlineVariant,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                      amountColor: incomeSecondary,
                    ),
                    Divider(height: 1, color: outlineVariant),
                    _buildIncomeSourceRow(
                      icon: Icons.trending_up,
                      title: 'Dividends',
                      subtitle: 'OCT 2023 • 4%',
                      amount: '+\$200.00',
                      iconColor: onSurfaceVariant,
                      surfaceContainer: surfaceContainer,
                      outlineVariant: outlineVariant,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                      amountColor: incomeSecondary,
                    ),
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
                child: Column(
                  children: [
                    _buildExpenseRow(
                      icon: Icons.storefront,
                      title: 'Whole Foods',
                      subtitle: 'OCT 24 • GROCERIES',
                      amount: '-\$124.50',
                      iconColor: onSurfaceVariant,
                      surfaceContainer: surfaceContainer,
                      outlineVariant: outlineVariant,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                      amountColor: errorColor,
                    ),
                    Divider(height: 1, color: outlineVariant),
                    _buildExpenseRow(
                      icon: Icons.subscriptions,
                      title: 'Netflix',
                      subtitle: 'OCT 22 • ENT.',
                      amount: '-\$15.99',
                      iconColor: onSurfaceVariant,
                      surfaceContainer: surfaceContainer,
                      outlineVariant: outlineVariant,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                      amountColor: errorColor,
                    ),
                    Divider(height: 1, color: outlineVariant),
                    _buildExpenseRow(
                      icon: Icons.local_gas_station,
                      title: 'Shell Station',
                      subtitle: 'OCT 20 • TRAVEL',
                      amount: '-\$45.00',
                      iconColor: onSurfaceVariant,
                      surfaceContainer: surfaceContainer,
                      outlineVariant: outlineVariant,
                      onSurface: onSurface,
                      onSurfaceVariant: onSurfaceVariant,
                      amountColor: errorColor,
                    ),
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

  int _selectedFilterIndex = 0;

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
