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
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () => showComingSoonSnackBar(context)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Center(
              child: Stack(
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
                  ),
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
              child: const Text('Edit Profile'),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                _buildStatCard(context, '12', 'Accounts'),
                const SizedBox(width: 12),
                _buildStatCard(context, '47', 'Transactions'),
                const SizedBox(width: 12),
                _buildStatCard(context, '5', 'Budgets'),
              ],
            ),
            const SizedBox(height: 32),
            Align(alignment: Alignment.centerLeft, child: Text('Preferences', style: Theme.of(context).textTheme.titleLarge)),
            const SizedBox(height: 16),
            Card(
              child: Column(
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
                        onTapOverride: () => themeProvider.toggleTheme(),
                      );
                    },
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
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String value, String label) {
    return Expanded(
      child: HoverScaleWrapper(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              children: [
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20, color: Theme.of(context).primaryColor)),
                const SizedBox(height: 4),
                Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, {Widget? trailing, VoidCallback? onTapOverride}) {
    return HoverScaleWrapper(
      onTap: onTapOverride ?? () => showComingSoonSnackBar(context),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface)),
        trailing: trailing ?? Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurfaceVariant),
        onTap: onTapOverride ?? () => showComingSoonSnackBar(context),
      ),
    );
  }
}
