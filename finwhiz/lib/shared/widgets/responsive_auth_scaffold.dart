// lib/shared/widgets/responsive_auth_scaffold.dart
//
// Shared layout for the three auth surfaces (login, signup, forgot-password).
// Below AuthBreakpoints.desktop, renders exactly like the original
// Scaffold(SafeArea(body)) each screen used to own directly — mobile is
// pixel-identical to before this widget existed. At/above the breakpoint,
// adds a branded left panel alongside the form, using only existing brand
// colors/icon/wordmark (no new image assets).

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AuthBreakpoints {
  static const double desktop = 900;
}

class ResponsiveAuthScaffold extends StatelessWidget {
  const ResponsiveAuthScaffold({
    super.key,
    required this.body,
    this.topBar,
    this.backgroundColor = const Color(0xFFF7F9FB),
  });

  /// The screen's existing mobile content (e.g. a
  /// SingleChildScrollView > ConstrainedBox(480) > Column) — unchanged.
  final Widget body;

  /// Optional bar shown above [body] on every width (e.g. the signup
  /// wizard's back/progress/close bar for steps 2-4).
  final Widget? topBar;

  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= AuthBreakpoints.desktop;
          final content = SafeArea(
            child: Column(
              children: [
                if (topBar != null) topBar!,
                Expanded(child: isDesktop ? Center(child: body) : body),
              ],
            ),
          );
          if (!isDesktop) return content;
          return Row(
            children: [
              const Expanded(flex: 5, child: _AuthBrandPanel()),
              Expanded(flex: 6, child: content),
            ],
          );
        },
      ),
    );
  }
}

class _AuthBrandPanel extends StatelessWidget {
  const _AuthBrandPanel();

  static const _features = [
    (icon: Icons.receipt_long_rounded, text: 'Automatic transaction tracking'),
    (icon: Icons.savings_rounded, text: 'Loans, FDs & emergency funds in one place'),
    (icon: Icons.security_rounded, text: 'OTP-verified, two-factor account security'),
  ];

  @override
  Widget build(BuildContext context) {
    final sc = Theme.of(context).extension<SystematicClarityTheme>()!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [sc.primary, const Color(0xFF00348F)],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 52,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'FinWhiz',
                style: sc.headlineXL.copyWith(color: Colors.white, fontSize: 44, height: 1.1),
              ),
              const SizedBox(height: 12),
              Text(
                'Manage your finances with systematic clarity.',
                style: sc.bodyMD.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ..._features.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        Icon(f.icon, size: 20, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            f.text,
                            style: sc.bodySM.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
