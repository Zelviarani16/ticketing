import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/settings/presentation/pages/settings_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';

// ============================================================
// PROFILE PAGE - Data Akun Saya Saja
// ============================================================
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final initial = user?.name.isNotEmpty == true ? user!.name.substring(0, 1).toUpperCase() : 'U';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? AppTheme.darkBg : AppTheme.bgOffWhite;
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Avatar
            Container(
              width: double.infinity,
              color: isDark ? AppTheme.darkSurface : AppTheme.primary,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: Column(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: Center(child: Text(initial, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600, color: Colors.white))),
                  ),
                  const SizedBox(height: 14),
                  Text(user?.name ?? '-', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
                    child: Text(_roleLabel(user?.role ?? ''), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500))),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Informasi Akun', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
                  const SizedBox(height: 12),
                  _InfoRow(icon: Icons.person_outline, label: 'Nama lengkap', value: user?.name ?? '-', bg: cardBg, borderColor: borderColor, textPrimary: textPrimary, textMuted: textMuted),
                  const SizedBox(height: 12),
                  _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user?.email ?? '-', bg: cardBg, borderColor: borderColor, textPrimary: textPrimary, textMuted: textMuted),
                  const SizedBox(height: 12),
                  _InfoRow(icon: Icons.badge_outlined, label: 'Role', value: _roleLabel(user?.role ?? ''), bg: cardBg, borderColor: borderColor, textPrimary: textPrimary, textMuted: textMuted),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'admin': return 'Administrator';
      case 'helpdesk': return 'Helpdesk';
      default: return 'Pengguna';
    }
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color bg;
  final Color borderColor;
  final Color textPrimary;
  final Color textMuted;

  const _InfoRow({required this.icon, required this.label, required this.value, required this.bg, required this.borderColor, required this.textPrimary, required this.textMuted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: borderColor, width: 0.5)),
      child: Row(
        children: [
          Icon(icon, color: textMuted, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: textMuted)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
