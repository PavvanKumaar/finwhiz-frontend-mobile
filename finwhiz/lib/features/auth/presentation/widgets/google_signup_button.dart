// lib/features/auth/presentation/widgets/google_signup_button.dart
//
// §6.1  Google signup button — icon + label, full width, matches AnimatedButton sizing
// §6.2-6.4  Wired to SignupProvider.signupWithGoogle(); inline spinner + error state;
//           on success skips OTP and routes to dashboard.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../providers/signup_provider.dart';

class GoogleSignupButton extends StatelessWidget {
  const GoogleSignupButton({super.key});

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<SignupProvider>();
    final isLoading = provider.isLoading;

    return Column(
      children: [
        GestureDetector(
          onTap: isLoading ? null : () => _handleGoogleSignup(context),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: sc.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: sc.outlineVariant),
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
                        _GoogleLogo(),
                        const SizedBox(width: 10),
                        Text(
                          'Sign up with Google',
                          style: sc.labelMD.copyWith(color: sc.onSurface),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        // §6.3  Inline non-blocking error state
        if (provider.signupError != null && !isLoading) ...[
          const SizedBox(height: 8),
          Text(
            provider.signupError!,
            style: sc.bodySM.copyWith(color: sc.error),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Future<void> _handleGoogleSignup(BuildContext context) async {
    final signupProvider = context.read<SignupProvider>();

    // §6.2  Wire → SignupProvider.signupWithGoogle() → AuthApiStub.signupWithGoogle()
    final success = await signupProvider.signupWithGoogle();
    if (!context.mounted) return;

    if (success) {
      // §6.4  On success: skip OTP, route directly to dashboard.
      // In stub mode the AuthProvider session isn't needed for routing —
      // production swap: call AuthApiImpl.signupWithGoogle() which returns
      // real tokens, then call authProvider.tryAutoLogin() or similar.
      context.go('/home');
    }
  }
}

/// Inline Google "G" SVG logo.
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
    _drawGoogleG(canvas, size);
  }

  void _drawGoogleG(Canvas canvas, Size size) {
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
