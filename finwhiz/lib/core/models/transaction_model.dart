import 'package:flutter/material.dart';

import '../utils/category_ui.dart';

class TransactionItemModel {
  final String itemName;
  final int quantity;
  final double pricePerUnit;
  final double totalPrice;
  final String? category;

  TransactionItemModel({
    required this.itemName,
    this.quantity = 1,
    required this.pricePerUnit,
    required this.totalPrice,
    this.category,
  });

  factory TransactionItemModel.fromJson(Map<String, dynamic> json) {
    return TransactionItemModel(
      itemName: json['item_name'] as String,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      pricePerUnit: (json['price_per_unit'] as num).toDouble(),
      totalPrice: (json['total_price'] as num).toDouble(),
      category: json['category'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'item_name': itemName,
        'quantity': quantity,
        'price_per_unit': pricePerUnit,
        'total_price': totalPrice,
        if (category != null) 'category': category,
      };
}

/// Canonical transaction model matching the backend's
/// `TransactionResponse`/`TransactionCreate` schemas.
class TransactionModel {
  final int? id;
  final double amount;
  final String paidTo;
  final String? eventName;
  final String? notes;
  final String debitCredit; // 'debit' | 'credit'
  final String? people;
  final double? whoOwesHowMuch;
  final double? iOweHowMuch;
  final String category;
  final DateTime date;
  final bool isMultipleItems;
  final List<TransactionItemModel> items;

  TransactionModel({
    this.id,
    required this.amount,
    required this.paidTo,
    this.eventName,
    this.notes,
    required this.debitCredit,
    this.people,
    this.whoOwesHowMuch,
    this.iOweHowMuch,
    required this.category,
    required this.date,
    this.isMultipleItems = false,
    this.items = const [],
  });

  /// Signed for UI display: positive for income (credit), negative for
  /// expense (debit). The backend always stores `amount` as positive.
  double get signedAmount => debitCredit == 'credit' ? amount.abs() : -amount.abs();

  String get title => paidTo;

  IconData get icon => categoryIcon(category);
  Color get color => categoryColor(category);

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int?,
      amount: (json['amount'] as num).toDouble(),
      paidTo: json['paid_to'] as String,
      eventName: json['event_name'] as String?,
      notes: json['notes'] as String?,
      debitCredit: json['debit_credit'] as String,
      people: json['people'] as String?,
      whoOwesHowMuch: (json['who_owes_how_much'] as num?)?.toDouble(),
      iOweHowMuch: (json['i_owe_how_much'] as num?)?.toDouble(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      isMultipleItems: json['is_multiple_items'] as bool? ?? false,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => TransactionItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  /// Body for `POST /transactions/create`.
  Map<String, dynamic> toCreateJson() {
    return {
      'amount': amount,
      'paid_to': paidTo,
      if (eventName != null && eventName!.isNotEmpty) 'event_name': eventName,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      'debit_credit': debitCredit,
      if (people != null && people!.isNotEmpty) 'people': people,
      if (whoOwesHowMuch != null) 'who_owes_how_much': whoOwesHowMuch,
      if (iOweHowMuch != null) 'i_owe_how_much': iOweHowMuch,
      'category': category,
      'date': date.toIso8601String(),
      'is_multiple_items': isMultipleItems,
      if (items.isNotEmpty) 'items': items.map((i) => i.toJson()).toList(),
    };
  }
}

/// A transaction draft parsed by `POST /transactions/extract` from a
/// free-form chat message (e.g. "I spent $20 on lunch at McDonald's").
/// Never persisted on its own — the UI shows it for confirmation, then
/// submits it through the normal create flow.
class ExtractedTransaction {
  final double amount;
  final String paidTo;
  final String category;
  final String debitCredit;
  final DateTime date;
  final String? notes;

  ExtractedTransaction({
    required this.amount,
    required this.paidTo,
    required this.category,
    required this.debitCredit,
    required this.date,
    this.notes,
  });

  factory ExtractedTransaction.fromJson(Map<String, dynamic> json) {
    return ExtractedTransaction(
      amount: (json['amount'] as num).toDouble(),
      paidTo: json['paid_to'] as String,
      category: json['category'] as String,
      debitCredit: json['debit_credit'] as String,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
    );
  }

  TransactionModel toTransactionModel() => TransactionModel(
        amount: amount,
        paidTo: paidTo,
        category: category,
        debitCredit: debitCredit,
        date: date,
        notes: notes,
      );
}
