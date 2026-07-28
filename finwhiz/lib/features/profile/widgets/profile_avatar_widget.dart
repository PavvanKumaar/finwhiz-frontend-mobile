// lib/features/profile/widgets/profile_avatar_widget.dart
//
// §animation-changes  Backend-ready profile picture widget.
//
//  • Derives real initials from user.fullName (up to 2 chars) or falls back
//    to the first letter of user.email — no more hardcoded 'PK'.
//  • Gradient placeholder circle using the app's primary color palette.
//  • Upload-in-progress: semi-transparent overlay + CircularProgressIndicator
//    so the user gets immediate feedback after choosing a photo.
//  • Camera icon edit button (more universally understood than a pencil).
//  • Fully backend-wired: reads avatarUrl from AuthProvider and constructs
//    the full URL via ApiConfig.backendBaseUrl, matching the existing upload
//    pipeline in AuthProvider.uploadAvatar().

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/auth/loading_key.dart';
import '../../../core/network/api_config.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class ProfileAvatarWidget extends StatelessWidget {
  const ProfileAvatarWidget({
    super.key,
    required this.onPickImage,
  });

  /// Called when the user taps the camera edit button.
  /// The parent is responsible for launching the image picker + upload.
  final VoidCallback onPickImage;

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Extracts up to 2 initials from a full name ("John Doe" → "JD",
  /// "Alice" → "A") or falls back to the first character of the email.
  static String _initials(String? fullName, String? email) {
    if (fullName != null && fullName.trim().isNotEmpty) {
      final parts = fullName.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return parts.first[0].toUpperCase();
    }
    if (email != null && email.isNotEmpty) {
      return email[0].toUpperCase();
    }
    return '?';
  }

  @override
  Widget build(BuildContext context) {
    final auth  = context.watch<AuthProvider>();
    final user  = auth.currentUser;
    final sc    = Theme.of(context).extension<SystematicClarityTheme>()!;

    final hasAvatar   = (user?.avatarUrl ?? '').isNotEmpty;
    final isUploading = auth.isLoadingFor(LoadingKey.avatarUpload);
    final initials    = _initials(user?.fullName, user?.email);

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // ── Avatar circle ───────────────────────────────────────────────────
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Gradient placeholder — visible when no avatar image is set.
            gradient: hasAvatar
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      sc.primary,
                      sc.primary.withValues(alpha: 0.65),
                    ],
                  ),
            // Subtle ring around the avatar
            border: Border.all(
              color: sc.primary.withValues(alpha: 0.25),
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: sc.primary.withValues(alpha: 0.20),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipOval(
            child: hasAvatar
                ? Image.network(
                    '${ApiConfig.backendBaseUrl}${user?.avatarUrl ?? ''}',
                    fit: BoxFit.cover,
                    // Show gradient placeholder while the image loads from network
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return _GradientInitials(initials: initials, sc: sc);
                    },
                    errorBuilder: (context, error, stack) =>
                        _GradientInitials(initials: initials, sc: sc),
                  )
                : _GradientInitials(initials: initials, sc: sc),
          ),
        ),

        // ── Upload loading overlay ──────────────────────────────────────────
        if (isUploading)
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.45),
            ),
            child: Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(sc.onPrimary),
                ),
              ),
            ),
          ),

        // ── Camera edit button ──────────────────────────────────────────────
        Positioned(
          bottom: 0,
          right: -4,
          child: GestureDetector(
            onTap: isUploading ? null : onPickImage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: isUploading
                    ? sc.surfaceContainer
                    : sc.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: sc.primary.withValues(alpha: 0.30),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.camera_alt_rounded,
                size: 15,
                color: isUploading ? sc.onSurfaceVariant : sc.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Private gradient initials painter ─────────────────────────────────────────
class _GradientInitials extends StatelessWidget {
  const _GradientInitials({
    required this.initials,
    required this.sc,
  });

  final String initials;
  final SystematicClarityTheme sc;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.transparent,
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: initials.length == 1 ? 38 : 32,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: initials.length > 1 ? 2.0 : 0,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
