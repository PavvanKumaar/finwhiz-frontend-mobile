// lib/features/auth/data/google_web_button_stub.dart
//
// Non-web fallback for google_web_button.dart's conditional export.
// google_sign_in's signIn() reliably returns an idToken on
// Android/iOS/desktop, so those platforms never need the rendered button —
// this stub exists only so the conditional import compiles everywhere.

import 'package:flutter/widgets.dart';

const bool isGoogleWebButtonSupported = false;

Widget buildGoogleWebButton({
  required void Function(String idToken) onIdToken,
  required void Function(Object error) onError,
}) {
  return const SizedBox.shrink();
}
