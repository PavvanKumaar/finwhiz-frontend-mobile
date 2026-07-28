// lib/features/auth/login_screen.dart
//
// Redesigned to match Systematic Clarity design system:
//   • Background: #f7f9fb (matches SignupPage surface token)
//   • Brand header: wallet icon + FinWhiz + tagline (identical to signup Step 1)
//   • Stitch-spec input fields: 8px radius, #c3c5d8 border, blue focus state
//   • Primary button: #004ede fill, 8px radius, scale micro-animation
//   • Navigation to /signup for seamless flow transition

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_state.dart';
import '../../core/auth/loading_key.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _codeCtrl     = TextEditingController();

  final _emailFocus    = FocusNode();
  final _passwordFocus = FocusNode();

  bool _emailFocused    = false;
  bool _passwordFocused = false;
  bool _obscurePassword = true;
  String? _formError;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() =>
        setState(() => _emailFocused = _emailFocus.hasFocus));
    _passwordFocus.addListener(() =>
        setState(() => _passwordFocused = _passwordFocus.hasFocus));
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _codeCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email    = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _formError = 'Please enter your email and password.');
      return;
    }
    setState(() => _formError = null);

    final auth    = context.read<AuthProvider>();
    final success = await auth.login(email, password);
    if (!mounted) return;
    if (success) {
      final returnTo = GoRouterState.of(context).uri.queryParameters['returnTo'];
      if (returnTo != null && returnTo.isNotEmpty) {
        context.go(returnTo);
      } else {
        context.go('/home');
      }
    } else if (auth.state is! AuthRequires2FA) {
      setState(() => _formError = auth.errorMessage ?? 'Login failed.');
    }
  }

  Future<void> _verifyCode() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _formError = 'Enter the 6-digit code from your authenticator app.');
      return;
    }
    setState(() => _formError = null);

    final auth    = context.read<AuthProvider>();
    final success = await auth.verifyTwoFactor(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      code: code,
    );
    if (!mounted) return;
    if (success) {
      final returnTo = GoRouterState.of(context).uri.queryParameters['returnTo'];
      if (returnTo != null && returnTo.isNotEmpty) {
        context.go(returnTo);
      } else {
        context.go('/home');
      }
    } else {
      setState(() => _formError = auth.errorMessage ?? 'Invalid code.');
    }
  }

  bool get _isLoading =>
      context.read<AuthProvider>().state is AuthAuthenticating;

  // void _login() {
  //   if (_isLoading) return;

  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;

  //   if (email.isEmpty || password.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Please enter email and password.'),
  //         behavior: SnackBarBehavior.floating,
  //       ),
  //     );
  //     return;
  //   }

  //   context.read<AuthProvider>().signInWithEmail(
  //         email: email,
  //         password: password,
  //       );
  // }
  // Future<void> _login() async {
  //   if (_isLoading) return;

  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;

  //   if (email.isEmpty || password.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Please enter email and password.'),
  //         behavior: SnackBarBehavior.floating,
  //       ),
  //     );
  //     return;
  //   }

  //   await context.read<AuthProvider>().signInWithEmail(
  //         email: email,
  //         password: password,
  //       );

  //   if (!mounted) return;

  //   final state = context.read<AuthProvider>().state;

  //   if (state is AuthAuthenticated) {
  //     context.go('/home'); // or '/dashboard'
  //   } else if (state is AuthError) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(state.message),
  //         behavior: SnackBarBehavior.floating,
  //       ),
  //     );
  //   }
  // }
  Future<void> _login() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Empty field validation
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email and password.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Email validation
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Password validation
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must contain at least 6 characters.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await context.read<AuthProvider>().signInWithEmail(
          email: email,
          password: password,
        );

    if (!mounted) return;

    final state = context.read<AuthProvider>().state;

    if (state is AuthAuthenticated) {
      context.go('/home');
    } else if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isLoading) return;

    await context.read<AuthProvider>().signInWithGoogle();

    if (!mounted) return;

    final state = context.read<AuthProvider>().state;
    if (state is AuthAuthenticated) {
      context.go('/home');
    } else if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc       = Theme.of(context).extension<SystematicClarityTheme>()!;
    final auth     = context.watch<AuthProvider>();
    final needsCode = auth.state is AuthRequires2FA;

    const outlineVariant   = Color(0xFFC3C5D8);
    const onSurfaceVariant = Color(0xFF434655);
    const primaryColor     = Color(0xFF004EDE);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 24),

                // ── Brand header (matches SignupPage Step 1 exactly) ──────────
                _BrandHeader(sc: sc, needsCode: needsCode),
                const SizedBox(height: 40),

                // ── Title ─────────────────────────────────────────────────────
                Text(
                  needsCode ? 'Two-Factor Verification' : 'Welcome Back',
                  style: sc.headlineLG.copyWith(
                    color: const Color(0xFF191C1E),
                    letterSpacing: -0.01 * 28,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  needsCode
                      ? 'Enter the 6-digit code from your authenticator app.'
                      : 'Sign in to continue managing your finances.',
                  style: sc.bodySM.copyWith(color: onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),

                if (needsCode) ...[
                  // ── 2FA code input ────────────────────────────────────────
                  _StitchInput(
                    controller: _codeCtrl,
                    focusNode: FocusNode(),
                    isFocused: false,
                    hint: '6-digit code',
                    prefixIcon: Icons.security_rounded,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _verifyCode(),
                    outlineVariant: outlineVariant,
                    onSurfaceVariant: onSurfaceVariant,
                    primaryColor: primaryColor,
                    sc: sc,
                  ),
                ] else ...[
                  // ── Email field ───────────────────────────────────────────
                  _StitchInput(
                    controller: _emailCtrl,
                    focusNode: _emailFocus,
                    isFocused: _emailFocused,
                    hint: 'Email Address',
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    outlineVariant: outlineVariant,
                    onSurfaceVariant: onSurfaceVariant,
                    primaryColor: primaryColor,
                    sc: sc,
                  ),
                  const SizedBox(height: 16),

                  // ── Password field ────────────────────────────────────────
                  _StitchInput(
                    controller: _passwordCtrl,
                    focusNode: _passwordFocus,
                    isFocused: _passwordFocused,
                    hint: 'Password',
                    prefixIcon: Icons.lock_outline_rounded,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _login(),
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
                ],

                // ── Inline error ──────────────────────────────────────────────
                if (_formError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _formError!,
                    style: sc.bodySM.copyWith(color: const Color(0xFFBA1A1A)),
                    textAlign: TextAlign.center,
                  ),
                ],

                const SizedBox(height: 24),

                // ── Primary action button ─────────────────────────────────────
                _LoginButton(
                  label: needsCode ? 'Verify' : 'Login',
                  isLoading: auth.isLoadingFor(LoadingKey.loginButton) || auth.isLoadingFor(LoadingKey.otpVerify),
                  onPressed: needsCode ? _verifyCode : _login,
                  primaryColor: primaryColor,
                  sc: sc,
                ),

                const SizedBox(height: 16),

                // ── Secondary action ──────────────────────────────────────────
                if (needsCode)
                  GestureDetector(
                    onTap: _backToLogin,
                    child: Text(
                      'Back to login',
                      style: sc.labelSM.copyWith(color: primaryColor),
                    ),
                  )
                else ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: sc.bodySM.copyWith(color: onSurfaceVariant),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/signup'),
                        child: Text(
                          'Sign Up',
                          style: sc.labelSM.copyWith(color: primaryColor),
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Brand header — identical to SignupPage BrandHeader
// ─────────────────────────────────────────────────────────────────────────────
class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.sc, required this.needsCode});
  final SystematicClarityTheme sc;
  final bool needsCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: sc.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            needsCode
                ? Icons.security_rounded
                : Icons.account_balance_wallet_rounded,
            size: 40,
            color: sc.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'FinWhiz',
          style: sc.headlineXL.copyWith(
            color: sc.primary,
            letterSpacing: -0.02 * 36,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Manage your finances with systematic clarity.',
          style: sc.bodyMD.copyWith(color: sc.onSurfaceVariant),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stitch-spec input field — identical to signup identity step fields
// ─────────────────────────────────────────────────────────────────────────────
class _StitchInput extends StatelessWidget {
  const _StitchInput({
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isFocused ? primaryColor : outlineVariant,
          width: isFocused ? 1.5 : 1.0,
        ),
        boxShadow: isFocused
            ? [BoxShadow(color: primaryColor.withValues(alpha: 0.08), blurRadius: 6, offset: const Offset(0, 2))]
            : [],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        onSubmitted: onSubmitted,
        style: sc.bodyMD.copyWith(color: const Color(0xFF191C1E)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: sc.bodyMD.copyWith(color: onSurfaceVariant.withValues(alpha: 0.7)),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(prefixIcon, color: onSurfaceVariant, size: 20),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 0),
          suffixIcon: suffixWidget != null
              ? Padding(padding: const EdgeInsets.only(right: 12), child: suffixWidget)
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
// Animated login button — scale 0.97x on press, 8px radius, blue shadow
// ─────────────────────────────────────────────────────────────────────────────
class _LoginButton extends StatefulWidget {
  const _LoginButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
    required this.primaryColor,
    required this.sc,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onPressed;
  final Color primaryColor;
  final SystematicClarityTheme sc;

  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton>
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
            borderRadius: BorderRadius.circular(8),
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
