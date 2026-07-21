import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/tracker_models.dart';
import '../../core/providers/tracker_provider.dart';

/// Only [AssetType.stock] and [AssetType.fixedDeposit] have a matching
/// backend model — crypto/property/bonds have no backend endpoint, so
/// those stay local-only entries for this session (flagged in the UI).
class AddAssetScreen extends StatefulWidget {
  const AddAssetScreen({super.key});

  @override
  State<AddAssetScreen> createState() => _AddAssetScreenState();
}

class _AddAssetScreenState extends State<AddAssetScreen> {
  final _formKey         = GlobalKey<FormState>();
  final _nameCtrl        = TextEditingController();
  final _valueCtrl       = TextEditingController();
  final _institutionCtrl = TextEditingController();

  // Stock-only fields
  final _symbolCtrl    = TextEditingController();
  final _quantityCtrl  = TextEditingController();
  final _buyPriceCtrl  = TextEditingController();

  // Fixed-deposit-only fields
  final _interestRateCtrl  = TextEditingController();
  final _tenureMonthsCtrl  = TextEditingController();
  final _maturityAmountCtrl = TextEditingController();

  AssetType _selectedType = AssetType.stock;
  DateTime? _maturityDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valueCtrl.dispose();
    _institutionCtrl.dispose();
    _symbolCtrl.dispose();
    _quantityCtrl.dispose();
    _buyPriceCtrl.dispose();
    _interestRateCtrl.dispose();
    _tenureMonthsCtrl.dispose();
    _maturityAmountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMaturityDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2040),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: TrackerColors.primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _maturityDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final tracker = Provider.of<TrackerProvider>(context, listen: false);
    setState(() => _isSaving = true);
    try {
      switch (_selectedType) {
        case AssetType.stock:
          await tracker.addStockAsset(
            symbol: _symbolCtrl.text.trim().toUpperCase(),
            name: _nameCtrl.text.trim(),
            quantity: double.parse(_quantityCtrl.text.trim()),
            buyPrice: double.parse(_buyPriceCtrl.text.trim()),
            sector: _institutionCtrl.text.trim(),
          );
          break;
        case AssetType.fixedDeposit:
          if (_maturityDate == null) {
            throw Exception('Select a maturity date.');
          }
          await tracker.addFdAsset(
            bankName: _institutionCtrl.text.trim().isEmpty
                ? _nameCtrl.text.trim()
                : _institutionCtrl.text.trim(),
            principalAmount: double.parse(_valueCtrl.text.trim()),
            interestRate: double.parse(_interestRateCtrl.text.trim()),
            tenureMonths: int.parse(_tenureMonthsCtrl.text.trim()),
            maturityDate: _maturityDate!,
            maturityAmount: double.parse(_maturityAmountCtrl.text.trim()),
          );
          break;
        case AssetType.crypto:
        case AssetType.property:
        case AssetType.bonds:
          tracker.addLocalAsset(AssetModel(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: _nameCtrl.text.trim(),
            type: _selectedType,
            currentValue: double.parse(_valueCtrl.text.trim()),
            institution: _institutionCtrl.text.trim(),
            changePercent: 0.0,
          ));
          break;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_nameCtrl.text.trim()} added to portfolio!'),
          backgroundColor: TrackerColors.secondary,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TrackerColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back,
              color: TrackerColors.onSurfaceVariant),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'FinWhiz',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: TrackerColors.primary,
          ),
        ),
        centerTitle: false,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: TrackerColors.outlineVariant),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Title ────────────────────────────────────────────────
              const Text(
                'Add New Asset',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: TrackerColors.onSurface,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Update your portfolio by adding a new financial '
                    'instrument or holding.',
                style: TextStyle(
                  fontSize: 14,
                  color: TrackerColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),

              // ── Form Card ────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: TrackerColors.outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Asset Name
                    _FieldLabel(_selectedType == AssetType.stock ? 'Stock Name' : 'Asset Name'),
                    const SizedBox(height: 6),
                    _InputField(
                      controller: _nameCtrl,
                      hint: _selectedType == AssetType.stock
                          ? 'e.g., Apple Inc.'
                          : 'e.g., Apple Inc. Stocks',
                      validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? 'Enter asset name'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Asset Type
                    _FieldLabel('Asset Type'),
                    const SizedBox(height: 6),
                    _TypeDropdown(
                      value: _selectedType,
                      onChanged: (t) => setState(() => _selectedType = t!),
                    ),
                    if (_selectedType != AssetType.stock &&
                        _selectedType != AssetType.fixedDeposit) ...[
                      const SizedBox(height: 4),
                      const Text(
                        'This type isn\'t backed by the server yet — it will '
                        'only be kept for this session.',
                        style: TextStyle(fontSize: 11, color: TrackerColors.onSurfaceVariant),
                      ),
                    ],
                    const SizedBox(height: 16),

                    if (_selectedType == AssetType.stock) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('Ticker Symbol'),
                                const SizedBox(height: 6),
                                _InputField(
                                  controller: _symbolCtrl,
                                  hint: 'e.g., AAPL',
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('Sector'),
                                const SizedBox(height: 6),
                                _InputField(controller: _institutionCtrl, hint: 'e.g., Tech'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('Quantity'),
                                const SizedBox(height: 6),
                                _InputField(
                                  controller: _quantityCtrl,
                                  hint: '0',
                                  keyboardType: TextInputType.number,
                                  validator: _requiredNumberValidator,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('Buy Price (\$)'),
                                const SizedBox(height: 6),
                                _InputField(
                                  controller: _buyPriceCtrl,
                                  hint: '0.00',
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  validator: _requiredNumberValidator,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
                      _FieldLabel(_selectedType == AssetType.fixedDeposit
                          ? 'Principal Amount (\$)'
                          : 'Current Value (\$)'),
                      const SizedBox(height: 6),
                      _InputField(
                        controller: _valueCtrl,
                        hint: '0.00',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: _requiredNumberValidator,
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel('Institution'),
                      const SizedBox(height: 6),
                      _InputField(
                        controller: _institutionCtrl,
                        hint: 'e.g., J.P. Morgan',
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Fixed-deposit-only fields
                    if (_selectedType == AssetType.fixedDeposit) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('Interest Rate (%)'),
                                const SizedBox(height: 6),
                                _InputField(
                                  controller: _interestRateCtrl,
                                  hint: '0.0',
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  validator: _requiredNumberValidator,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _FieldLabel('Tenure (Months)'),
                                const SizedBox(height: 6),
                                _InputField(
                                  controller: _tenureMonthsCtrl,
                                  hint: '12',
                                  keyboardType: TextInputType.number,
                                  validator: _requiredNumberValidator,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel('Maturity Amount (\$)'),
                      const SizedBox(height: 6),
                      _InputField(
                        controller: _maturityAmountCtrl,
                        hint: '0.00',
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: _requiredNumberValidator,
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel('Maturity Date'),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: _pickMaturityDate,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: TrackerColors.surfaceLowest,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: TrackerColors.outlineVariant),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _maturityDate == null
                                      ? 'Select date'
                                      : '${_maturityDate!.day.toString().padLeft(2, '0')} / '
                                      '${_maturityDate!.month.toString().padLeft(2, '0')} / '
                                      '${_maturityDate!.year}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _maturityDate == null
                                        ? TrackerColors.onSurfaceVariant
                                        : TrackerColors.onSurface,
                                  ),
                                ),
                              ),
                              const Icon(Icons.calendar_today_outlined,
                                  size: 18,
                                  color: TrackerColors.onSurfaceVariant),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Submit
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _submit,
                        icon: _isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text(
                                'Add to Portfolio',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                        label: _isSaving
                            ? const SizedBox.shrink()
                            : const Icon(Icons.arrow_forward, size: 18),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: TrackerColors.primaryContainer,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _requiredNumberValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (double.tryParse(v.trim()) == null) return 'Invalid number';
    return null;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable helpers
// ─────────────────────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        color: TrackerColors.onSurfaceVariant,
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _InputField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
          fontSize: 14, color: TrackerColors.onSurface),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
            color: TrackerColors.onSurfaceVariant, fontSize: 14),
        filled: true,
        fillColor: TrackerColors.surfaceLowest,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: TrackerColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: TrackerColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: TrackerColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: TrackerColors.error),
        ),
      ),
    );
  }
}

class _TypeDropdown extends StatelessWidget {
  final AssetType value;
  final ValueChanged<AssetType?> onChanged;

  const _TypeDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<AssetType>(
      value: value,
      onChanged: onChanged,
      style: const TextStyle(
          fontSize: 14, color: TrackerColors.onSurface),
      decoration: InputDecoration(
        filled: true,
        fillColor: TrackerColors.surfaceLowest,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: TrackerColors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: TrackerColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
          const BorderSide(color: TrackerColors.primary, width: 1.5),
        ),
      ),
      items: AssetType.values
          .map(
            (t) => DropdownMenuItem(
          value: t,
          child: Text(t.label),
        ),
      )
          .toList(),
    );
  }
}
