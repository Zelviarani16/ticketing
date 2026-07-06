import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/pages/login_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/pages/change_password_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';

// ============================================================
// SETTINGS PAGE - Pengaturan & Logout
// ============================================================
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);
    final user = ref.watch(authProvider).user;

    final bgColor = isDark ? AppTheme.darkBg : AppTheme.bgOffWhite;
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text('Pengaturan', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info
            Text('Akun', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor, width: 0.5)),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                    child: Text(
                      user?.name.isNotEmpty == true ? user!.name[0].toUpperCase() : '?',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? '-', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary)),
                        const SizedBox(height: 4),
                        Text(user?.email ?? '-', style: TextStyle(fontSize: 12, color: textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // App Settings
            Text('Pengaturan Aplikasi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor, width: 0.5)),
              child: Column(
                children: [
                  // Dark Mode Toggle
                  _SettingsTile(
                    icon: Icons.dark_mode_outlined,
                    iconColor: Colors.indigo,
                    label: 'Mode Gelap',
                    trailing: Switch(
                      value: isDark,
                      activeTrackColor: AppTheme.primary.withValues(alpha: 0.5),
                      thumbColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return AppTheme.primary;
                        }
                        return Colors.grey;
                      }),
                      onChanged: (v) => ref.read(themeModeProvider.notifier).state = v,
                    ),
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                  Divider(height: 1, color: borderColor, indent: 56),
                  // Ubah Password
                  _SettingsTile(
                    icon: Icons.lock_outline,
                    iconColor: Colors.orange,
                    label: 'Ubah Password',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordPage())),
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // About
            Text('Tentang', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor, width: 0.5)),
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.info_outline,
                    iconColor: AppTheme.primary,
                    label: 'Versi Aplikasi',
                    trailing: Text('1.0.0', style: TextStyle(fontSize: 13, color: textMuted)),
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                  Divider(height: 1, color: borderColor, indent: 56),
                  _SettingsTile(
                    icon: Icons.description_outlined,
                    iconColor: Colors.green,
                    label: 'Syarat & Ketentuan',
                    onTap: () {},
                    textPrimary: textPrimary,
                    textMuted: textMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Konfirmasi keluar'),
                      content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Keluar', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.danger,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text('Keluar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color textPrimary;
  final Color textMuted;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.trailing,
    this.onTap,
    required this.textPrimary,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 14),
            Expanded(child: Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary))),
            if (trailing != null) trailing! else if (onTap != null) Icon(Icons.chevron_right, color: textMuted, size: 22),
          ],
        ),
      ),
    );
  }
}
