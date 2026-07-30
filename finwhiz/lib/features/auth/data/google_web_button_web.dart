// lib/features/auth/data/google_web_button_web.dart
//
// Web-only Google Sign-In button. google_sign_in_web's signIn() call is an
// OAuth2-access-token flow that never populates idToken (Google's own
// package emits a console warning about this) — the only web path that
// reliably yields a verifiable ID token is Google's own rendered button via
// google_sign_in_web's renderButton(), whose credential flows through
// GoogleSignIn.onCurrentUserChanged instead of a returned Future.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;

const bool isGoogleWebButtonSupported = true;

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
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: const ['email', 'profile']);
  StreamSubscription<GoogleSignInAccount?>? _sub;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    _sub = _googleSignIn.onCurrentUserChanged.listen(_handleAccount, onError: widget.onError);
    // Lets a returning user's session resolve without an extra click.
    _googleSignIn.signInSilently();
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
