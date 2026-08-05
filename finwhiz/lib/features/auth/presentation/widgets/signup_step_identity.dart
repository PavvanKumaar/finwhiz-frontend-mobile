// lib/features/auth/presentation/widgets/signup_step_identity.dart
//
// Redesigned to match Stitch Signup_page reference (DESIGN.md):
//   • "Create Account" + subtitle text (Hanken Grotesk headline-lg)
//   • Email Address input with mail icon — border: #c3c5d8 (outline-variant)
//   • Password input with lock icon (Step 1 collects email + password together
//     per the stitch design; OTP verification follows in Step 2)
//   • "Sign Up" primary button — bg: #004ede, shadow: rgba(0,78,222,0.15)
//   • "or" divider with outline-variant lines
//   • "Sign up with Google" outlined button — bg: #ffffff, border: #c3c5d8
//   Input border radius: 8px (rounded-lg in stitch); button radius: 8px.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/google_web_button.dart';
import '../../providers/signup_provider.dart';

class SignupStepIdentity extends StatefulWidget {
  const SignupStepIdentity({
    super.key,
    required this.onContinue,
    required this.onGoogleSignup,
  });

  final VoidCallback onContinue;
  final VoidCallback onGoogleSignup;

  @override
  State<SignupStepIdentity> createState() => _SignupStepIdentityState();
}

class _SignupStepIdentityState extends State<SignupStepIdentity> {
  final _nameCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  // Focus nodes for animated border
  final _nameFocus     = FocusNode();
  final _emailFocus    = FocusNode();
  final _passwordFocus = FocusNode();
  bool _nameFocused     = false;
  bool _emailFocused    = false;
  bool _passwordFocused = false;

  // Cache the Google web button so focus-triggered rebuilds don't remount it
  // (remounting causes the GSI SDK to re-initialize, showing "Getting ready").
  Widget? _cachedGoogleWebButton;

  @override
  void initState() {
    super.initState();
    final p = context.read<SignupProvider>();
    _nameCtrl.text     = p.fullName;
    _emailCtrl.text    = p.email;
    _passwordCtrl.text = p.password;

    _nameFocus.addListener(() =>
        setState(() => _nameFocused = _nameFocus.hasFocus));
    _emailFocus.addListener(() =>
        setState(() => _emailFocused = _emailFocus.hasFocus));
    _passwordFocus.addListener(() =>
        setState(() => _passwordFocused = _passwordFocus.hasFocus));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool _isValidEmail(String e) =>
      RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$').hasMatch(e);

  Future<void> _onSignUp() async {
    setState(() => _error = null);
    final name     = _nameCtrl.text.trim();
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (name.isEmpty) {
      setState(() => _error = 'Please enter your full name.');
      return;
    }
    if (email.isEmpty) {
      setState(() => _error = 'Please enter your email address.');
      return;
    }
    if (!_isValidEmail(email)) {
      setState(() => _error = 'Please enter a valid email address.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _error = 'Please enter a password.');
      return;
    }
    if (password.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }

    // Store fields in provider
    final provider = context.read<SignupProvider>();
    provider.fullName = name;
    provider.password = password;

    // Send OTP for email verification (Step 2)
    await provider.sendOtp(email);
    if (!mounted) return;

    if (provider.verificationState == EmailVerificationState.failed) {
      setState(() => _error = provider.otpError ?? 'Failed to send verification code.');
      return;
    }

    widget.onContinue();
  }

  Future<void> _onWebGoogleIdToken(String idToken) async {
    final signupProvider = context.read<SignupProvider>();
    final success = await signupProvider.completeGoogleSignup(idToken);
    if (!mounted || !success) return;
    // A brand-new account already advanced to the Profile Details step
    // (via notifyListeners() inside completeGoogleSignup()) — nothing more
    // to do. An existing account signing back in has no profile step to fill in.
    if (signupProvider.lastGoogleSignInWasExisting) {
      await context.read<AuthProvider>().validateSession();
      if (mounted) context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc       = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<SignupProvider>();
    final isSending = provider.verificationState == EmailVerificationState.sending;

    // Exact stitch tokens
    const outlineVariant = Color(0xFFC3C5D8);
    const onSurfaceVariant = Color(0xFF434655);
    const primaryColor = Color(0xFF004EDE);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // ── "Create Account" heading ──────────────────────────────────────────
        Text(
          'Create Account',
          style: sc.headlineLG.copyWith(
            color: const Color(0xFF191C1E),
            letterSpacing: -0.01 * 28,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Join FinWhiz to manage your finances with ease.',
          style: sc.bodySM.copyWith(color: onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),

        // ── Full Name input ──────────────────────────────────────────────────
        _StitchInputField(
          controller: _nameCtrl,
          focusNode: _nameFocus,
          isFocused: _nameFocused,
          hint: 'Full Name',
          prefixIcon: Icons.person_outline_rounded,
          keyboardType: TextInputType.name,
          textInputAction: TextInputAction.next,
          // Sync to provider immediately so data survives widget rebuilds
          // (e.g. window resize on web re-creates state from provider values)
          onChanged: (v) => context.read<SignupProvider>().fullName = v,
          outlineVariant: outlineVariant,
          onSurfaceVariant: onSurfaceVariant,
          primaryColor: primaryColor,
          sc: sc,
        ),
        const SizedBox(height: 16),

        // ── Email Address input ───────────────────────────────────────────────
        _StitchInputField(
          controller: _emailCtrl,
          focusNode: _emailFocus,
          isFocused: _emailFocused,
          hint: 'Email Address',
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onChanged: (v) => context.read<SignupProvider>().onEmailEdited(v),
          outlineVariant: outlineVariant,
          onSurfaceVariant: onSurfaceVariant,
          primaryColor: primaryColor,
          sc: sc,
        ),
        const SizedBox(height: 16),

        // ── Password input ────────────────────────────────────────────────────
        _StitchInputField(
          controller: _passwordCtrl,
          focusNode: _passwordFocus,
          isFocused: _passwordFocused,
          hint: 'Password',
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _onSignUp(),
          // Sync to provider immediately so data survives widget rebuilds
          onChanged: (v) => context.read<SignupProvider>().password = v,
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

        // ── Inline error ──────────────────────────────────────────────────────
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: sc.bodySM.copyWith(color: const Color(0xFFBA1A1A)),
            textAlign: TextAlign.center,
          ),
        ],

        const SizedBox(height: 20),

        // ── "Sign Up" primary button — stitch style ───────────────────────────
        _StitchPrimaryButton(
          label: 'Sign Up',
          isLoading: isSending,
          onPressed: _onSignUp,
          primaryColor: primaryColor,
          sc: sc,
        ),

        const SizedBox(height: 24),

        // ── Divider ───────────────────────────────────────────────────────────
        Row(
          children: [
            Expanded(child: Divider(color: outlineVariant, height: 1)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'or',
                style: sc.bodySM.copyWith(color: onSurfaceVariant),
              ),
            ),
            Expanded(child: Divider(color: outlineVariant, height: 1)),
          ],
        ),

        const SizedBox(height: 24),

        // ── Sign up with Google ───────────────────────────────────────────────
        // Web's signIn() can't reliably produce an idToken (see
        // google_web_button_web.dart) — Google's own rendered button is the
        // only web path that yields one. Android/iOS keep the custom-styled
        // button below, where signIn() works normally.
        //
        // The web button is cached in _cachedGoogleWebButton so that focus-
        // triggered setState() calls in this widget don't remount it. Every
        // remount causes the GSI SDK to re-initialize the rendered button,
        // briefly showing "Getting ready" before rendering the "Continue with
        // Google" button. The cached instance retains its State across rebuilds.
        if (kIsWeb)
          _cachedGoogleWebButton ??= buildGoogleWebButton(
            onIdToken: _onWebGoogleIdToken,
            onError: (e) {
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                SnackBar(content: Text('Google sign-in failed: $e')),
              );
            },
          )
        else
          _GoogleSignupButton(
            isLoading: provider.isLoading,
            error: provider.signupError,
            onTap: widget.onGoogleSignup,
            outlineVariant: outlineVariant,
            sc: sc,
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stitch-spec input field — 8px radius, #c3c5d8 border, blue active border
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
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.suffixWidget,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isFocused;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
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
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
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
            // Primary blue #004ede per stitch
            color: widget.primaryColor,
            borderRadius: BorderRadius.circular(8), // rounded-lg
            boxShadow: [
              BoxShadow(
                // Exact stitch spec: 0 4px 14px rgba(0,78,222,0.15)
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

// ─────────────────────────────────────────────────────────────────────────────
// Sign up with Google — white bg, #c3c5d8 border, Google G logo, 8px radius
// ─────────────────────────────────────────────────────────────────────────────
class _GoogleSignupButton extends StatelessWidget {
  const _GoogleSignupButton({
    required this.isLoading,
    required this.onTap,
    required this.outlineVariant,
    required this.sc,
    this.error,
  });

  final bool isLoading;
  final VoidCallback onTap;
  final String? error;
  final Color outlineVariant;
  final SystematicClarityTheme sc;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: isLoading ? null : onTap,
          child: Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,                    // surface-container-lowest
              borderRadius: BorderRadius.circular(8), // rounded-lg per stitch
              border: Border.all(color: outlineVariant),
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(sc.primary),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _GoogleGLogo(),
                        const SizedBox(width: 10),
                        Text(
                          'Sign up with Google',
                          style: sc.labelMD.copyWith(
                            color: const Color(0xFF191C1E),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (error != null && !isLoading) ...[
          const SizedBox(height: 8),
          Text(
            error!,
            style: sc.bodySM.copyWith(color: const Color(0xFFBA1A1A)),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Google G logo — SVG paths from the stitch code.html reference
// ─────────────────────────────────────────────────────────────────────────────
class _GoogleGLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Blue — "G" right arm
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.51)
        ..lineTo(w, h * 0.38)
        ..lineTo(w * 0.5, h * 0.38)
        ..lineTo(w * 0.5, h * 0.56)
        ..lineTo(w * 0.75, h * 0.56)
        ..quadraticBezierTo(w * 0.72, h * 0.7, w * 0.64, h * 0.72)
        ..lineTo(w * 0.64, h * 0.84)
        ..lineTo(w * 0.79, h * 0.84)
        ..quadraticBezierTo(w, h * 0.74, w, h * 0.51)
        ..close(),
      Paint()..color = const Color(0xFF4285F4),
    );

    // Green — bottom
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5, h)
        ..lineTo(w * 0.62, h)
        ..lineTo(w * 0.79, h * 0.84)
        ..lineTo(w * 0.64, h * 0.72)
        ..quadraticBezierTo(w * 0.56, h * 0.76, w * 0.5, h * 0.76)
        ..quadraticBezierTo(w * 0.24, h * 0.76, w * 0.15, h * 0.59)
        ..lineTo(w * 0.09, h * 0.59)
        ..lineTo(w * 0.09, h * 0.71)
        ..quadraticBezierTo(w * 0.17, h * 0.89, w * 0.5, h)
        ..close(),
      Paint()..color = const Color(0xFF34A853),
    );

    // Yellow — left arc
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.24, h * 0.59)
        ..quadraticBezierTo(w * 0.22, h * 0.53, w * 0.22, h * 0.5)
        ..quadraticBezierTo(w * 0.22, h * 0.47, w * 0.24, h * 0.41)
        ..lineTo(w * 0.24, h * 0.29)
        ..lineTo(w * 0.09, h * 0.29)
        ..quadraticBezierTo(w * 0.06, h * 0.36, w * 0.06, h * 0.5)
        ..quadraticBezierTo(w * 0.06, h * 0.64, w * 0.09, h * 0.71)
        ..lineTo(w * 0.15, h * 0.59)
        ..lineTo(w * 0.24, h * 0.59)
        ..close(),
      Paint()..color = const Color(0xFFFBBC05),
    );

    // Red — top
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5, h * 0.22)
        ..quadraticBezierTo(w * 0.63, h * 0.22, w * 0.71, h * 0.29)
        ..lineTo(w * 0.84, h * 0.16)
        ..quadraticBezierTo(w * 0.73, h * 0.09, w * 0.5, h * 0.09)
        ..quadraticBezierTo(w * 0.17, h * 0.09, w * 0.09, h * 0.29)
        ..lineTo(w * 0.24, h * 0.41)
        ..quadraticBezierTo(w * 0.31, h * 0.22, w * 0.5, h * 0.22)
        ..close(),
      Paint()..color = const Color(0xFFEA4335),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
