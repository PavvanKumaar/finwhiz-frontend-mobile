import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/providers/finance_provider.dart';
import '../ai_assistant/ai_assistant_screen.dart';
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
  int _previousIndex = 0;
  bool _showAIAssistant = false;

  final List<Widget> _screens = [
    const HomeScreen(),
    const AnalyticsScreen(),
    const SizedBox(), // Placeholder for Add button
    const TrackerScreen(),
    const BudgetScreen(),
  ];

  void _onAddPressed() {
    setState(() {
      _showAIAssistant = !_showAIAssistant;
      if (_showAIAssistant) {
        _currentIndex = 2;
      } else {
        _currentIndex = _previousIndex;
      }
    });
  }

  void _closeAIAssistant() {
    setState(() {
      _showAIAssistant = false;
      _currentIndex = _previousIndex;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _previousIndex, // Always show the actual screen in the background
            children: _screens,
          ),
          AnimatedSlide(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            offset: _showAIAssistant ? Offset.zero : const Offset(0, 1.2),
            child: AIAssistantScreen(
              onClose: _closeAIAssistant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 2) {
            _onAddPressed();
          } else {
            setState(() {
              _showAIAssistant = false;
              _currentIndex = index;
              _previousIndex = index;
            });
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
