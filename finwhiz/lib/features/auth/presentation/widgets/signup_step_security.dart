// lib/features/auth/presentation/widgets/signup_step_security.dart
//
// §4.4  Form 3 (Password Security):
//        - Password + Confirm Password inputs
//        - Matching validation
//        - Strength indicator
//        - Inline error reporting

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../../../shared/widgets/animated_input_field.dart';
import '../../providers/signup_provider.dart';

class SignupStepSecurity extends StatefulWidget {
  const SignupStepSecurity({
    super.key,
    required this.onContinue,
  });

  final VoidCallback onContinue;

  @override
  State<SignupStepSecurity> createState() => _SignupStepSecurityState();
}

class _SignupStepSecurityState extends State<SignupStepSecurity> {
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  String? _error;
  double _strength = 0.0;

  @override
  void initState() {
    super.initState();
    // Pre-fill if user navigated back
    final p = context.read<SignupProvider>();
    if (p.password.isNotEmpty) {
      _passwordCtrl.text = p.password;
      _updateStrength(p.password);
    }
    _passwordCtrl.addListener(() => _updateStrength(_passwordCtrl.text));
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _updateStrength(String pw) {
    double s = 0;
    if (pw.length >= 8) s += 0.25;
    if (pw.contains(RegExp(r'[A-Z]'))) s += 0.25;
    if (pw.contains(RegExp(r'[0-9]'))) s += 0.25;
    if (pw.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) s += 0.25;
    setState(() => _strength = s);
  }

  Color _strengthColor(SystematicClarityTheme sc) {
    if (_strength < 0.5) return sc.error;
    if (_strength < 0.75) return sc.warning;
    return sc.success;
  }

  String _strengthLabel() {
    if (_strength < 0.25) return '';
    if (_strength < 0.5) return 'Weak';
    if (_strength < 0.75) return 'Fair';
    if (_strength < 1.0) return 'Strong';
    return 'Very Strong';
  }

  void _onContinue() {
    setState(() => _error = null);
    final password = _passwordCtrl.text;
    final confirm  = _confirmCtrl.text;

    if (password.isEmpty) {
      setState(() => _error = 'Please enter a password.');
      return;
    }
    if (password.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    // Store in provider
    final provider = context.read<SignupProvider>();
    provider.password = password;
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ── Step heading ──────────────────────────────────────────────────────
        Text('Secure Your Account', style: sc.headlineLG),
        const SizedBox(height: 6),
        Text(
          'Choose a strong password to protect your FinWhiz account.',
          style: sc.bodySM,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),

        // ── Password ──────────────────────────────────────────────────────────
        AnimatedInputField(
          controller: _passwordCtrl,
          hint: 'Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 8),

        // ── Strength indicator ────────────────────────────────────────────────
        if (_passwordCtrl.text.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _strength,
                    backgroundColor: sc.outlineVariant.withValues(alpha: 0.4),
                    color: _strengthColor(sc),
                    minHeight: 4,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _strengthLabel(),
                style: sc.bodySM.copyWith(color: _strengthColor(sc)),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],

        const SizedBox(height: 6),

        // ── Confirm Password ──────────────────────────────────────────────────
        AnimatedInputField(
          controller: _confirmCtrl,
          hint: 'Confirm Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _onContinue(),
        ),

        // ── Inline error ──────────────────────────────────────────────────────
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: sc.bodySM.copyWith(color: sc.error),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 24),

        // ── Password requirements ─────────────────────────────────────────────
        _PasswordRequirements(password: _passwordCtrl.text, sc: sc),
        const SizedBox(height: 24),

        // ── Continue button ───────────────────────────────────────────────────
        AnimatedButton(
          label: 'Continue',
          onPressed: _onContinue,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _PasswordRequirements extends StatelessWidget {
  const _PasswordRequirements({required this.password, required this.sc});
  final String password;
  final SystematicClarityTheme sc;

  @override
  Widget build(BuildContext context) {
    final checks = [
      (label: 'At least 8 characters', met: password.length >= 8),
      (label: 'One uppercase letter', met: password.contains(RegExp(r'[A-Z]'))),
      (label: 'One number', met: password.contains(RegExp(r'[0-9]'))),
      (label: 'One special character', met: password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: sc.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: sc.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Password requirements', style: sc.labelSM.copyWith(color: sc.onSurfaceVariant)),
          const SizedBox(height: 10),
          ...checks.map((c) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(
                  c.met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: c.met ? sc.success : sc.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  c.label,
                  style: sc.bodySM.copyWith(
                    color: c.met ? sc.onSurface : sc.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
