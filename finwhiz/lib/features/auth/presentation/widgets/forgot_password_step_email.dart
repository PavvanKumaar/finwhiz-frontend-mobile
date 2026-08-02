import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../../../shared/widgets/animated_input_field.dart';
import '../../providers/forgot_password_provider.dart';

class ForgotPasswordStepEmail extends StatefulWidget {
  const ForgotPasswordStepEmail({super.key});

  @override
  State<ForgotPasswordStepEmail> createState() => _ForgotPasswordStepEmailState();
}

class _ForgotPasswordStepEmailState extends State<ForgotPasswordStepEmail> {
  final _emailCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  bool _isValidEmail(String e) => RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$').hasMatch(e);

  Future<void> _onSubmit() async {
    setState(() => _error = null);
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Please enter your email address.');
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _error = 'Please enter a valid email address.');
      return;
    }

    final provider = context.read<ForgotPasswordProvider>();
    final success = await provider.requestOtp(email);
    if (!mounted) return;
    if (!success) {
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
        Text('Forgot Password?', style: sc.headlineLG),
        const SizedBox(height: 6),
        Text(
          'Enter the email associated with your account and we\'ll send you a verification code.',
          style: sc.bodySM,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        AnimatedInputField(
          controller: _emailCtrl,
          hint: 'Email Address',
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _onSubmit(),
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(_error!, style: sc.bodySM.copyWith(color: sc.error), textAlign: TextAlign.center),
        ],
        const SizedBox(height: 24),
        AnimatedButton(
          label: 'Send Code',
          onPressed: _onSubmit,
          isLoading: provider.isLoading,
        ),
      ],
    );
  }
}
