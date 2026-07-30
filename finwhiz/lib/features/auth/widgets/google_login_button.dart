// lib/features/auth/widgets/google_login_button.dart
//
// Google "Continue with Google" button for the login screen.
//
// Differences from google_signup_button.dart:
//   • Uses AuthProvider.loginWithOAuth() (not SignupProvider)
//   • Disabled when email login is in progress (LoadingKey.loginButton)
//   • Labeled "Continue with Google"
//   • Scale micro-animation on tap (matches _LoginButton behaviour)

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/auth/loading_key.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../data/google_web_button.dart';
import '../data/oauth_config.dart';

class GoogleLoginButton extends StatefulWidget {
  const GoogleLoginButton({super.key});

  @override
  State<GoogleLoginButton> createState() => _GoogleLoginButtonState();
}

class _GoogleLoginButtonState extends State<GoogleLoginButton>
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
      CurvedAnimation(
        parent: _ctrl,
        curve: Curves.easeIn,
        reverseCurve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleLogin(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final success = await auth.loginWithOAuth(
      const OAuthProviderConfig(
        id: 'google',
        displayName: 'Google',
        iconAsset: '',
        brandColor: Color(0xFF4285F4),
      ),
    );
    if (!context.mounted) return;
    if (success) _navigateAfterSuccess(context, auth);
  }

  Future<void> _handleWebIdToken(String idToken) async {
    final context = this.context;
    final auth = context.read<AuthProvider>();
    final success = await auth.completeGoogleLogin(idToken);
    if (!context.mounted) return;
    if (success) _navigateAfterSuccess(context, auth);
  }

  void _navigateAfterSuccess(BuildContext context, AuthProvider auth) {
    // A brand-new account (first time signing in via the login screen's
    // Google button) still needs the Profile Details step from the signup
    // wizard — route there instead of home. app_router.dart seeds the
    // wizard's SignupProvider at that step via resumeAtProfileStep().
    if (auth.lastGoogleSignInWasNewUser) {
      context.go('/signup?resumeProfile=true');
      return;
    }
    final returnTo = GoRouterState.of(context).uri.queryParameters['returnTo'];
    if (returnTo != null && returnTo.isNotEmpty) {
      context.go(returnTo);
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final auth = context.watch<AuthProvider>();

    // Disabled if either Google auth OR email auth is currently in flight
    final isGoogleLoading = auth.isLoadingFor(LoadingKey.googleOAuth);
    final isEmailLoading  = auth.isLoadingFor(LoadingKey.loginButton) ||
                            auth.isLoadingFor(LoadingKey.otpVerify);
    final isDisabled = isGoogleLoading || isEmailLoading;

    const borderColor    = Color(0xFFC3C5D8);
    const onSurfaceColor = Color(0xFF434655);

    return Column(
      children: [
        // Web's signIn() can't reliably produce an idToken (see
        // google_web_button_web.dart) — Google's own rendered button is the
        // only web path that yields one. Android/iOS/desktop keep the
        // custom-styled button below, where signIn() works normally.
        if (kIsWeb)
          buildGoogleWebButton(
            onIdToken: _handleWebIdToken,
            onError: (e) {
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                SnackBar(content: Text('Google sign-in failed: $e')),
              );
            },
          )
        else
        GestureDetector(
          onTapDown: (_) { if (!isDisabled) _ctrl.forward(); },
          onTapUp:   (_) { if (!isDisabled) _ctrl.reverse(); },
          onTapCancel: () { if (!isDisabled) _ctrl.reverse(); },
          onTap: isDisabled ? null : () => _handleGoogleLogin(context),
          child: AnimatedBuilder(
            animation: _scale,
            builder: (_, child) =>
                Transform.scale(scale: _scale.value, child: child),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: isEmailLoading ? 0.55 : 1.0,
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: isGoogleLoading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              sc.primary,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _GoogleLogo(),
                            const SizedBox(width: 10),
                            Text(
                              'Continue with Google',
                              style: sc.labelMD.copyWith(color: onSurfaceColor),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
        if (auth.errorMessage != null && !isGoogleLoading) ...[
          const SizedBox(height: 8),
          Text(
            auth.errorMessage!,
            style: sc.bodySM.copyWith(color: sc.error),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Inline Google "G" logo — identical to google_signup_button.dart
// ─────────────────────────────────────────────────────────────────────────────
class _GoogleLogo extends StatelessWidget {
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

    // Blue
    final bluePaint = Paint()..color = const Color(0xFF4285F4);
    final bluePath = Path()
      ..moveTo(w, h * 0.51)
      ..lineTo(w, h * 0.38)
      ..lineTo(w * 0.5, h * 0.38)
      ..lineTo(w * 0.5, h * 0.56)
      ..lineTo(w * 0.75, h * 0.56)
      ..quadraticBezierTo(w * 0.72, h * 0.7, w * 0.64, h * 0.72)
      ..lineTo(w * 0.64, h * 0.84)
      ..lineTo(w * 0.79, h * 0.84)
      ..quadraticBezierTo(w, h * 0.74, w, h * 0.51)
      ..close();
    canvas.drawPath(bluePath, bluePaint);

    // Green
    final greenPaint = Paint()..color = const Color(0xFF34A853);
    final greenPath = Path()
      ..moveTo(w * 0.5, h)
      ..lineTo(w * 0.62, h)
      ..lineTo(w * 0.79, h * 0.84)
      ..lineTo(w * 0.64, h * 0.72)
      ..quadraticBezierTo(w * 0.56, h * 0.76, w * 0.5, h * 0.76)
      ..quadraticBezierTo(w * 0.24, h * 0.76, w * 0.15, h * 0.59)
      ..lineTo(w * 0.09, h * 0.59)
      ..lineTo(w * 0.09, h * 0.71)
      ..quadraticBezierTo(w * 0.17, h * 0.89, w * 0.5, h)
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    // Yellow
    final yellowPaint = Paint()..color = const Color(0xFFFBBC05);
    final yellowPath = Path()
      ..moveTo(w * 0.24, h * 0.59)
      ..quadraticBezierTo(w * 0.22, h * 0.53, w * 0.22, h * 0.5)
      ..quadraticBezierTo(w * 0.22, h * 0.47, w * 0.24, h * 0.41)
      ..lineTo(w * 0.24, h * 0.29)
      ..lineTo(w * 0.09, h * 0.29)
      ..quadraticBezierTo(w * 0.06, h * 0.36, w * 0.06, h * 0.5)
      ..quadraticBezierTo(w * 0.06, h * 0.64, w * 0.09, h * 0.71)
      ..lineTo(w * 0.15, h * 0.59)
      ..lineTo(w * 0.24, h * 0.59)
      ..close();
    canvas.drawPath(yellowPath, yellowPaint);

    // Red
    final redPaint = Paint()..color = const Color(0xFFEA4335);
    final redPath = Path()
      ..moveTo(w * 0.5, h * 0.22)
      ..quadraticBezierTo(w * 0.63, h * 0.22, w * 0.71, h * 0.29)
      ..lineTo(w * 0.84, h * 0.16)
      ..quadraticBezierTo(w * 0.73, h * 0.09, w * 0.5, h * 0.09)
      ..quadraticBezierTo(w * 0.17, h * 0.09, w * 0.09, h * 0.29)
      ..lineTo(w * 0.24, h * 0.41)
      ..quadraticBezierTo(w * 0.31, h * 0.22, w * 0.5, h * 0.22)
      ..close();
    canvas.drawPath(redPath, redPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}
