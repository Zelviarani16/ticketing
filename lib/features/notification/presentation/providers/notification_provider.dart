import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/data/models/notification_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/data/services/notification_service.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationNotifier extends StateNotifier<List<NotificationModel>> {
  final NotificationService _service;
  final String _userId;
  final String _role;
  final String _token;
  DateTime? _lastRefresh;
  bool _isRefreshing = false;

  NotificationNotifier(this._service, this._userId, this._role, this._token) : super([]) {
    _loadNotifications();
  }

  // Track optimistic updates
  final Set<String> _pendingMarkAsRead = {};

  Future<void> _loadNotifications() async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    // Clear state for trigger rebuild
    state = [];

    List<NotificationModel> allNotifs = [];

    try {
      if (_role == 'user') {
        // USER: Notifikasi untuk user ini saja
        final userNotifs = await _service.getNotifications(_userId, _token);
        allNotifs.addAll(userNotifs);

      } else if (_role == 'helpdesk') {
        // HELPDESK: Hanya notifikasi spesifik untuk helpdesk ini
        // - Assignment ke dia (user_id = helpdesk_id)
        // - Comment di tiket yang dia handle
        final helpdeskNotifs = await _service.getNotifications(_userId, _token);
        allNotifs.addAll(helpdeskNotifs);

      } else if (_role == 'admin') {
        // ADMIN: Semua notifikasi role=admin
        final adminNotifs = await _service.getNotificationsByRole('admin', _token);
        allNotifs.addAll(adminNotifs);
      }
    } catch (_) {}

    // Deduplicate berdasarkan ID
    final uniqueMap = <String, NotificationModel>{};
    for (final n in allNotifs) {
      if (!uniqueMap.containsKey(n.id)) {
        uniqueMap[n.id] = n;
      } else {
        final existing = uniqueMap[n.id]!;
        if (n.createdAt.isAfter(existing.createdAt)) {
          uniqueMap[n.id] = n;
        }
      }
    }

    final uniqueList = uniqueMap.values.toList();
    uniqueList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Apply pending optimistic updates
    for (final pendingId in _pendingMarkAsRead) {
      final idx = uniqueList.indexWhere((n) => n.id == pendingId);
      if (idx != -1 && !uniqueList[idx].isRead) {
        uniqueList[idx] = uniqueList[idx].copyWith(isRead: true);
      }
    }

    state = uniqueList;
    _lastRefresh = DateTime.now();
    _isRefreshing = false;
  }

  Future<void> refresh() async {
    if (_lastRefresh != null &&
        DateTime.now().difference(_lastRefresh!).inMilliseconds < 500) {
      return;
    }
    await _loadNotifications();
  }

  // MARK AS READ - Single notification
  Future<void> markAsRead(String id) async {
    final oldState = state;

    // Optimistic update - langsung update UI
    state = state.map((n) {
      if (n.id == id && !n.isRead) {
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();

    _pendingMarkAsRead.add(id);

    try {
      await _service.markAsRead(id, _token);
      _pendingMarkAsRead.remove(id);
    } catch (_) {
      _pendingMarkAsRead.remove(id);
      state = oldState;
    }
  }

  // MARK ALL AS READ
  Future<void> markAllAsRead() async {
    final unreadIds = state.where((n) => !n.isRead).map((n) => n.id).toSet();

    // Optimistic update
    state = state.map((n) => n.copyWith(isRead: true)).toList();

    _pendingMarkAsRead.addAll(unreadIds);

    try {
      await _service.markAllAsRead(_token);
      _pendingMarkAsRead.removeAll(unreadIds);
    } catch (_) {
      _pendingMarkAsRead.removeAll(unreadIds);
      await _loadNotifications();
    }
  }

  // REMOVE notification
  Future<void> remove(String id) async {
    final oldState = state;
    state = state.where((n) => n.id != id).toList();

    try {
      await _service.deleteNotification(id, _token);
    } catch (_) {
      state = oldState;
    }
  }
}

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, List<NotificationModel>>((ref) {
  final service = ref.watch(notificationServiceProvider);
  final auth = ref.watch(authProvider);
  final userId = auth.user?.id.toString() ?? '';
  final role = auth.user?.role ?? '';
  final token = auth.token ?? '';
  return NotificationNotifier(service, userId, role, token);
});

final unreadNotifCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(notificationProvider);
  return notifs.where((n) => !n.isRead).length;
});
