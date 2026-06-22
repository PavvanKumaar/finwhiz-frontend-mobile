import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/providers/finance_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/utils.dart';
import '../../shared/widgets/hover_scale_wrapper.dart';

class AllTransactionsScreen extends StatelessWidget {
  const AllTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final transactions = provider.recentTransactions; // For demo, we show all

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'All Transactions',
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24.0),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final tx = transactions[index];
          return HoverScaleWrapper(
            onTap: () => showComingSoonSnackBar(context),
            child: Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: tx.color,
                  child: Icon(tx.icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(DateFormat('MMM dd, yyyy • hh:mm a').format(tx.date)),
              trailing: Text(
                '${tx.amount > 0 ? '+' : ''}${currencyFormat.format(tx.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: tx.amount > 0 ? Colors.green : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ));
        },
      ),
    );
  }
}
