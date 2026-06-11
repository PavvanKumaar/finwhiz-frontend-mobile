import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;
  bool _darkMode = false;
  bool _biometric = true;
  bool _twoFactor = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── App Bar ────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Profile', style: AppTextStyles.headlineLgMobile()),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.more_horiz),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 8),

                  // ── Profile Header ─────────────────────────────────────
                  FinancialCard(
                    child: Column(
                      children: [
                        // Avatar
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.primaryContainer, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              'PK',
                              style: AppTextStyles.headlineMd(
                                  color: AppColors.primaryContainer),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Pavvan Kumar',
                            style: AppTextStyles.titleLg()),
                        const SizedBox(height: 4),
                        Text('pavvan@finwhiz.app',
                            style: AppTextStyles.bodyMd()),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: 160,
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit Profile'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Account Stats ──────────────────────────────────────
                  Row(
                    children: [
                      _StatChip(label: '12', sub: 'Accounts'),
                      const SizedBox(width: 10),
                      _StatChip(label: '47', sub: 'Transactions'),
                      const SizedBox(width: 10),
                      _StatChip(label: '5', sub: 'Budgets'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ── Preferences Section ────────────────────────────────
                  Text('Preferences',
                      style: AppTextStyles.labelMd(
                          color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 8),

                  FinancialCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SettingsTile(
                          icon: Icons.notifications_outlined,
                          label: 'Notifications',
                          trailing: Switch(
                            value: _notifications,
                            onChanged: (v) =>
                                setState(() => _notifications = v),
                          ),
                          onTap: () =>
                              setState(() => _notifications = !_notifications),
                        ),
                        const Divider(height: 1, color: AppColors.divider,
                            indent: 16, endIndent: 16),
                        SettingsTile(
                          icon: Icons.currency_rupee_outlined,
                          label: 'Currency',
                          value: 'INR ₹',
                          onTap: () {},
                          iconBg: const Color(0xFFF0FDF4),
                          iconColor: AppColors.incomeGreen,
                        ),
                        const Divider(height: 1, color: AppColors.divider,
                            indent: 16, endIndent: 16),
                        SettingsTile(
                          icon: Icons.language_outlined,
                          label: 'Language',
                          value: 'English',
                          onTap: () {},
                          iconBg: const Color(0xFFEFF6FF),
                          iconColor: AppColors.primaryContainer,
                        ),
                        const Divider(height: 1, color: AppColors.divider,
                            indent: 16, endIndent: 16),
                        SettingsTile(
                          icon: Icons.dark_mode_outlined,
                          label: 'Dark Mode',
                          trailing: Switch(
                            value: _darkMode,
                            onChanged: (v) => setState(() => _darkMode = v),
                          ),
                          onTap: () => setState(() => _darkMode = !_darkMode),
                          iconBg: const Color(0xFFF5F3FF),
                          iconColor: const Color(0xFF7C3AED),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Security Section ───────────────────────────────────
                  Text('Security',
                      style: AppTextStyles.labelMd(
                          color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 8),

                  FinancialCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SettingsTile(
                          icon: Icons.pin_outlined,
                          label: 'Change PIN',
                          onTap: () {},
                          iconBg: const Color(0xFFFFF7ED),
                          iconColor: AppColors.warningAmber,
                        ),
                        const Divider(height: 1, color: AppColors.divider,
                            indent: 16, endIndent: 16),
                        SettingsTile(
                          icon: Icons.fingerprint,
                          label: 'Biometric Auth',
                          trailing: Switch(
                            value: _biometric,
                            onChanged: (v) => setState(() => _biometric = v),
                          ),
                          onTap: () => setState(() => _biometric = !_biometric),
                          iconBg: const Color(0xFFECFDF5),
                          iconColor: AppColors.incomeGreen,
                        ),
                        const Divider(height: 1, color: AppColors.divider,
                            indent: 16, endIndent: 16),
                        SettingsTile(
                          icon: Icons.security_outlined,
                          label: 'Two-Factor Auth',
                          trailing: Switch(
                            value: _twoFactor,
                            onChanged: (v) => setState(() => _twoFactor = v),
                          ),
                          onTap: () => setState(() => _twoFactor = !_twoFactor),
                          iconBg: const Color(0xFFEFF6FF),
                          iconColor: AppColors.primaryContainer,
                        ),
                        const Divider(height: 1, color: AppColors.divider,
                            indent: 16, endIndent: 16),
                        SettingsTile(
                          icon: Icons.policy_outlined,
                          label: 'Privacy Policy',
                          onTap: () {},
                          iconBg: AppColors.surfaceContainerLow,
                          iconColor: AppColors.onSurfaceVariant,
                        ),
                        const Divider(height: 1, color: AppColors.divider,
                            indent: 16, endIndent: 16),
                        SettingsTile(
                          icon: Icons.description_outlined,
                          label: 'Terms of Service',
                          onTap: () {},
                          iconBg: AppColors.surfaceContainerLow,
                          iconColor: AppColors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Log Out ────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmLogout(context),
                      icon: const Icon(Icons.logout, size: 18,
                          color: AppColors.expenseRed),
                      label: const Text('Log Out'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.expenseRed,
                        side: const BorderSide(color: AppColors.expenseRed),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Log Out?', style: AppTextStyles.titleLg()),
        content: Text(
          'Are you sure you want to log out of FinWhiz?',
          style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.expenseRed,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stat Chip for Profile header
// ─────────────────────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.sub});
  final String label;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          children: [
            Text(label,
                style: AppTextStyles.titleLg(
                    color: AppColors.primaryContainer)),
            const SizedBox(height: 2),
            Text(sub, style: AppTextStyles.labelMd()),
          ],
        ),
      ),
    );
  }
}
