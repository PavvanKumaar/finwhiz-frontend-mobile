// lib/features/auth/presentation/forgot_password_page.dart
//
// Route /forgot-password. Step switcher mirrors signup_page.dart's
// AnimatedSwitcher slide+fade pattern. Built on ResponsiveAuthScaffold
// from the start (no legacy mobile-only layout to migrate).

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/responsive_auth_scaffold.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/forgot_password_provider.dart';
import 'widgets/forgot_password_step_email.dart';
import 'widgets/forgot_password_step_new_password.dart';
import 'widgets/forgot_password_step_otp.dart';
import 'widgets/forgot_password_step_security_questions.dart';

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<ForgotPasswordProvider>();

    return ResponsiveAuthScaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              const SizedBox(height: 24),
              _BrandHeader(sc: sc),
              const SizedBox(height: 40),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final slideAnim = Tween<Offset>(
                    begin: const Offset(0.08, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slideAnim, child: child),
                  );
                },
                child: _buildStep(provider.step),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: () => context.go('/login'),
                child: Text(
                  'Back to Login',
                  style: sc.labelSM.copyWith(color: sc.primary),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(ForgotPasswordStep step) {
    switch (step) {
      case ForgotPasswordStep.email:
        return const ForgotPasswordStepEmail(key: ValueKey('email'));
      case ForgotPasswordStep.otp:
        return const ForgotPasswordStepOtp(key: ValueKey('otp'));
      case ForgotPasswordStep.securityQuestions:
        return const ForgotPasswordStepSecurityQuestions(key: ValueKey('security'));
      case ForgotPasswordStep.newPassword:
      case ForgotPasswordStep.done:
        return const ForgotPasswordStepNewPassword(key: ValueKey('password'));
    }
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.sc});
  final SystematicClarityTheme sc;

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
          child: Icon(Icons.account_balance_wallet_rounded, size: 40, color: sc.primary),
        ),
        const SizedBox(height: 12),
        Text('FinWhiz', style: sc.headlineXL.copyWith(color: sc.primary, letterSpacing: -0.02 * 36)),
      ],
    );
  }
}
