import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/finance_provider.dart';
import '../transactions/add_transaction_sheet.dart';
import 'home_screen.dart';
import '../tracker/tracker_screen.dart';
import '../budget/budget_screen.dart';
import '../analytics/analytics_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const AnalyticsScreen(),
    const SizedBox(), // Placeholder for Add button
    const TrackerScreen(),
    const BudgetScreen(),
  ];

  void _onAddPressed() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const AddTransactionSheet(),
    );

    if (result != null) {
      final provider = Provider.of<FinanceProvider>(context, listen: false);
      provider.addTransaction(
        Transaction(
          id: DateTime.now().toString(),
          title: result['title'],
          amount: result['amount'],
          date: DateTime.now(),
          category: result['category'],
          icon: result['amount'] < 0 ? Icons.shopping_cart : Icons.account_balance_wallet,
          color: result['amount'] < 0 ? Colors.blue.shade100 : Colors.green.shade100,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex == 2 ? 0 : _currentIndex, // Prevent showing the empty SizedBox
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        currentIndex: _currentIndex == 2 ? 0 : _currentIndex, // Add button doesn't stay selected
        onTap: (index) {
          if (index == 2) {
            _onAddPressed();
          } else {
            setState(() => _currentIndex = index);
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), activeIcon: Icon(Icons.analytics), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline, size: 32), activeIcon: Icon(Icons.add_circle, size: 32), label: 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Tracker'),
          BottomNavigationBarItem(icon: Icon(Icons.savings_outlined), activeIcon: Icon(Icons.savings), label: 'Budget'),
        ],
      ),
    );
  }
}
