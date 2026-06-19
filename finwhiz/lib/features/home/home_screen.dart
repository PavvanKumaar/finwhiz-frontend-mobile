import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/finance_provider.dart';
import '../../shared/utils.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Good Morning,', style: Theme.of(context).textTheme.bodyMedium),
                      Text('Alex', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28)),
                    ],
                  ),
                  _HoverProfileIcon(),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.account_balance_wallet, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                const SizedBox(width: 8),
                                Text('Balance', style: Theme.of(context).textTheme.bodyMedium),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              currencyFormat.format(provider.balance),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
                            ),
                            const SizedBox(height: 12),
                            const Text('+2.4% this month', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.shopping_cart, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                const SizedBox(width: 8),
                                Text('Spent', style: Theme.of(context).textTheme.bodyMedium),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              currencyFormat.format(provider.spentThisMonth),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
                            ),
                            const SizedBox(height: 12),
                            Text('On track with budget', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Activity', style: Theme.of(context).textTheme.titleLarge),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text('This Month', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 150,
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: 100,
                            barTouchData: BarTouchData(enabled: false),
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    const titles = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(titles[value.toInt()], style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: false),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              horizontalInterval: 50,
                              getDrawingHorizontalLine: (value) => FlLine(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.1), strokeWidth: 1),
                            ),
                            barGroups: [
                              BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 30, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), width: 16, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 50, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), width: 16, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 85, color: Theme.of(context).primaryColor, width: 16, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 40, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), width: 16, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 70, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), width: 16, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 45, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), width: 16, borderRadius: BorderRadius.circular(4))]),
                              BarChartGroupData(x: 6, barRods: [BarChartRodData(toY: 20, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2), width: 16, borderRadius: BorderRadius.circular(4))]),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Transactions', style: Theme.of(context).textTheme.titleLarge),
                  TextButton(onPressed: () => context.push('/transactions'), child: const Text('View All')),
                ],
              ),
              const SizedBox(height: 8),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.recentTransactions.length,
                itemBuilder: (context, index) {
                  final tx = provider.recentTransactions[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: tx.color,
                        child: Icon(tx.icon, color: Colors.black54),
                      ),
                      title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(DateFormat('MMM dd, hh:mm a').format(tx.date)),
                      trailing: Text(
                        '${tx.amount > 0 ? '+' : ''}${currencyFormat.format(tx.amount)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: tx.amount > 0 ? Colors.green : Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoverProfileIcon extends StatefulWidget {
  @override
  State<_HoverProfileIcon> createState() => _HoverProfileIconState();
}

class _HoverProfileIconState extends State<_HoverProfileIcon> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.push('/profile'),
        child: AnimatedScale(
          scale: _isHovering ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: _isHovering
                  ? [
                      BoxShadow(
                        color: theme.primaryColor.withOpacity(0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      )
                    ]
                  : [],
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: theme.cardTheme.color ?? Colors.white,
              child: Icon(Icons.person, size: 32, color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}
