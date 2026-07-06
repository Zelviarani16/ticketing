import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/presentation/providers/notification_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/presentation/pages/notification_detail_page.dart';

// ============================================================
// NOTIFICATION PAGE - Flat Design with Dark Mode
// ============================================================
class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key});

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> with WidgetsBindingObserver {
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
      ref.read(notificationProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationProvider);
    final unreadCount = ref.watch(unreadNotifCountProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.bgOffWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text('Notifikasi', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: () => ref.read(notificationProvider.notifier).refresh(),
          ),
          if (unreadCount > 0)
            TextButton(
              onPressed: () => ref.read(notificationProvider.notifier).markAllAsRead(),
              child: const Text('Baca semua', style: TextStyle(color: Colors.white70, fontSize: 13)),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? _EmptyNotifications(isDark: isDark)
          : RefreshIndicator(
              onRefresh: () => ref.read(notificationProvider.notifier).refresh(),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notif = notifications[index];
                  return _NotificationItem(
                    notification: notif,
                    isDark: isDark,
                    onTap: () {
                      ref.read(notificationProvider.notifier).markAsRead(notif.id);
                      if (notif.ticketId != null && notif.ticketId!.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => NotificationDetailPage(
                              ticketId: notif.ticketId!,
                              notificationId: notif.id,
                            ),
                          ),
                        );
                      }
                    },
                    onDismiss: () => ref.read(notificationProvider.notifier).remove(notif.id),
                  );
                },
              ),
            ),
    );
  }
}

// ============================================================
// NOTIFICATION ITEM - Flat divider style with actual timestamp
// ============================================================
class _NotificationItem extends StatelessWidget {
  final dynamic notification;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationItem({
    required this.notification,
    required this.isDark,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final isRead = notification.isRead;
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final dividerColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final iconColor = isRead ? textMuted : AppTheme.primary;

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(color: AppTheme.danger, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white)),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: cardBg,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notifications_outlined, color: iconColor, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(notification.title, style: TextStyle(fontSize: 14, fontWeight: isRead ? FontWeight.w400 : FontWeight.w500, color: textPrimary))),
                            if (!isRead) Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(notification.message, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: textMuted, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Text(_formatDateTime(notification.createdAt), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: dividerColor, indent: 68),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) {
    final bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${bulan[date.month - 1]} ${date.year}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// ============================================================
// EMPTY STATE
// ============================================================
class _EmptyNotifications extends StatelessWidget {
  final bool isDark;

  const _EmptyNotifications({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_outlined, size: 56, color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted),
          const SizedBox(height: 16),
          Text('Tidak ada notifikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? AppTheme.darkText : AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('Notifikasi tentang pembaruan tiket akan muncul di sini', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
