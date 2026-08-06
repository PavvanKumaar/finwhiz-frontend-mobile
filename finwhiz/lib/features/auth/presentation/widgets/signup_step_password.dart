// lib/features/auth/presentation/widgets/signup_step_password.dart
//
// §4.6  Create Password step (post-OTP verification):
//        - Read-only display of the verified email address
//        - Password + Confirm Password fields (Stitch styling)
//        - Inline min-length + mismatch validation
//        - Scoped-loading submit — only the button shows a spinner and is
//          disabled while the password-set request is in flight (AUTH-009);
//          the fields stay interactive.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../providers/signup_provider.dart';

class SignupStepPassword extends StatefulWidget {
  const SignupStepPassword({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<SignupStepPassword> createState() => _SignupStepPasswordState();
}

class _SignupStepPasswordState extends State<SignupStepPassword> {
  final _passwordCtrl    = TextEditingController();
  final _confirmCtrl     = TextEditingController();
  bool _obscurePassword  = true;
  bool _obscureConfirm   = true;
  String? _error;
  bool _submitting = false;

  // Focus nodes for animated border
  final _passwordFocus = FocusNode();
  final _confirmFocus  = FocusNode();
  bool _passwordFocused = false;
  bool _confirmFocused  = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<SignupProvider>();
    _passwordCtrl.text = p.password;
    _passwordFocus.addListener(() =>
        setState(() => _passwordFocused = _passwordFocus.hasFocus));
    _confirmFocus.addListener(() =>
        setState(() => _confirmFocused = _confirmFocus.hasFocus));
  }

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    setState(() => _error = null);
    final password = _passwordCtrl.text;
    final confirm  = _confirmCtrl.text;

    if (password.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters long.');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }

    final provider = context.read<SignupProvider>();
    setState(() => _submitting = true);
    final success = await provider.setPassword(password);
    if (!mounted) return;
    setState(() => _submitting = false);

    if (success) {
      widget.onContinue();
    } else {
      setState(() => _error = provider.signupError ?? 'Failed to set password. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc       = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<SignupProvider>();

    // Exact stitch tokens
    const outlineVariant    = Color(0xFFC3C5D8);
    const onSurfaceVariant  = Color(0xFF434655);
    const primaryColor      = Color(0xFF004EDE);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Create Password',
          style: sc.headlineLG.copyWith(
            color: const Color(0xFF191C1E),
            letterSpacing: -0.01 * 28,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Choose a secure password to protect your account.',
          style: sc.bodySM.copyWith(color: onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),

        // ── Verified email (read-only) ──────────────────────────────────────
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: sc.success.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: sc.success.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded, color: sc.success, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  provider.email,
                  style: sc.labelMD.copyWith(color: sc.onSurface),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // ── Password input ──────────────────────────────────────────────────
        _StitchInputField(
          controller: _passwordCtrl,
          focusNode: _passwordFocus,
          isFocused: _passwordFocused,
          hint: 'Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.next,
          outlineVariant: outlineVariant,
          onSurfaceVariant: onSurfaceVariant,
          primaryColor: primaryColor,
          sc: sc,
          suffixWidget: GestureDetector(
            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
            child: Icon(
              _obscurePassword
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Confirm Password input ──────────────────────────────────────────
        _StitchInputField(
          controller: _confirmCtrl,
          focusNode: _confirmFocus,
          isFocused: _confirmFocused,
          hint: 'Confirm Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscureConfirm,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _onSubmit(),
          outlineVariant: outlineVariant,
          onSurfaceVariant: onSurfaceVariant,
          primaryColor: primaryColor,
          sc: sc,
          suffixWidget: GestureDetector(
            onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
            child: Icon(
              _obscureConfirm
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: onSurfaceVariant,
            ),
          ),
        ),

        // ── Inline error ────────────────────────────────────────────────────
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: sc.bodySM.copyWith(color: const Color(0xFFBA1A1A)),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 20),

        // ── Continue button — scoped loading (only this button spins) ───────
        _StitchPrimaryButton(
          label: 'Continue',
          isLoading: _submitting,
          onPressed: _onSubmit,
          primaryColor: primaryColor,
          sc: sc,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stitch-spec input field — 8px radius, #c3c5d8 border, blue active border
// (mirrors the equivalent in signup_step_identity.dart)
// ─────────────────────────────────────────────────────────────────────────────
class _StitchInputField extends StatelessWidget {
  const _StitchInputField({
    required this.controller,
    required this.focusNode,
    required this.isFocused,
    required this.hint,
    required this.prefixIcon,
    required this.outlineVariant,
    required this.onSurfaceVariant,
    required this.primaryColor,
    required this.sc,
    this.obscureText = false,
    this.textInputAction,
    this.onSubmitted,
    this.suffixWidget,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isFocused;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixWidget;
  final Color outlineVariant;
  final Color onSurfaceVariant;
  final Color primaryColor;
  final SystematicClarityTheme sc;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: Colors.white,                     // surface-container-lowest: #ffffff
        borderRadius: BorderRadius.circular(8),  // rounded-lg per stitch
        border: Border.all(
          color: isFocused ? primaryColor : outlineVariant,
          width: isFocused ? 1.5 : 1.0,
        ),
        boxShadow: isFocused
            ? [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        style: sc.bodyMD.copyWith(color: const Color(0xFF191C1E)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: sc.bodyMD.copyWith(
            color: onSurfaceVariant.withValues(alpha: 0.7),
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(prefixIcon, color: onSurfaceVariant, size: 20),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 0),
          suffixIcon: suffixWidget != null
              ? Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: suffixWidget,
                )
              : null,
          suffixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 0),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          counterText: '',
          filled: false,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stitch-spec primary button — full width, 8px radius, blue shadow
// ─────────────────────────────────────────────────────────────────────────────
class _StitchPrimaryButton extends StatefulWidget {
  const _StitchPrimaryButton({
    required this.label,
    required this.onPressed,
    required this.primaryColor,
    required this.sc,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final Color primaryColor;
  final SystematicClarityTheme sc;
  final bool isLoading;

  @override
  State<_StitchPrimaryButton> createState() => _StitchPrimaryButtonState();
}

class _StitchPrimaryButtonState extends State<_StitchPrimaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeIn, reverseCurve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) { if (!widget.isLoading) _ctrl.forward(); },
      onTapUp:   (_) { if (!widget.isLoading) _ctrl.reverse(); },
      onTapCancel: () { if (!widget.isLoading) _ctrl.reverse(); },
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            color: widget.primaryColor,
            borderRadius: BorderRadius.circular(8), // rounded-lg
            boxShadow: [
              BoxShadow(
                color: widget.primaryColor.withValues(alpha: 0.15),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    widget.label,
                    style: widget.sc.labelMD.copyWith(color: Colors.white),
                  ),
          ),
        ),
      ),
    );
  }
}
