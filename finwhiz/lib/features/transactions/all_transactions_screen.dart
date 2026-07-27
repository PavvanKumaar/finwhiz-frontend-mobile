import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/providers/currency_provider.dart';
import '../../core/providers/finance_provider.dart';
import '../../shared/widgets/custom_app_bar.dart';
import '../../shared/utils.dart';
import '../../shared/widgets/hover_scale_wrapper.dart';

class AllTransactionsScreen extends StatelessWidget {
  const AllTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final currencyFormat = context.watch<CurrencyProvider>().numberFormat;
    final transactions = provider.recentTransactions;

    return Scaffold(
      appBar: const CustomAppBar(
        title: 'All Transactions',
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadTransactions(),
        child: provider.isLoading && transactions.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : provider.errorMessage != null && transactions.isEmpty
                ? _ErrorState(
                    message: provider.errorMessage!,
                    onRetry: () => provider.loadTransactions(),
                  )
                : transactions.isEmpty
                    ? const Center(child: Text('No transactions yet.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(24.0),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final tx = transactions[index];
                          final amount = tx.signedAmount;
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
                                  '${amount > 0 ? '+' : ''}${currencyFormat.format(amount)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: amount > 0 ? Colors.green : Theme.of(context).colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
