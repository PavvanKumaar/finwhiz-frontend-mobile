// lib/features/auth/presentation/widgets/signup_step_profile.dart
//
// §4.5  Form 4 (Profile Details & Preferences):
//        - Country selection
//        - Language preference
//        - Currency dropdown
//        - Multi-select "How do you want to use FinWhiz?" questionnaire
//        - "Complete Signup" submits all accumulated data

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../providers/signup_provider.dart';

class SignupStepProfile extends StatefulWidget {
  const SignupStepProfile({
    super.key,
    required this.onComplete,
  });

  final VoidCallback onComplete;

  @override
  State<SignupStepProfile> createState() => _SignupStepProfileState();
}

class _SignupStepProfileState extends State<SignupStepProfile> {
  String? _country;
  String? _language;
  String? _currency;
  final Set<String> _usageGoals = {};
  String? _error;

  // ── Data Options ─────────────────────────────────────────────────────────────
  static const _countries = [
    'India', 'United States', 'United Kingdom', 'Canada', 'Australia',
    'Germany', 'France', 'Singapore', 'UAE', 'Other',
  ];

  static const _languages = [
    'English', 'Hindi', 'Spanish', 'French', 'German',
    'Arabic', 'Portuguese', 'Mandarin', 'Japanese', 'Other',
  ];

  static const _currencies = [
    'INR — ₹', 'USD — \$', 'EUR — €', 'GBP — £', 'AUD — A\$',
    'SGD — S\$', 'CAD — C\$', 'AED — د.إ', 'JPY — ¥', 'Other',
  ];

  static const _goalOptions = [
    (icon: Icons.account_balance_wallet_outlined, label: 'Personal Budgeting'),
    (icon: Icons.receipt_long_outlined,           label: 'Expense Tracking'),
    (icon: Icons.trending_up_rounded,             label: 'Investment Monitoring'),
    (icon: Icons.business_center_outlined,        label: 'Small Business'),
    (icon: Icons.savings_outlined,                label: 'Savings Goals'),
    (icon: Icons.credit_card_outlined,            label: 'Debt Management'),
  ];

  @override
  void initState() {
    super.initState();
    // Pre-fill from provider (back-navigation)
    final p = context.read<SignupProvider>();
    _country  = p.country.isEmpty  ? null : p.country;
    _language = p.language.isEmpty ? null : p.language;
    _currency = p.currency.isEmpty ? null : p.currency;
    _usageGoals.addAll(p.usageGoals);
  }

  Future<void> _onComplete() async {
    setState(() => _error = null);

    if (_country == null) {
      setState(() => _error = 'Please select your country.');
      return;
    }
    if (_language == null) {
      setState(() => _error = 'Please select your language.');
      return;
    }
    if (_currency == null) {
      setState(() => _error = 'Please select your preferred currency.');
      return;
    }
    if (_usageGoals.isEmpty) {
      setState(() => _error = 'Please select at least one usage goal.');
      return;
    }

    // Store in provider
    final provider = context.read<SignupProvider>();
    provider.country    = _country!;
    provider.language   = _language!;
    provider.currency   = _currency!;
    provider.usageGoals = _usageGoals.toList();

    final success = await provider.completeSignup();
    if (!mounted) return;

    if (success) {
      widget.onComplete();
    } else {
      setState(() => _error = provider.signupError ?? 'Signup failed. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<SignupProvider>();
    final isLoading = provider.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Step heading ──────────────────────────────────────────────────────
        Text('Your Profile', style: sc.headlineLG),
        const SizedBox(height: 6),
        Text(
          'Help us personalize your FinWhiz experience.',
          style: sc.bodySM,
          textAlign: TextAlign.left,
        ),
        const SizedBox(height: 28),

        // ── Country ───────────────────────────────────────────────────────────
        _DropdownField(
          label: 'Country',
          hint: 'Select your country',
          icon: Icons.public_rounded,
          value: _country,
          items: _countries,
          sc: sc,
          onChanged: (v) => setState(() => _country = v),
        ),
        const SizedBox(height: 14),

        // ── Language ──────────────────────────────────────────────────────────
        _DropdownField(
          label: 'Language',
          hint: 'Select your language',
          icon: Icons.language_rounded,
          value: _language,
          items: _languages,
          sc: sc,
          onChanged: (v) => setState(() => _language = v),
        ),
        const SizedBox(height: 14),

        // ── Currency ──────────────────────────────────────────────────────────
        _DropdownField(
          label: 'Preferred Currency',
          hint: 'Select currency',
          icon: Icons.currency_exchange_rounded,
          value: _currency,
          items: _currencies,
          sc: sc,
          onChanged: (v) => setState(() => _currency = v),
        ),
        const SizedBox(height: 24),

        // ── Usage Goals (multi-select) ─────────────────────────────────────────
        Text(
          'How do you want to use FinWhiz?',
          style: sc.labelMD,
        ),
        const SizedBox(height: 4),
        Text('Select all that apply.', style: sc.bodySM),
        const SizedBox(height: 12),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _goalOptions.map((g) {
            final selected = _usageGoals.contains(g.label);
            return GestureDetector(
              onTap: () => setState(() {
                if (selected) {
                  _usageGoals.remove(g.label);
                } else {
                  _usageGoals.add(g.label);
                }
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? sc.primary.withValues(alpha: 0.1) : sc.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected ? sc.primary : sc.outlineVariant,
                    width: selected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      g.icon,
                      size: 16,
                      color: selected ? sc.primary : sc.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      g.label,
                      style: sc.labelSM.copyWith(
                        color: selected ? sc.primary : sc.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),

        // ── Inline error ──────────────────────────────────────────────────────
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(
            _error!,
            style: sc.bodySM.copyWith(color: sc.error),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 28),

        // ── Complete Signup button ─────────────────────────────────────────────
        AnimatedButton(
          label: 'Complete Signup',
          onPressed: _onComplete,
          isLoading: isLoading,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ── Custom dropdown field ──────────────────────────────────────────────────────
class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.hint,
    required this.icon,
    required this.value,
    required this.items,
    required this.sc,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final IconData icon;
  final String? value;
  final List<String> items;
  final SystematicClarityTheme sc;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: sc.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sc.outlineVariant),
          ),
          child: DropdownButtonFormField<String>(
            initialValue: value,
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: sc.onSurfaceVariant, size: 20),
              hintText: hint,
              hintStyle: sc.bodySM.copyWith(color: sc.onSurfaceVariant.withValues(alpha: 0.7)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
            style: sc.bodyMD.copyWith(color: sc.onSurface),
            dropdownColor: sc.surfaceContainerLowest,
            icon: Icon(Icons.expand_more_rounded, color: sc.onSurfaceVariant),
            items: items.map((item) => DropdownMenuItem(
              value: item,
              child: Text(item, style: sc.bodyMD.copyWith(color: sc.onSurface)),
            )).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
