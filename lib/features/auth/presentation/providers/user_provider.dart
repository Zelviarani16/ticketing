import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/data/models/user_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/data/repositories/user_repository.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

/// Notifier untuk mengelola list users
class UsersNotifier extends StateNotifier<AsyncValue<List<UserModel>>> {
  final UserRepository _repository;
  final String _token;

  UsersNotifier(this._repository, this._token) : super(const AsyncValue.loading()) {
    loadUsers();
  }

  Future<void> loadUsers() async {
    state = const AsyncValue.loading();
    try {
      final users = await _repository.getUsers(token: _token);
      state = AsyncValue.data(users);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async => await loadUsers();

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      await _repository.createUser(
        name: name,
        email: email,
        password: password,
        role: role,
        token: _token,
      );
      await loadUsers();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUser({
    required String id,
    String? name,
    String? email,
    String? role,
    String? password,
  }) async {
    try {
      await _repository.updateUser(
        id: id,
        name: name,
        email: email,
        role: role,
        password: password,
        token: _token,
      );
      await loadUsers();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _repository.deleteUser(id: id, token: _token);
      await loadUsers();
    } catch (e) {
      rethrow;
    }
  }
}

final usersProvider =
    StateNotifierProvider<UsersNotifier, AsyncValue<List<UserModel>>>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  final token = ref.watch(tokenProvider);
  return UsersNotifier(repository, token);
});

/// Provider untuk statistik user
final userStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  final usersAsync = ref.watch(usersProvider);
  return usersAsync.when(
    data: (users) {
      final stats = <String, int>{
        'total': users.length,
        'user': users.where((u) => u.role == 'user').length,
        'helpdesk': users.where((u) => u.role == 'helpdesk').length,
        'admin': users.where((u) => u.role == 'admin').length,
      };
      return stats;
    },
    loading: () => {'total': 0, 'user': 0, 'helpdesk': 0, 'admin': 0},
    error: (_, __) => {'total': 0, 'user': 0, 'helpdesk': 0, 'admin': 0},
  );
});
