import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/tracker_models.dart';
import '../../core/providers/tracker_provider.dart';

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
  AssetType _selectedType = AssetType.stock;
  DateTime? _maturityDate;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _valueCtrl.dispose();
    _institutionCtrl.dispose();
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final value = double.tryParse(_valueCtrl.text.trim());
    if (value == null || value < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid current value.')),
      );
      return;
    }

    final asset = AssetModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      type: _selectedType,
      currentValue: value,
      institution: _institutionCtrl.text.trim(),
      changePercent: 0.0,
      maturityDate: _maturityDate,
    );

    Provider.of<TrackerProvider>(context, listen: false).addAsset(asset);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${asset.name} added to portfolio!'),
        backgroundColor: TrackerColors.secondary,
      ),
    );
    Navigator.of(context).pop();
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
                    _FieldLabel('Asset Name'),
                    const SizedBox(height: 6),
                    _InputField(
                      controller: _nameCtrl,
                      hint: 'e.g., Apple Inc. Stocks',
                      validator: (v) =>
                      (v == null || v.trim().isEmpty)
                          ? 'Enter asset name'
                          : null,
                    ),
                    const SizedBox(height: 16),

                    // Asset Type + Current Value (side by side)
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel('Asset Type'),
                              const SizedBox(height: 6),
                              _TypeDropdown(
                                value: _selectedType,
                                onChanged: (t) =>
                                    setState(() => _selectedType = t!),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _FieldLabel('Current Value (\$)'),
                              const SizedBox(height: 6),
                              _InputField(
                                controller: _valueCtrl,
                                hint: '0.00',
                                keyboardType:
                                const TextInputType.numberWithOptions(
                                    decimal: true),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Enter value';
                                  }
                                  if (double.tryParse(v.trim()) == null) {
                                    return 'Invalid number';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Institution
                    _FieldLabel('Institution'),
                    const SizedBox(height: 6),
                    _InputField(
                      controller: _institutionCtrl,
                      hint: 'e.g., J.P. Morgan',
                    ),
                    const SizedBox(height: 16),

                    // Maturity Date (only for FD)
                    if (_selectedType == AssetType.fixedDeposit) ...[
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
                        onPressed: _submit,
                        icon: const Text(
                          'Add to Portfolio',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        label: const Icon(Icons.arrow_forward, size: 18),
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