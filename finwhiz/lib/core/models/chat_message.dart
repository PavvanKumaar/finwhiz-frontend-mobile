import 'transaction_model.dart';

enum PendingTransactionStatus { awaitingConfirmation, confirmed, cancelled }

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  /// Non-null when this assistant message is offering a parsed transaction
  /// for the user to confirm before it's actually created.
  final ExtractedTransaction? pendingTransaction;
  PendingTransactionStatus pendingStatus;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.pendingTransaction,
    this.pendingStatus = PendingTransactionStatus.awaitingConfirmation,
  }) : timestamp = timestamp ?? DateTime.now();
}
