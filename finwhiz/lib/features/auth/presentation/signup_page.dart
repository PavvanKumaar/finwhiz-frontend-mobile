// lib/features/auth/presentation/signup_page.dart
//
// Redesigned to match Stitch Signup_page design reference:
//   • Background: #f7f9fb (surface)
//   • Step 1: Full brand header (wallet icon + FinWhiz + tagline) + "Create Account"
//     form — matches the stitch single-page layout exactly.
//   • Steps 2-5: Minimal top-bar (back + progress + close) — same clean aesthetic.
//   • Smooth slide-and-fade step transitions (§3.4).

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/responsive_auth_scaffold.dart';
import '../providers/signup_provider.dart';
import 'widgets/signup_step_identity.dart';
import 'widgets/signup_step_verification.dart';
import 'widgets/signup_step_password.dart';
import 'widgets/signup_step_security_questions.dart';
import 'widgets/signup_step_profile.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage>
    with SingleTickerProviderStateMixin {
  bool _goingForward = true;

  static const _stepLabels = [
    'Create Account',
    'Verify Email',
    'Create Password',
    'Security Questions',
    'Your Profile',
  ];

  void _goNext() {
    setState(() => _goingForward = true);
    context.read<SignupProvider>().nextStep();
  }

  void _goBack() {
    setState(() => _goingForward = false);
    context.read<SignupProvider>().previousStep();
  }

  Future<void> _onGoogleSignup() async {
    final signupProvider = context.read<SignupProvider>();
    final success = await signupProvider.signupWithGoogle();
    if (!mounted || !success) return;
    // A brand-new account already advanced to the Profile Details step
    // (via notifyListeners() inside signupWithGoogle()) — nothing more to do.
    // An existing account signing back in has no profile step to fill in.
    if (signupProvider.lastGoogleSignInWasExisting) {
      await context.read<AuthProvider>().validateSession();
      if (mounted) context.go('/home');
    }
  }

  Future<void> _onComplete() async {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    // Registration, OTP verification, and login already happened during the
    // Identity/Verification steps (SignupProvider.sendOtp/verifyOtp) — this
    // just syncs AuthProvider to the session that's already been established.
    //
    // The Google-resumed flow is already AuthAuthenticated by this point
    // (set when the login/signup Google button completed) — calling
    // validateSession() again would still work, but its transient
    // AuthValidating state makes go_router's refreshListenable briefly
    // reroute through /loading, which (for the resumeProfile=true case)
    // re-enters this route and recreates SignupProvider, discarding the
    // just-completed step. Skip the redundant revalidation when we're
    // already authenticated.
    if (authProvider.state is! AuthAuthenticated) {
      await authProvider.validateSession();
    }
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final sc       = Theme.of(context).extension<SystematicClarityTheme>()!;
    final provider = context.watch<SignupProvider>();
    final step     = provider.currentStep;

    return ResponsiveAuthScaffold(
      topBar: step == 0 ? null : _buildTopBar(sc, provider, step),
      body: step == 0
          // ── Step 1: Full brand layout (matches stitch reference exactly) ──
          ? _buildStep1Layout(sc, provider)
          // ── Steps 2-5: Compact layout with progress bar ──────────────────
          : _buildWizardBody(sc, provider, step),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Step 1 — matches the Stitch design 1:1
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildStep1Layout(SystematicClarityTheme sc, SignupProvider provider) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Brand header ─────────────────────────────────────────────────
              const SizedBox(height: 8),
              _BrandHeader(sc: sc),
              const SizedBox(height: 20),

              // ── "Create Account" form ─────────────────────────────────────────
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: SignupStepIdentity(
                  key: const ValueKey('identity'),
                  onContinue: _goNext,
                  onGoogleSignup: _onGoogleSignup,
                ),
              ),

              // ── Already have an account? ──────────────────────────────────────
              const SizedBox(height: 8),
              _AlreadyHaveAccount(sc: sc),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Steps 2–5 body — top bar is hoisted out to ResponsiveAuthScaffold.topBar
  // ─────────────────────────────────────────────────────────────────────────────
  Widget _buildWizardBody(
      SystematicClarityTheme sc, SignupProvider provider, int step) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                reverseDuration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  final offsetIn = _goingForward
                      ? const Offset(0.08, 0)
                      : const Offset(-0.08, 0);
                  final slideAnim = Tween<Offset>(
                    begin: offsetIn,
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ));
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(position: slideAnim, child: child),
                  );
                },
                child: _buildStep(step),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(SystematicClarityTheme sc, SignupProvider provider, int step) {
    // A Google-resumed flow only ever shows this one step (Profile Details) —
    // display it as "Step 2 of 2" (Google sign-in being the implicit step 1)
    // rather than the full 5-step wizard's "Step 5 of 5", which would be
    // misleading since steps 1-4 never happened for this user.
    final total = provider.isGoogleResumedFlow ? 2 : SignupProvider.totalSteps;
    final displayStep = provider.isGoogleResumedFlow ? 2 : step + 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        border: Border(
          bottom: BorderSide(color: sc.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: provider.canGoBack ? _goBack : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: provider.canGoBack
                    ? sc.surfaceContainerLow
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: provider.canGoBack
                      ? sc.outlineVariant
                      : Colors.transparent,
                ),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: provider.canGoBack ? sc.onSurface : Colors.transparent,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Step label + progress
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _stepLabels[step],
                      style: sc.labelMD.copyWith(color: sc.onSurface),
                    ),
                    Text(
                      'Step $displayStep of $total',
                      style: sc.bodySM,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: displayStep / total,
                    backgroundColor: const Color(0xFFC3C5D8).withValues(alpha: 0.4),
                    valueColor: AlwaysStoppedAnimation<Color>(sc.primary),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),
          // Close
          GestureDetector(
            onTap: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/login');
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: sc.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: sc.outlineVariant),
              ),
              child: Icon(Icons.close_rounded, color: sc.onSurfaceVariant, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(int step) {
    switch (step) {
      case 0:
        return SignupStepIdentity(
          key: const ValueKey('identity'),
          onContinue: _goNext,
          onGoogleSignup: _onGoogleSignup,
        );
      case 1:
        return SignupStepVerification(
          key: const ValueKey('verification'),
          onVerified: _goNext,
        );
      case 2:
        return SignupStepPassword(
          key: const ValueKey('password'),
          onContinue: _goNext,
        );
      case 3:
        return SignupStepSecurityQuestions(
          key: const ValueKey('security'),
          onContinue: _goNext,
        );
      case 4:
        return SignupStepProfile(
          key: const ValueKey('profile'),
          onComplete: _onComplete,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Brand Header — matches the stitch design: wallet icon + FinWhiz + tagline
// ─────────────────────────────────────────────────────────────────────────────
class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.sc});
  final SystematicClarityTheme sc;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Wallet icon — matches stitch "account_balance_wallet" filled style
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: sc.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.account_balance_wallet_rounded,
            size: 26,
            color: sc.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'FinWhiz',
          style: sc.headlineXL.copyWith(
            color: sc.primary,
            fontSize: 28,
            letterSpacing: -0.02 * 28,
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
// "Already have an account? Log In" footer link
// ─────────────────────────────────────────────────────────────────────────────
class _AlreadyHaveAccount extends StatelessWidget {
  const _AlreadyHaveAccount({required this.sc});
  final SystematicClarityTheme sc;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: sc.bodySM.copyWith(color: sc.onSurfaceVariant),
        ),
        GestureDetector(
          onTap: () => context.go('/login'),
          child: Text(
            'Log In',
            style: sc.labelSM.copyWith(color: sc.primary),
          ),
        ),
      ],
    );
  }
}
