// lib/features/auth/presentation/widgets/signup_step_verification.dart
//
// §4.3  Form 2 (Email OTP Verification):
//        - 6-digit OTP input with auto-advance
//        - 30s resend timer
//        - Success checkmark animation (scale-in)
//        - Shake error animation
//        - Revokes verification if email changes

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/animated_button.dart';
import '../../providers/signup_provider.dart';

class SignupStepVerification extends StatefulWidget {
  const SignupStepVerification({
    super.key,
    required this.onVerified,
  });

  final VoidCallback onVerified;

  @override
  State<SignupStepVerification> createState() => _SignupStepVerificationState();
}

class _SignupStepVerificationState extends State<SignupStepVerification>
    with TickerProviderStateMixin {
  final List<TextEditingController> _ctrls =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());

  // ── Success animation ──────────────────────────────────────────────────────
  late final AnimationController _successCtrl;
  late final Animation<double> _successScale;

  // ── Shake animation (failure) ──────────────────────────────────────────────
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeTX;

  bool _showSuccess = false;

  // ── Focus tracking (Fix 3) ────────────────────────────────────────────────
  int _focusedIndex = -1;

  @override
  void initState() {
    super.initState();

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _successScale = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeTX = Tween<double>(begin: 0, end: 1).animate(_shakeCtrl);

    // Auto-focus first box
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[0].requestFocus();
    });

    // Wire focus listeners so _focusedIndex tracks the active box (Fix 3)
    for (int i = 0; i < _nodes.length; i++) {
      _nodes[i].addListener(() {
        if (mounted) setState(() => _focusedIndex = _nodes[i].hasFocus ? i : -1);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _ctrls) { c.dispose(); }
    for (final n in _nodes) { n.dispose(); }
    _successCtrl.dispose();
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
    if (_fullCode.length == 6) {
      _verify();
    }
  }

  Future<void> _verify() async {
    final provider = context.read<SignupProvider>();
    final code = _fullCode;
    if (code.length < 6) return;

    FocusScope.of(context).unfocus();
    final success = await provider.verifyOtp(code);

    if (!mounted) return;

    if (success) {
      setState(() => _showSuccess = true);
      await _successCtrl.forward();
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) widget.onVerified();
    } else {
      // §5.3  Shake + clear inputs
      await _shakeCtrl.forward(from: 0);
      for (final c in _ctrls) { c.clear(); }
      if (mounted) _nodes[0].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<SignupProvider>();
    final isVerifying = provider.verificationState == EmailVerificationState.verifying;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (_showSuccess)
          _buildSuccess(sc)
        else
          _buildForm(sc, provider, isVerifying),
      ],
    );
  }

  Widget _buildSuccess(SystematicClarityTheme sc) {
    return Column(
      children: [
        const SizedBox(height: 16),
        ScaleTransition(
          scale: _successScale,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: sc.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle_rounded, color: sc.success, size: 48),
          ),
        ),
        const SizedBox(height: 16),
        Text('Email Verified!', style: sc.headlineLG.copyWith(color: sc.success)),
        const SizedBox(height: 8),
        Text('Your email has been confirmed.\nMoving to the next step…', style: sc.bodySM, textAlign: TextAlign.center),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildForm(
    SystematicClarityTheme sc,
    SignupProvider provider,
    bool isVerifying,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ── Header ────────────────────────────────────────────────────────────
        Text('Verify your email', style: sc.headlineLG),
        const SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: sc.bodySM,
            children: [
              const TextSpan(text: 'We sent a 6-digit code to '),
              TextSpan(
                text: provider.email,
                style: sc.labelSM.copyWith(color: sc.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // ── §5.1  6-box OTP input with shake animation ────────────────────────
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

        // ── Inline error ──────────────────────────────────────────────────────
        if (provider.otpError != null) ...[
          const SizedBox(height: 10),
          Text(
            provider.otpError!,
            style: sc.bodySM.copyWith(color: sc.error),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 24),

        // ── Verify button ─────────────────────────────────────────────────────
        AnimatedButton(
          label: 'Verify Email',
          onPressed: _verify,
          isLoading: isVerifying,
          isEnabled: !isVerifying,
        ),

        const SizedBox(height: 16),

        // ── §5.2  Resend ──────────────────────────────────────────────────────
        _buildResend(sc, provider),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildBox(int i, SystematicClarityTheme sc, bool isVerifying) {
    final isFocused = _focusedIndex == i;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 44,
      height: 52,
      decoration: BoxDecoration(
        color: sc.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isFocused ? sc.primary : sc.outlineVariant,
          width: 1.5, // constant — never changes (no layout shift)
        ),
        boxShadow: isFocused
            ? [BoxShadow(color: sc.primary.withValues(alpha: 0.10), blurRadius: 6, offset: const Offset(0, 2))]
            : [],
      ),
      // ClipRRect ensures no TextField internal drawing bleeds outside the rounded border
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: TextField(
          controller: _ctrls[i],
          focusNode: _nodes[i],
          enabled: !isVerifying,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: sc.labelMD.copyWith(
            color: sc.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            counterText: '',
            // Explicitly disable fill so global InputDecorationTheme doesn't override
            filled: false,
            fillColor: Colors.transparent,
            contentPadding: EdgeInsets.zero,
            isDense: true,
          ),
          onChanged: (v) => _onDigitChanged(i, v),
        ),
      ),
    );
  }

  Widget _buildResend(SystematicClarityTheme sc, SignupProvider provider) {
    final canResend = provider.canResend;
    final cooldown  = provider.resendCooldown;
    return GestureDetector(
      onTap: canResend ? () => provider.resendOtp() : null,
      child: Text(
        cooldown > 0
            ? 'Resend code in ${cooldown}s'
            : 'Resend code',
        style: sc.labelSM.copyWith(
          color: canResend ? sc.primary : sc.onSurfaceVariant,
        ),
      ),
    );
  }
}
