import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/data/models/user_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/data/repositories/auth_repository.dart';

// Supabase client
final supabase = Supabase.instance.client;

class AuthState {
  final UserModel? user;
  final String? token;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.token, this.isLoading = false, this.error});

  AuthState copyWith({UserModel? user, String? token, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      token: token ?? this.token,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _initAuth();
  }

  Future<void> _initAuth() async {
    // Cek apakah sudah ada session di Supabase
    final session = supabase.auth.currentSession;
    if (session != null) {
      await _loadFromSession(session);
    } else {
      // Fallback ke SharedPreferences (untuk backward compatibility)
      await _loadFromPrefs();
    }
  }

  Future<void> _loadFromSession(Session session) async {
    try {
      // Ambil data user dari Laravel API
      final userData = await _repository.getProfile(session.accessToken);
      final user = UserModel.fromJson(userData);

      // Simpan ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(user.toJson()));
      await prefs.setString('auth_token', session.accessToken);

      state = state.copyWith(user: user, token: session.accessToken);
    } catch (e) {
      debugPrint('[Auth] _loadFromSession error: $e');
      // Jika gagal ambil profile, coba load dari prefs
      await _loadFromPrefs();
    }
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    final token = prefs.getString('auth_token');
    if (userData != null && token != null) {
      final user = UserModel.fromJson(jsonDecode(userData));
      state = state.copyWith(user: user, token: token);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Login via Supabase
      debugPrint('[Auth] Login: Starting Supabase signInWithPassword');
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final session = response.session;
      if (session == null) {
        debugPrint('[Auth] Login: Session is NULL');
        throw Exception('Login gagal');
      }

      debugPrint('[Auth] Login: Session found, token length = ${session.accessToken.length}');
      debugPrint('[Auth] Login: Token prefix = ${session.accessToken.substring(0, 50)}...');

      final idToken = session.accessToken;

      // Ambil profile dari Laravel API
      debugPrint('[Auth] Login: Fetching profile from Laravel API');
      final userData = await _repository.getProfile(idToken);
      debugPrint('[Auth] Login: Profile fetched successfully');

      final user = UserModel.fromJson(userData);

      // Simpan ke SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(user.toJson()));
      await prefs.setString('auth_token', idToken);

      state = state.copyWith(user: user, token: idToken, isLoading: false);
      return true;
    } catch (e) {
      debugPrint('[Auth] Login error: $e');
      state = state.copyWith(
        isLoading: false,
        error: _parseError(e),
      );
      return false;
    }
  }

  Future<bool> register({required String name, required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);

    debugPrint('========================================');
    debugPrint('[Auth] REGISTER: Starting...');
    debugPrint('[Auth] REGISTER: name=$name, email=$email');
    debugPrint('========================================');

    try {
      // Register via Supabase
      debugPrint('[Auth] REGISTER: Step 1 - Calling supabase.auth.signUp()');
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );

      debugPrint('[Auth] REGISTER: Step 2 - Checking session...');
      debugPrint('[Auth] REGISTER: response.session = ${response.session}');
      debugPrint('[Auth] REGISTER: response.user = ${response.user}');

      // Ambil JWT dari Supabase session
      final session = response.session;

      if (session == null) {
        debugPrint('[Auth] REGISTER: WARNING - Session is NULL!');
        debugPrint('[Auth] REGISTER: Ini berarti email confirmation mungkin enabled');
        debugPrint('[Auth] REGISTER: Atau user sudah ada dengan email ini');

        // Cek apakah user sudah ada
        final existingUser = response.user;
        if (existingUser != null) {
          debugPrint('[Auth] REGISTER: User exists in Supabase but session is null');
          debugPrint('[Auth] REGISTER: User ID = ${existingUser.id}');
          debugPrint('[Auth] REGISTER: User email = ${existingUser.email}');

          // Coba login untuk dapet session
          debugPrint('[Auth] REGISTER: Attempting signInWithPassword to get session...');
          final loginResponse = await supabase.auth.signInWithPassword(
            email: email,
            password: password,
          );

          final loginSession = loginResponse.session;
          if (loginSession != null) {
            debugPrint('[Auth] REGISTER: Got session via signInWithPassword!');
            debugPrint('[Auth] REGISTER: Token length = ${loginSession.accessToken.length}');

            // Register ke Laravel dengan token ini
            await _repository.register(
              name: name,
              email: email,
              password: password,
              role: 'user',
              token: loginSession.accessToken,
            );
            debugPrint('[Auth] REGISTER: Laravel API call SUCCESS');

            state = state.copyWith(isLoading: false);
            return true;
          }
        }

        throw Exception('Registrasi gagal - session null');
      }

      debugPrint('[Auth] REGISTER: Session found!');
      debugPrint('[Auth] REGISTER: Token length = ${session.accessToken.length}');
      debugPrint('[Auth] REGISTER: Token prefix = ${session.accessToken.substring(0, 50)}...');

      final token = session.accessToken;

      // Set role default 'user' via Laravel API (pakai JWT)
      debugPrint('[Auth] REGISTER: Step 3 - Calling Laravel API /auth/register');

      try {
        await _repository.register(
          name: name,
          email: email,
          password: password,
          role: 'user',
          token: token,
        );
        debugPrint('[Auth] REGISTER: Laravel API call SUCCESS');
      } catch (laravelError) {
        debugPrint('[Auth] REGISTER: Laravel API call FAILED: $laravelError');
        // Re-throw agar masuk ke catch block
        rethrow;
      }

      debugPrint('[Auth] REGISTER: COMPLETED SUCCESSFULLY');
      state = state.copyWith(isLoading: false);
      return true;

    } on AuthException catch (e) {
      debugPrint('[Auth] REGISTER: AuthException: ${e.message}');
      String message;
      if (e.message.contains('rate limit') || e.message.contains('429')) {
        message = 'Terlalu banyak request. Tunggu beberapa menit lalu coba lagi.';
      } else if (e.message.contains('already registered')) {
        message = 'Email sudah terdaftar. Gunakan email lain.';
      } else if (e.message.contains('not allowed')) {
        message = 'Registrasi tidak diizinkan. Hubungi admin.';
      } else {
        message = e.message;
      }
      state = state.copyWith(isLoading: false, error: message);
      return false;
    } catch (e) {
      debugPrint('[Auth] REGISTER: Generic error: $e');
      debugPrint('[Auth] REGISTER: Error type: ${e.runtimeType}');
      state = state.copyWith(
        isLoading: false,
        error: _parseError(e),
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = const AuthState();
  }

  /// Forgot password via Supabase
  Future<bool> forgotPassword({required String email}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await supabase.auth.resetPasswordForEmail(email);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _parseError(e),
      );
      return false;
    }
  }

  /// Update password (reset password)
  Future<bool> updatePassword({required String newPassword}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await supabase.auth.updateUser(UserAttributes(password: newPassword));
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: _parseError(e),
      );
      return false;
    }
  }

  String _parseError(dynamic e) {
    if (e.toString().contains('Invalid login credentials')) {
      return 'Email atau password salah';
    } else if (e.toString().contains('Email not confirmed')) {
      return 'Email belum dikonfirmasi';
    } else if (e.toString().contains('already registered')) {
      return 'Email sudah terdaftar';
    }
    return e.toString().replaceAll('Exception: ', '');
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(AuthRepository());
});
