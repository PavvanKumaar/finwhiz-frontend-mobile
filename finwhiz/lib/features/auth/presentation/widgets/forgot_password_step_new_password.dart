import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../../../shared/widgets/animated_input_field.dart';
import '../../providers/forgot_password_provider.dart';

class ForgotPasswordStepNewPassword extends StatefulWidget {
  const ForgotPasswordStepNewPassword({super.key});

  @override
  State<ForgotPasswordStepNewPassword> createState() => _ForgotPasswordStepNewPasswordState();
}

class _ForgotPasswordStepNewPasswordState extends State<ForgotPasswordStepNewPassword> {
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;
  double _strength = 0.0;

  @override
  void initState() {
    super.initState();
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

  Future<void> _onSubmit() async {
    setState(() => _error = null);
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;

    if (password.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    final provider = context.read<ForgotPasswordProvider>();
    final success = await provider.resetPassword(password);
    if (!mounted) return;
    if (success) {
      context.go('/login');
    } else {
      setState(() => _error = provider.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<ForgotPasswordProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Set a New Password', style: sc.headlineLG),
        const SizedBox(height: 6),
        Text('Choose a strong password to protect your FinWhiz account.',
            style: sc.bodySM, textAlign: TextAlign.center),
        const SizedBox(height: 28),
        AnimatedInputField(
          controller: _passwordCtrl,
          hint: 'New Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: true,
          textInputAction: TextInputAction.next,
        ),
        if (_passwordCtrl.text.isNotEmpty) ...[
          const SizedBox(height: 8),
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
              Text(_strengthLabel(), style: sc.bodySM.copyWith(color: _strengthColor(sc))),
            ],
          ),
        ],
        const SizedBox(height: 14),
        AnimatedInputField(
          controller: _confirmCtrl,
          hint: 'Confirm New Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _onSubmit(),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: sc.bodySM.copyWith(color: sc.error), textAlign: TextAlign.center),
        ],
        const SizedBox(height: 24),
        AnimatedButton(label: 'Reset Password', onPressed: _onSubmit, isLoading: provider.isLoading),
      ],
    );
  }
}
