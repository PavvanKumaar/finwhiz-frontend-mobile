// lib/features/auth/data/google_web_button.dart
//
// Platform-conditional export: real rendered-button implementation on web,
// no-op stub everywhere else (Android/iOS/desktop use the classic signIn()
// flow instead, wired directly in google_login_button.dart / signup).

export 'google_web_button_stub.dart' if (dart.library.html) 'google_web_button_web.dart';
