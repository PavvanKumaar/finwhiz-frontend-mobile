import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/transaction_model.dart';
import '../../core/providers/finance_provider.dart';
import 'data/category_classifier_client.dart';

class AddTransactionSheet extends StatefulWidget {
  final bool initialIsExpense;

  const AddTransactionSheet({super.key, this.initialIsExpense = true});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _classifier = CategoryClassifierClient();
  String? _selectedCategory;
  late bool _isExpense = widget.initialIsExpense;
  bool _isSaving = false;
  String? _formError;

  // Live ML category suggestion (ws/classify-category): auto-applied until
  // the user picks a category themselves, after which it's offered as a
  // tap-to-apply hint instead of silently overriding their choice.
  bool _categoryManuallySet = false;
  CategoryPrediction? _suggestion;
  StreamSubscription<CategoryPrediction>? _predictionSub;

  static const _fallbackCategories = [
    'Food & Dining',
    'Groceries',
    'Entertainment',
    'Shopping',
    'Income',
  ];

  @override
  void initState() {
    super.initState();
    _classifier.connect();
    _predictionSub = _classifier.predictions.listen(_onPrediction);
    _titleController.addListener(_requestClassification);
    _amountController.addListener(_requestClassification);
  }

  void _requestClassification() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _suggestion = null);
      return;
    }
    _classifier.classifyDebounced(
      paidTo: title,
      debitCredit: _isExpense ? 'debit' : 'credit',
      amount: double.tryParse(_amountController.text.trim()) ?? 0.0,
    );
  }

  void _onPrediction(CategoryPrediction prediction) {
    if (!mounted || prediction.category == null || prediction.confidence < 0.4) return;
    setState(() {
      _suggestion = prediction;
      if (!_categoryManuallySet) _selectedCategory = prediction.category;
    });
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final amountStr = _amountController.text.trim();
    final amount = double.tryParse(amountStr);

    if (title.isEmpty || amount == null || amount <= 0 || _selectedCategory == null) {
      setState(() => _formError = 'Enter a title, a positive amount, and pick a category.');
      return;
    }
    setState(() {
      _formError = null;
      _isSaving = true;
    });

    try {
      await context.read<FinanceProvider>().addTransaction(TransactionModel(
            amount: amount,
            paidTo: title,
            debitCredit: _isExpense ? 'debit' : 'credit',
            category: _selectedCategory!,
            date: DateTime.now(),
          ));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _formError = e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final providerCategories = context.watch<FinanceProvider>().categories;
    final categories = providerCategories.isNotEmpty ? providerCategories : _fallbackCategories;
    _selectedCategory ??= categories.first;
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = categories.first;
    }

    final suggestion = _suggestion;
    final showSuggestionHint = suggestion?.category != null &&
        categories.contains(suggestion!.category) &&
        suggestion.category != _selectedCategory;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Add Transaction',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Expense'),
                  selected: _isExpense,
                  onSelected: (val) => setState(() {
                    _isExpense = true;
                    _requestClassification();
                  }),
                  selectedColor: Colors.red.shade100,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Income'),
                  selected: !_isExpense,
                  onSelected: (val) => setState(() {
                    _isExpense = false;
                    _requestClassification();
                  }),
                  selectedColor: Colors.green.shade100,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(hintText: 'Title (e.g. Starbucks)'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: 'Amount',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                _selectedCategory = val;
                _categoryManuallySet = true;
              });
            },
            decoration: const InputDecoration(hintText: 'Category'),
          ),
          if (showSuggestionHint) ...[
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() {
                _selectedCategory = suggestion.category;
                _categoryManuallySet = true;
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome, size: 14, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Suggested: ${suggestion.category} (${(suggestion.confidence * 100).round()}%) — tap to use',
                        style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_formError != null) ...[
            const SizedBox(height: 12),
            Text(_formError!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save Transaction'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _predictionSub?.cancel();
    _classifier.dispose();
    super.dispose();
  }
}
