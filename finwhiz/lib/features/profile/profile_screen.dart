import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_config.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/currency_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../shared/utils.dart';
import '../../shared/widgets/hover_scale_wrapper.dart';
import 'profile_dialogs.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ProfileScreen
// ─────────────────────────────────────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _pickAndUploadAvatar(BuildContext context) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final ext = picked.name.split('.').last.toLowerCase();
    final contentType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    if (!context.mounted) return;
    try {
      await context.read<AuthProvider>().uploadAvatar(
            bytes: bytes,
            filename: picked.name,
            contentType: contentType,
          );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not upload photo: $e')));
      }
    }
  }

  Future<void> _handleTwoFactorToggle(BuildContext context, bool enable) async {
    if (enable) {
      await showDialog<bool>(context: context, builder: (_) => const TwoFactorSetupDialog());
    } else {
      await showDialog<bool>(context: context, builder: (_) => const TwoFactorDisableDialog());
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final currency = context.watch<CurrencyProvider>().currency;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Profile',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_outlined,
                color: theme.colorScheme.onSurface),
            onPressed: () => showComingSoonSnackBar(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: theme.dividerColor),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero card ───────────────────────────────────────────────
            const Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: const _ProfileHeaderCard(),
              ),
            ),
            const SizedBox(height: 20),

            // ── Stats ───────────────────────────────────────────────────
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _StatsCard(),
            ),
            const SizedBox(height: 28),

            // ── Preferences ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    backgroundImage: (user?.avatarUrl != null)
                        ? NetworkImage('${ApiConfig.backendBaseUrl}${user!.avatarUrl}')
                        : null,
                    child: user?.avatarUrl == null
                        ? Text('PK', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor))
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => _pickAndUploadAvatar(context),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.edit, size: 16, color: Colors.white),
                      ),
                    ),
                    _ProfileTile(
                      icon: Icons.payments_outlined,
                      title: 'Currency',
                      iconColor: theme.colorScheme.primary,
                      trailing: _TrailingChip(label: 'INR ₹'),
                      onTap: () => showComingSoonSnackBar(context),
                    ),
                    _ProfileTile(
                      icon: Icons.language_outlined,
                      title: 'Language',
                      iconColor: theme.colorScheme.primary,
                      trailing: _TrailingChip(label: 'English'),
                      onTap: () => showComingSoonSnackBar(context),
                    ),
                    Consumer<ThemeProvider>(
                      builder: (context, themeProvider, _) {
                        return _ProfileTile(
                          icon: Icons.dark_mode_outlined,
                          title: 'Dark Mode',
                          iconColor: theme.colorScheme.primary,
                          trailing: Switch(
                            value: themeProvider.isDarkMode,
                            onChanged: (v) => themeProvider.toggleTheme(),
                            activeColor: theme.colorScheme.primary,
                          ),
                          onTap: () => themeProvider.toggleTheme(),
                        );
                      },
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              (user?.fullName?.isNotEmpty ?? false) ? user!.fullName! : (user?.email ?? 'FinWhiz User'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 4),
            Text(user?.email ?? '', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: user == null
                  ? null
                  : () => showDialog(context: context, builder: (_) => EditProfileDialog(user: user)),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
            ),
            const SizedBox(height: 28),

            // ── Logout ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _LogoutButton(onTap: () => context.go('/login')),
            ),
            const SizedBox(height: 32),

            // ── Footer ──────────────────────────────────────────────────
            Opacity(
              opacity: 0.3,
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'FINWHIZ',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.5,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Made for elite finance tracking',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Profile Hero Card
// ─────────────────────────────────────────────────────────────────────────────
class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary,
            Color.lerp(theme.colorScheme.primary,
                const Color(0xFF1434A4), 0.35)!,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            // Decorative blobs
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.teal.withValues(alpha: 0.15),
                ),
              ),
            ),
            // Content
            // Padding(
            //   padding: const EdgeInsets.symmetric(
            //       horizontal: 32, vertical: 36),
            //   child: Column(
            //     children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 32,
              vertical: 36,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildListTile(context, Icons.notifications_none, 'Notifications', trailing: Switch(value: true, onChanged: (v) => showComingSoonSnackBar(context))),
                  const Divider(height: 1),
                  _buildListTile(
                    context,
                    Icons.money,
                    'Currency',
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('${currency.code} ${currency.symbol}', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ]),
                    onTapOverride: () => showModalBottomSheet(
                      context: context,
                      builder: (_) => const CurrencySelectorSheet(),
                    ),
                  ),
                  const Divider(height: 1),
                  _buildListTile(context, Icons.language, 'Language', trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text('English', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)), Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant)])),
                  const Divider(height: 1),
                  Consumer<ThemeProvider>(
                    builder: (context, themeProvider, child) {
                      return _buildListTile(
                        context,
                        Icons.dark_mode_outlined,
                        'Dark Mode',
                        trailing: Switch(
                          value: themeProvider.isDarkMode,
                          onChanged: (v) => themeProvider.toggleTheme(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Align(alignment: Alignment.centerLeft, child: Text('Security & Privacy', style: Theme.of(context).textTheme.titleLarge)),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  _buildListTile(context, Icons.password, 'Change PIN'),
                  const Divider(height: 1),
                  _buildListTile(context, Icons.fingerprint, 'Biometric Auth', trailing: Switch(value: true, onChanged: (v) => showComingSoonSnackBar(context))),
                  const Divider(height: 1),
                  _buildListTile(
                    context,
                    Icons.security,
                    'Two-Factor Auth',
                    trailing: Switch(
                      value: user?.totpEnabled ?? false,
                      onChanged: (v) => _handleTwoFactorToggle(context, v),
                    ),
                    onTapOverride: () => _handleTwoFactorToggle(context, !(user?.totpEnabled ?? false)),
                  ),
                  const Divider(height: 1),
                  _buildListTile(context, Icons.privacy_tip_outlined, 'Privacy Policy'),
                  const Divider(height: 1),
                  _buildListTile(context, Icons.description_outlined, 'Terms of Service'),
                ],
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) context.go('/login');
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Log Out', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            // Trailing
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Trailing helpers
// ─────────────────────────────────────────────────────────────────────────────
class _TrailingChip extends StatelessWidget {
  final String label;

  const _TrailingChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceVariant.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.65),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: theme.colorScheme.onSurfaceVariant
              .withValues(alpha: 0.40),
        ),
      ],
    );
  }
}

class _ChevronIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.arrow_forward_ios,
      size: 16,
      color: Theme.of(context)
          .colorScheme
          .onSurfaceVariant
          .withValues(alpha: 0.40),
    );
  }
}

class _LaunchIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.launch,
      size: 18,
      color: Theme.of(context)
          .colorScheme
          .onSurfaceVariant
          .withValues(alpha: 0.40),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Logout Button
// ─────────────────────────────────────────────────────────────────────────────
class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return HoverScaleWrapper(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.error.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: theme.colorScheme.error.withValues(alpha: 0.20),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout,
                color: theme.colorScheme.error, size: 22),
            const SizedBox(width: 12),
            Text(
              'Logout Account',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}