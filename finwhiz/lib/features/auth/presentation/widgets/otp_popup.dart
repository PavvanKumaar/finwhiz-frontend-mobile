// lib/features/auth/presentation/widgets/otp_popup.dart
//
// §5.1  6-box auto-advance OTP input, verify button, resend button
// §5.2  Success animation: checkmark scale-in, auto-dismiss, verified badge
// §5.3  Failure animation: shake + inline error text (#EF4444)
// §5.4  Popup dismiss (tap-outside/back) preserves form data (state lives in SignupProvider)
// §5.5  Reset verified state if email is edited after verification (handled in SignupProvider)

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../providers/signup_provider.dart';

class OtpPopup extends StatefulWidget {
  const OtpPopup({super.key, required this.email});
  final String email;

  /// Show the OTP popup as a bottom sheet.
  static Future<bool> show(BuildContext context, String email) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<SignupProvider>(),
        child: OtpPopup(email: email),
      ),
    );
    return result ?? false;
  }

  @override
  State<OtpPopup> createState() => _OtpPopupState();
}

class _OtpPopupState extends State<OtpPopup>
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

  @override
  void initState() {
    super.initState();

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _successScale = CurvedAnimation(parent: _successCtrl, curve: Curves.elasticOut);

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeTX = Tween<double>(begin: 0, end: 1).animate(_shakeCtrl);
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

    if (success) {
      setState(() => _showSuccess = true);
      await _successCtrl.forward();
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) Navigator.of(context).pop(true);
    } else {
      // Shake + clear
      await _shakeCtrl.forward(from: 0);
      for (final c in _ctrls) { c.clear(); }
      _nodes[0].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<SignupProvider>();
    final isVerifying = provider.verificationState == EmailVerificationState.verifying;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: sc.surfaceContainerLowest,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Drag handle ──────────────────────────────────────────────
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: sc.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            if (_showSuccess)
              _buildSuccess(sc)
            else
              _buildForm(sc, provider, isVerifying),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess(SystematicClarityTheme sc) {
    return Column(
      children: [
        ScaleTransition(
          scale: _successScale,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: sc.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle_rounded, color: sc.success, size: 44),
          ),
        ),
        const SizedBox(height: 16),
        Text('Email Verified!', style: sc.headlineLG.copyWith(color: sc.success)),
        const SizedBox(height: 8),
        Text('Your email has been confirmed.', style: sc.bodySM, textAlign: TextAlign.center),
        const SizedBox(height: 24),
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
        // ── Header ────────────────────────────────────────────────────────
        Text('Verify your email', style: sc.headlineLG),
        const SizedBox(height: 8),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: sc.bodySM,
            children: [
              const TextSpan(text: 'We sent a 6-digit code to '),
              TextSpan(
                text: widget.email,
                style: sc.labelSM.copyWith(color: sc.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // ── 6-box OTP input with shake ────────────────────────────────────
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

        // ── Inline error ──────────────────────────────────────────────────
        if (provider.otpError != null) ...[
          const SizedBox(height: 10),
          Text(
            provider.otpError!,
            style: sc.bodySM.copyWith(color: sc.error),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 24),

        // ── Verify button ─────────────────────────────────────────────────
        SizedBox(
          width: double.infinity,
          child: _buildVerifyButton(sc, isVerifying),
        ),

        const SizedBox(height: 14),

        // ── Resend ────────────────────────────────────────────────────────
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

  Widget _buildVerifyButton(SystematicClarityTheme sc, bool isVerifying) {
    return GestureDetector(
      onTap: isVerifying ? null : _verify,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 52,
        decoration: BoxDecoration(
          color: isVerifying ? sc.surfaceContainer : sc.primary,
          borderRadius: BorderRadius.circular(26),
          boxShadow: isVerifying
              ? []
              : [BoxShadow(color: sc.primary.withValues(alpha: 0.15), blurRadius: 14, offset: const Offset(0, 4))],
        ),
        child: Center(
          child: isVerifying
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(sc.primary),
                  ),
                )
              : Text('Verify Email', style: sc.labelMD.copyWith(color: sc.onPrimary)),
        ),
      ),
    );
  }

  Widget _buildResend(SystematicClarityTheme sc, SignupProvider provider) {
    final canResend = provider.canResend;
    final cooldown = provider.resendCooldown;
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
