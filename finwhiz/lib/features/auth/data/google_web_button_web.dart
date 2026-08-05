// lib/features/auth/data/google_web_button_web.dart
//
// Web-only Google Sign-In button. google_sign_in_web's signIn() call is an
// OAuth2-access-token flow that never populates idToken (Google's own
// package emits a console warning about this) — the only web path that
// reliably yields a verifiable ID token is Google's own rendered button via
// google_sign_in_web's renderButton(), whose credential flows through
// GoogleSignIn.onCurrentUserChanged instead of a returned Future.
//
// A module-level singleton instance of GoogleSignIn is used so that
// google.accounts.id.initialize() is only ever called once, regardless of
// how many times this widget is mounted/unmounted during hot-reloads or
// navigation. Creating multiple GoogleSignIn instances triggers the GSI
// "called multiple times" warning and can cause unexpected FedCM behaviour.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

const bool isGoogleWebButtonSupported = true;

/// Module-level singleton — ensures GSI is initialized exactly once per page
/// load, preventing the "google.accounts.id.initialize() is called multiple
/// times" console warning and the cascading FedCM flow-restart errors.
final GoogleSignIn _sharedGoogleSignIn =
    GoogleSignIn(scopes: const ['email', 'profile']);

Widget buildGoogleWebButton({
  required void Function(String idToken) onIdToken,
  required void Function(Object error) onError,
}) {
  return _GoogleWebButton(onIdToken: onIdToken, onError: onError);
}

class _GoogleWebButton extends StatefulWidget {
  const _GoogleWebButton({required this.onIdToken, required this.onError});

  final void Function(String idToken) onIdToken;
  final void Function(Object error) onError;

  @override
  State<_GoogleWebButton> createState() => _GoogleWebButtonState();
}

class _GoogleWebButtonState extends State<_GoogleWebButton> {
  StreamSubscription<GoogleSignInAccount?>? _sub;
  // Tracks whether we've already forwarded an idToken in this session so we
  // don't fire the callback more than once for the same credential event.
  bool _handled = false;
  // True until the first frame completes after signInSilently() is called.
  // FedCM emits a NetworkError when there is no stored credential — this flag
  // lets us suppress that pseudo-error without masking real sign-in failures.
  bool _silentPhase = true;

  @override
  void initState() {
    super.initState();
    _sub = _sharedGoogleSignIn.onCurrentUserChanged
        .listen(_handleAccount, onError: _handleError);
    // Silently resolve a returning user without requiring an extra click.
    // Safe to call multiple times; GSI is a no-op if already resolved.
    _sharedGoogleSignIn.signInSilently();
    // Clear the silent phase after the first frame so any NetworkError emitted
    // by signInSilently() (FedCM "no credential" pseudo-error) is swallowed,
    // while real errors from user-initiated sign-in are still forwarded.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _silentPhase = false);
    });
  }

  // Filters FedCM's NetworkError during the silent-sign-in phase so the
  // snackbar doesn't fire before the user has interacted with the button.
  void _handleError(Object error) {
    if (_silentPhase && error.toString().contains('NetworkError')) return;
    widget.onError(error);
  }

  Future<void> _handleAccount(GoogleSignInAccount? account) async {
    if (account == null || _handled) return;
    try {
      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null) {
        widget.onError(StateError('Google did not return an ID token.'));
        return;
      }
      _handled = true;
      widget.onIdToken(idToken);
    } catch (e) {
      widget.onError(e);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    // Reset so a freshly-mounted instance can handle the next credential event.
    _handled = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: web.renderButton(
        configuration: web.GSIButtonConfiguration(
          type: web.GSIButtonType.standard,
          theme: web.GSIButtonTheme.outline,
          size: web.GSIButtonSize.large,
          shape: web.GSIButtonShape.rectangular,
          text: web.GSIButtonText.continueWith,
        ),
      ),
    );
  }
}
