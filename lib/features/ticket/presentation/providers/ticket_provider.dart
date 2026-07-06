import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/models/ticket_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/models/ticket_history_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/repositories/ticket_repository.dart';

// Token provider
final tokenProvider = Provider<String>((ref) {
  final auth = ref.watch(authProvider);
  return auth.token ?? '';
});

final ticketRepositoryProvider = Provider<TicketRepository>((ref) {
  return TicketRepository();
});

// ============================================================
// USER TICKET NOTIFIER - Untuk role 'user'
// ============================================================
class TicketNotifier extends StateNotifier<AsyncValue<List<TicketModel>>> {
  final TicketRepository _repository;
  final String? _userId;
  final String _token;

  TicketNotifier(this._repository, this._userId, this._token)
      : super(const AsyncValue.loading()) {
    loadTickets();
  }

  Future<void> loadTickets({String? status}) async {
    state = const AsyncValue.loading();
    try {
      final data = await _repository.getTickets(
        status: status,
        userId: _userId,
        token: _token,
      );
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async => await loadTickets();
}

final ticketNotifierProvider =
    StateNotifierProvider<TicketNotifier, AsyncValue<List<TicketModel>>>((ref) {
  final repository = ref.watch(ticketRepositoryProvider);
  final auth = ref.watch(authProvider);
  final token = ref.watch(tokenProvider);
  return TicketNotifier(repository, auth.user?.id, token);
});

// ============================================================
// HELPDESK TICKET NOTIFIER - Untuk role 'helpdesk'
// ============================================================
class HelpdeskTicketNotifier extends StateNotifier<AsyncValue<List<TicketModel>>> {
  final TicketRepository _repository;
  final String _helpdeskId;
  final String _token;

  HelpdeskTicketNotifier(this._repository, this._helpdeskId, this._token)
      : super(const AsyncValue.loading()) {
    loadTickets();
  }

  Future<void> loadTickets({String? status}) async {
    state = const AsyncValue.loading();
    try {
      final data = await _repository.getAssignedTickets(
        helpdeskId: _helpdeskId,
        status: status,
        token: _token,
      );
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async => await loadTickets();

  Future<TicketModel> finishTicket(String ticketId) async {
    final result = await _repository.finishTicket(
      ticketId: ticketId,
      token: _token,
    );
    // Refresh list after finish
    await loadTickets();
    return result;
  }
}

final helpdeskTicketNotifierProvider =
    StateNotifierProvider<HelpdeskTicketNotifier, AsyncValue<List<TicketModel>>>((ref) {
  final repository = ref.watch(ticketRepositoryProvider);
  final auth = ref.watch(authProvider);
  final token = ref.watch(tokenProvider);
  return HelpdeskTicketNotifier(repository, auth.user?.id ?? '', token);
});

// ============================================================
// ADMIN TICKET ACTIONS - Untuk assign ticket
// ============================================================
class AdminTicketActionsNotifier extends StateNotifier<bool> {
  final TicketRepository _repository;
  final String _token;

  AdminTicketActionsNotifier(this._repository, this._token) : super(false);

  Future<TicketModel> assignTicket({
    required String ticketId,
    required String helpdeskId,
  }) async {
    state = true;
    try {
      final result = await _repository.assignTicket(
        ticketId: ticketId,
        assignedTo: helpdeskId,
        token: _token,
      );
      state = false;
      return result;
    } catch (e) {
      state = false;
      rethrow;
    }
  }
}

final adminTicketActionsProvider =
    StateNotifierProvider<AdminTicketActionsNotifier, bool>((ref) {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);
  return AdminTicketActionsNotifier(repository, token);
});

// ============================================================
// STATS PROVIDERS
// ============================================================
final ticketStatsProvider = FutureProvider<TicketStatsModel>((ref) async {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);
  return repository.getTicketStats(token: token);
});

final helpdeskStatsProvider = FutureProvider<TicketStatsModel>((ref) async {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);
  final auth = ref.watch(authProvider);
  final helpdeskId = auth.user?.id ?? '';
  return repository.getHelpdeskStats(helpdeskId: helpdeskId, token: token);
});

// ============================================================
// HELPDESK LIST PROVIDER - Untuk dropdown assign
// ============================================================
final helpdeskUsersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);
  return repository.getHelpdeskUsers(token: token);
});

// ============================================================
// TICKET DETAIL PROVIDER
// ============================================================
final ticketDetailProvider =
    FutureProvider.family<TicketModel, String>((ref, id) async {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);
  return repository.getTicketDetail(id, token: token);
});

// ============================================================
// TICKET HISTORY PROVIDER - Riwayat perubahan status tiket
// ============================================================
final ticketHistoryProvider =
    FutureProvider.family<List<TicketHistoryModel>, String>((ref, ticketId) async {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);
  return repository.getTicketHistory(ticketId, token: token);
});

// ============================================================
// TICKET COMMENTS PROVIDER - Semua komentar di tiket
// ============================================================
final ticketCommentsProvider =
    FutureProvider.family<List<TicketCommentModel>, String>((ref, ticketId) async {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);
  return repository.getTicketComments(ticketId, token: token);
});

// ============================================================
// COMBINED TRACKING DATA - Gabungan history + comments
// ============================================================
class TrackingData {
  final List<TicketHistoryModel> history;
  final List<TicketCommentModel> comments;

  TrackingData({required this.history, required this.comments});

  // Sort semua events berdasarkan timestamp
  List<TrackingEvent> get allEvents {
    final events = <TrackingEvent>[];

    // Add history events
    for (final h in history) {
      events.add(TrackingEvent(
        type: TrackingEventType.history,
        timestamp: h.createdAt,
        userName: h.userName ?? 'Unknown',
        role: h.role,
        data: h,
      ));
    }

    // Add comment events
    for (final c in comments) {
      events.add(TrackingEvent(
        type: TrackingEventType.comment,
        timestamp: c.createdAt,
        userName: c.userName,
        role: c.role,
        data: c,
      ));
    }

    // Sort by timestamp descending (newest first)
    events.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return events;
  }
}

enum TrackingEventType { history, comment }

class TrackingEvent {
  final TrackingEventType type;
  final DateTime timestamp;
  final String userName;
  final String? role;
  final dynamic data;

  TrackingEvent({
    required this.type,
    required this.timestamp,
    required this.userName,
    this.role,
    required this.data,
  });
}

final ticketTrackingDataProvider =
    FutureProvider.family<TrackingData, String>((ref, ticketId) async {
  final repository = ref.watch(ticketRepositoryProvider);
  final token = ref.watch(tokenProvider);

  // Fetch both in parallel
  final results = await Future.wait([
    repository.getTicketHistory(ticketId, token: token),
    repository.getTicketComments(ticketId, token: token),
  ]);

  return TrackingData(
    history: results[0] as List<TicketHistoryModel>,
    comments: results[1] as List<TicketCommentModel>,
  );
});

// ============================================================
// THEME PROVIDER
// ============================================================
final themeModeProvider = StateProvider<bool>((ref) => false);
