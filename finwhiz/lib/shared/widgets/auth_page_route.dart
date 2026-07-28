// lib/shared/widgets/auth_page_route.dart
//
// §3.4  Shared slide+fade page transition between Login ↔ Signup routes.
// Used via AuthPageRoute.push(context, page) or as a GoRouter pageBuilder.
// §animation-changes  Added AuthPageRoute.slideFromBottom for the Signup flow.

import 'package:flutter/material.dart';

class AuthPageRoute<T> extends PageRouteBuilder<T> {
  AuthPageRoute({required Widget page})
      : super(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            // Forward: slide in from right + fade in
            final slide = Tween<Offset>(
              begin: const Offset(0.06, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

            final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);

            return FadeTransition(
              opacity: fade,
              child: SlideTransition(position: slide, child: child),
            );
          },
        );

  /// §animation-changes: Bottom-sheet-style entrance used for the Signup flow.
  /// Slides the page up from the full screen height below with a buttery
  /// easeOutQuart deceleration — distinct from horizontal page-push patterns.
  AuthPageRoute.slideFromBottom({required Widget page})
      : super(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            final slide = Tween<Offset>(
              begin: const Offset(0, 1.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutQuart,
              reverseCurve: Curves.easeInCubic,
            ));

            final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
              ),
            );

            return FadeTransition(
              opacity: fade,
              child: SlideTransition(position: slide, child: child),
            );
          },
        );
}
