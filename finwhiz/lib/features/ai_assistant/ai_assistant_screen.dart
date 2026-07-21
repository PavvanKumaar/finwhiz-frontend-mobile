import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/models/chat_message.dart';
import '../../core/models/transaction_model.dart';
import '../../core/providers/finance_provider.dart';
import '../transactions/add_transaction_sheet.dart';
import '../transactions/data/transaction_api.dart';
import 'data/chat_api.dart';

class AIAssistantScreen extends StatefulWidget {
  final VoidCallback onClose;

  const AIAssistantScreen({super.key, required this.onClose});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final _chatApi = ChatApi();
  final _transactionApi = TransactionApi();
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isSending = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isSending = true;
    });
    _inputController.clear();
    _scrollToBottom();

    try {
      // Check first whether this reads as a transaction to log, rather
      // than a question — if so, skip the chatbot round-trip and offer a
      // confirmation card instead.
      ExtractedTransaction? extracted;
      try {
        extracted = await _transactionApi.extractTransaction(text);
      } catch (_) {
        extracted = null; // best-effort — fall back to normal chat
      }

      if (extracted != null) {
        final amount = extracted.amount.toStringAsFixed(2);
        final verb = extracted.debitCredit == 'credit' ? 'income' : 'expense';
        setState(() => _messages.add(ChatMessage(
              text: 'Log \$$amount $verb at "${extracted!.paidTo}" under ${extracted.category}?',
              isUser: false,
              pendingTransaction: extracted,
            )));
      } else {
        final reply = await _chatApi.sendQuery(text);
        setState(() => _messages.add(ChatMessage(text: reply, isUser: false)));
      }
    } catch (e) {
      setState(() => _messages.add(ChatMessage(text: e.toString(), isUser: false)));
    } finally {
      setState(() => _isSending = false);
      _scrollToBottom();
    }
  }

  Future<void> _confirmTransaction(ChatMessage message) async {
    final extracted = message.pendingTransaction;
    if (extracted == null) return;
    try {
      await context.read<FinanceProvider>().addTransaction(extracted.toTransactionModel());
      setState(() => message.pendingStatus = PendingTransactionStatus.confirmed);
    } catch (e) {
      setState(() => _messages.add(ChatMessage(text: 'Could not add that: $e', isUser: false)));
    }
    _scrollToBottom();
  }

  void _cancelTransaction(ChatMessage message) {
    setState(() => message.pendingStatus = PendingTransactionStatus.cancelled);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _openAddTransaction(bool isExpense) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddTransactionSheet(initialIsExpense: isExpense),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            // TopAppBar
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.account_balance_wallet, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'FinWhiz',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: widget.onClose,
                  ),
                ],
              ),
            ),

            // Main Content Area
            Expanded(
              child: _messages.isEmpty
                  ? _buildWelcome(context, theme, colorScheme)
                  : _buildMessageList(theme, colorScheme),
            ),

            // Fixed Input Area
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    theme.scaffoldBackgroundColor,
                    theme.scaffoldBackgroundColor,
                    theme.scaffoldBackgroundColor.withOpacity(0.0),
                  ],
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.cardTheme.color,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        onSubmitted: (_) => _send(),
                        textInputAction: TextInputAction.send,
                        decoration: const InputDecoration(
                          hintText: 'Ask AI...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: _isSending
                          ? SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: colorScheme.primary),
                            )
                          : Icon(Icons.send, color: colorScheme.primary),
                      onPressed: _isSending ? null : _send,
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

  Widget _buildWelcome(BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      children: [
        Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withOpacity(0.1),
              ),
              child: Icon(Icons.smart_toy, size: 32, color: colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              'How can I help you today?',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.textTheme.displayLarge?.color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Ask me about your spending, log a new transaction, or analyze your budget.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        const SizedBox(height: 32),
        Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildActionChip(
                    context,
                    icon: Icons.receipt_long,
                    label: 'Log Expense',
                    iconColor: Colors.red.shade700,
                    iconBgColor: Colors.red.shade100,
                    onTap: () => _openAddTransaction(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionChip(
                    context,
                    icon: Icons.payments,
                    label: 'Log Income',
                    iconColor: Colors.teal.shade700,
                    iconBgColor: Colors.teal.shade100,
                    onTap: () => _openAddTransaction(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildActionChip(
                    context,
                    icon: Icons.pie_chart,
                    label: 'Check Budget',
                    iconColor: colorScheme.primary,
                    iconBgColor: colorScheme.primary.withOpacity(0.1),
                    onTap: () {
                      _inputController.text = 'How is my budget looking this month?';
                      _send();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMessageList(ThemeData theme, ColorScheme colorScheme) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final hasPending = message.pendingTransaction != null;
        return Align(
          alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * (hasPending ? 0.85 : 0.75),
            ),
            decoration: BoxDecoration(
              color: message.isUser ? colorScheme.primary : theme.cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: message.isUser ? null : Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message.text,
                  style: TextStyle(
                    color: message.isUser ? Colors.white : theme.textTheme.bodyLarge?.color,
                  ),
                ),
                if (hasPending) ..._buildPendingTransactionActions(context, message, theme, colorScheme),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildPendingTransactionActions(
    BuildContext context,
    ChatMessage message,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    switch (message.pendingStatus) {
      case PendingTransactionStatus.confirmed:
        return [
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.check_circle, size: 16, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text('Added', style: TextStyle(fontSize: 12, color: colorScheme.primary)),
            ],
          ),
        ];
      case PendingTransactionStatus.cancelled:
        return [
          const SizedBox(height: 8),
          Text('Not logged.', style: theme.textTheme.bodySmall),
        ];
      case PendingTransactionStatus.awaitingConfirmation:
        return [
          const SizedBox(height: 4),
          Text(
            DateFormat('MMM dd, yyyy').format(message.pendingTransaction!.date),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton(
                onPressed: () => _cancelTransaction(message),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text('Cancel', style: TextStyle(fontSize: 13)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _confirmTransaction(message),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: const Text('Confirm', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ];
    }
  }

  Widget _buildActionChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color iconColor,
    required Color iconBgColor,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
          borderRadius: BorderRadius.circular(12),
          color: theme.cardTheme.color,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
