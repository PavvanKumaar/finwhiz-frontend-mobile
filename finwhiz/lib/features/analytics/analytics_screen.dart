import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../core/providers/finance_provider.dart';
import '../../shared/utils.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Track your spending patterns.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: const Text('Monthly'),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => showComingSoonSnackBar(context),
                    child: const Text('Weekly', style: TextStyle(color: Colors.grey)),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => showComingSoonSnackBar(context),
                    child: const Text('Custom', style: TextStyle(color: Colors.grey)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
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
                            const Text('Total Spent', style: TextStyle(color: Colors.grey)),
                            Text('\$4,250.00', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.arrow_upward, size: 16, color: Colors.red),
                              SizedBox(width: 4),
                              Text('+12% vs last\nmonth', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),
                    SizedBox(
                      height: 120,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 2000,
                          barTouchData: BarTouchData(enabled: false),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  const titles = ['May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct'];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(titles[value.toInt()], style: TextStyle(color: value == 5 ? Theme.of(context).primaryColor : Colors.grey, fontWeight: value == 5 ? FontWeight.bold : FontWeight.normal, fontSize: 12)),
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
                            horizontalInterval: 1000,
                            getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                          ),
                          barGroups: [
                            BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 1200, color: Colors.grey.shade200, width: 30, borderRadius: BorderRadius.circular(4))]),
                            BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 1500, color: Colors.grey.shade200, width: 30, borderRadius: BorderRadius.circular(4))]),
                            BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 800, color: Colors.grey.shade200, width: 30, borderRadius: BorderRadius.circular(4))]),
                            BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 1100, color: Colors.grey.shade200, width: 30, borderRadius: BorderRadius.circular(4))]),
                            BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 1400, color: Colors.grey.shade200, width: 30, borderRadius: BorderRadius.circular(4))]),
                            BarChartGroupData(x: 5, barRods: [BarChartRodData(toY: 1800, color: Theme.of(context).primaryColor, width: 30, borderRadius: BorderRadius.circular(4))]),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                        Text('Top Spends', style: Theme.of(context).textTheme.titleLarge),
                        IconButton(icon: const Icon(Icons.more_horiz), onPressed: () => showComingSoonSnackBar(context)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...provider.budgets.take(3).map((b) => Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: b.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(b.icon, color: b.color),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(b.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    const Text('35% of budget', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    const SizedBox(height: 8),
                                    LinearProgressIndicator(
                                      value: b.percentage,
                                      backgroundColor: Colors.grey.shade200,
                                      color: b.color,
                                      minHeight: 6,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(currencyFormat.format(b.spent), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                        )),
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
