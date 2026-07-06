import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/widgets/common_widgets.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/pages/login_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/pages/user_management_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/ticket_list_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/create_ticket_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/ticket_history_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/helpdesk_ticket_list_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/profile/presentation/pages/profile_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/presentation/pages/notification_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/presentation/providers/notification_provider.dart';

// ============================================================
// MAIN SHELL - Flat Design with Bottom Nav
// ============================================================
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with WidgetsBindingObserver {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-refresh when app comes back to foreground
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(ticketStatsProvider);
      ref.invalidate(helpdeskStatsProvider);
      ref.invalidate(unreadNotifCountProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = ref.watch(unreadNotifCountProvider);
    final role = ref.watch(authProvider).user?.role ?? 'user';

    final pages = [
      const _DashboardContent(),
      role == 'helpdesk' ? const HelpdeskTicketListPage() : const TicketListPage(),
      const NotificationPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: _FlatBottomNav(
        currentIndex: _currentIndex,
        unreadCount: unreadCount,
        role: role,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ============================================================
// FLAT BOTTOM NAVIGATION
// ============================================================
class _FlatBottomNav extends StatelessWidget {
  final int currentIndex;
  final int unreadCount;
  final String role;
  final Function(int) onTap;

  const _FlatBottomNav({
    required this.currentIndex,
    required this.unreadCount,
    required this.role,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final primary = isDark ? AppTheme.primary : AppTheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: borderColor, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _FlatNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Beranda',
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
                primaryColor: primary,
                mutedColor: textMuted,
              ),
              _FlatNavItem(
                icon: Icons.inbox_outlined,
                activeIcon: Icons.inbox,
                label: role == 'helpdesk' ? 'Ditugaskan' : (role == 'admin' ? 'Tiket' : 'Tiket'),
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
                primaryColor: primary,
                mutedColor: textMuted,
              ),
              _FlatNavItem(
                icon: Icons.notifications_outlined,
                activeIcon: Icons.notifications,
                label: 'Notifikasi',
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
                primaryColor: primary,
                mutedColor: textMuted,
                badge: unreadCount > 0 ? unreadCount : null,
              ),
              _FlatNavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
                primaryColor: primary,
                mutedColor: textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlatNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color primaryColor;
  final Color mutedColor;
  final int? badge;

  const _FlatNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.primaryColor,
    required this.mutedColor,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? primaryColor : mutedColor;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  color: color,
                  size: 24,
                ),
                if (badge != null)
                  Positioned(
                    right: -6,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppTheme.danger,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 14,
                      ),
                      child: Text(
                        badge! > 9 ? '9+' : badge.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DASHBOARD CONTENT
// ============================================================
class _DashboardContent extends ConsumerWidget {
  const _DashboardContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final role = authState.user?.role ?? 'user';
    final statsAsync = role == 'helpdesk'
        ? ref.watch(helpdeskStatsProvider)
        : ref.watch(ticketStatsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAdmin = role == 'admin';
    final isHelpdesk = role == 'helpdesk';
    final name = authState.user?.name ?? 'User';

    final bgColor = isDark ? AppTheme.darkBg : AppTheme.bgOffWhite;
    final headerBg = isDark ? AppTheme.darkSurface : AppTheme.primary;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                color: headerBg,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getGreeting(),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            _HeaderIconBtn(
                              icon: Icons.logout,
                              onTap: () async {
                                await ref.read(authProvider.notifier).logout();
                                if (context.mounted) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(builder: (_) => const LoginPage()),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _getRoleLabel(role),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAdmin
                          ? 'Statistik semua tiket'
                          : isHelpdesk
                              ? 'Statistik tugas saya'
                              : 'Statistik tiket saya',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),

                    statsAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => CustomErrorWidget(message: e.toString()),
                      data: (stats) => Column(
                        children: [
                          _StatsGrid(
                            total: stats.total,
                            open: stats.open,
                            inProgress: stats.inProgress,
                            closed: stats.closed,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            isDark ? 'Pengelolaan' : 'Menu',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),

                    _buildMenuList(role, context, isDark, textPrimary, textMuted),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // FloatingActionButton - Semua role bisa create tiket
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateTicketPage()),
        ),
        backgroundColor: AppTheme.primary,
        elevation: 2,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildMenuList(String role, BuildContext context, bool isDark, Color textPrimary, Color textMuted) {
    final items = <_MenuListItem>[];
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final dividerColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;

    if (role == 'user') {
      items.addAll([
        _MenuListItem(
          icon: Icons.inbox_outlined,
          label: 'Tiket saya',
          subtitle: 'Lihat semua tiket',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TicketListPage())),
        ),
        _MenuListItem(
          icon: Icons.history_outlined,
          label: 'Riwayat',
          subtitle: 'Tiket selesai',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TicketHistoryPage())),
        ),
        _MenuListItem(
          icon: Icons.person_outline,
          label: 'Profile',
          subtitle: 'Data akun saya',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage())),
        ),
      ]);
    } else if (role == 'admin') {
      items.addAll([
        _MenuListItem(
          icon: Icons.people_outlined,
          label: 'Kelola Pengguna',
          subtitle: 'Tambah, edit, hapus user',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserManagementPage())),
        ),
        _MenuListItem(
          icon: Icons.inbox_outlined,
          label: 'Semua tiket',
          subtitle: 'Kelola tiket masuk',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TicketListPage())),
        ),
        _MenuListItem(
          icon: Icons.folder_open_outlined,
          label: 'Tiket open',
          subtitle: 'Perlu ditangani',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TicketListPage(filterStatus: 'open'))),
        ),
        _MenuListItem(
          icon: Icons.history_outlined,
          label: 'Riwayat',
          subtitle: 'Tiket selesai',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TicketHistoryPage())),
        ),
        _MenuListItem(
          icon: Icons.person_outline,
          label: 'Profile',
          subtitle: 'Data akun saya',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage())),
        ),
      ]);
    } else {
      items.addAll([
        _MenuListItem(
          icon: Icons.assignment_outlined,
          label: 'Tiket ditugaskan',
          subtitle: 'Tiket yang harus ditangani',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpdeskTicketListPage())),
        ),
        _MenuListItem(
          icon: Icons.history_outlined,
          label: 'Riwayat tugas',
          subtitle: 'Tiket yang ditangani',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpdeskTicketListPage(filterStatus: 'closed'))),
        ),
        _MenuListItem(
          icon: Icons.person_outline,
          label: 'Profile',
          subtitle: 'Data akun saya',
          textPrimary: textPrimary,
          textMuted: textMuted,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage())),
        ),
      ]);
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i < items.length - 1)
              Divider(height: 1, color: dividerColor, indent: 56),
          ],
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Administrator';
      case 'helpdesk':
        return 'Helpdesk';
      default:
        return 'Pengguna';
    }
  }
}

// ============================================================
// STATS GRID - 3 Statuses: open, in_progress, closed
// ============================================================
class _StatsGrid extends StatelessWidget {
  final int total;
  final int open;
  final int inProgress;
  final int closed;
  final bool isDark;

  const _StatsGrid({
    required this.total,
    required this.open,
    required this.inProgress,
    required this.closed,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final dividerColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                total.toString(),
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                  height: 1,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Total tiket',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: dividerColor),
          const SizedBox(height: 12),
          // Row 1: Open & In Progress
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Open',
                  value: open,
                  color: AppTheme.statusOpen,
                  textMuted: textMuted,
                ),
              ),
              Container(width: 0.5, height: 40, color: dividerColor),
              Expanded(
                child: _StatItem(
                  label: 'Proses',
                  value: inProgress,
                  color: AppTheme.statusInProgress,
                  textMuted: textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Row 2: Closed
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Selesai',
                  value: closed,
                  color: AppTheme.statusClosed,
                  textMuted: textMuted,
                ),
              ),
              Container(width: 0.5, height: 40, color: dividerColor),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final Color textMuted;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: color,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: textMuted,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// MENU LIST ITEM - Flat divider style
// ============================================================
class _MenuListItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _MenuListItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: textMuted, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// HEADER ICON BUTTON
// ============================================================
class _HeaderIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
