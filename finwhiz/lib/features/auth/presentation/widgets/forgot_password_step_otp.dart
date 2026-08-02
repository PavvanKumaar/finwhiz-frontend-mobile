import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../providers/forgot_password_provider.dart';

class ForgotPasswordStepOtp extends StatefulWidget {
  const ForgotPasswordStepOtp({super.key});

  @override
  State<ForgotPasswordStepOtp> createState() => _ForgotPasswordStepOtpState();
}

class _ForgotPasswordStepOtpState extends State<ForgotPasswordStepOtp>
    with TickerProviderStateMixin {
  final List<TextEditingController> _ctrls = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());

  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeTX;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _shakeTX = Tween<double>(begin: 0, end: 1).animate(_shakeCtrl);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (final c in _ctrls) { c.dispose(); }
    for (final n in _nodes) { n.dispose(); }
    _shakeCtrl.dispose();
    super.dispose();
  }

  String get _fullCode => _ctrls.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _nodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _nodes[index - 1].requestFocus();
    }
    if (_fullCode.length == 6) _verify();
  }

  Future<void> _verify() async {
    final provider = context.read<ForgotPasswordProvider>();
    final code = _fullCode;
    if (code.length < 6) return;

    FocusScope.of(context).unfocus();
    final success = await provider.verifyOtp(code);
    if (!mounted) return;

    if (!success) {
      await _shakeCtrl.forward(from: 0);
      for (final c in _ctrls) { c.clear(); }
      if (mounted) _nodes[0].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<ForgotPasswordProvider>();
    final isVerifying = provider.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text('Verify your email', style: sc.headlineLG),
        const SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: sc.bodySM,
            children: [
              const TextSpan(text: 'We sent a 6-digit code to '),
              TextSpan(text: provider.email, style: sc.labelSM.copyWith(color: sc.primary)),
            ],
          ),
        ),
        const SizedBox(height: 32),
        AnimatedBuilder(
          animation: _shakeTX,
          builder: (_, child) {
            final dx = math.sin(_shakeTX.value * math.pi * 5) * 8;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (i) => _buildBox(i, sc, isVerifying)),
          ),
        ),
        if (provider.error != null) ...[
          const SizedBox(height: 10),
          Text(provider.error!, style: sc.bodySM.copyWith(color: sc.error), textAlign: TextAlign.center),
        ],
        const SizedBox(height: 24),
        AnimatedButton(label: 'Verify', onPressed: _verify, isLoading: isVerifying),
        const SizedBox(height: 16),
        _buildResend(sc, provider),
      ],
    );
  }

  Widget _buildBox(int i, SystematicClarityTheme sc, bool isVerifying) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 44,
      height: 52,
      decoration: BoxDecoration(
        color: sc.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sc.outlineVariant, width: 1.5),
      ),
      child: TextField(
        controller: _ctrls[i],
        focusNode: _nodes[i],
        enabled: !isVerifying,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: sc.headlineLG,
        decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
        onChanged: (v) => _onDigitChanged(i, v),
      ),
    );
  }

  Widget _buildResend(SystematicClarityTheme sc, ForgotPasswordProvider provider) {
    final canResend = provider.canResend;
    final cooldown = provider.resendCooldown;
    return GestureDetector(
      onTap: canResend ? () => provider.resendOtp() : null,
      child: Text(
        cooldown > 0 ? 'Resend code in ${cooldown}s' : 'Resend code',
        style: sc.labelSM.copyWith(color: canResend ? sc.primary : sc.onSurfaceVariant),
      ),
    );
  }
}
