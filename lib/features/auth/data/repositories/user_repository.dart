import 'package:dio/dio.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/constants/app_constants.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/data/models/user_model.dart';

/// UserRepository - API untuk Kelola Pengguna
/// Endpoint yang dibutuhkan di backend:
///
/// GET    /api/users          - Ambil semua user
/// GET    /api/users/{id}     - Ambil satu user
/// POST   /api/users          - Buat user baru
/// PUT    /api/users/{id}     - Update user
/// DELETE /api/users/{id}     - Hapus user
/// PATCH  /api/users/{id}/role - Update role user
class UserRepository {
  final Dio _dio;

  UserRepository() : _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ));

  Options _authHeader(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  /// Ambil semua user
  Future<List<UserModel>> getUsers({required String token}) async {
    try {
      final response = await _dio.get(
        '/users',
        options: _authHeader(token),
      );

      // Handle response format yang berbeda-beda
      final List data;
      if (response.data['users'] != null) {
        data = response.data['users'] as List;
      } else if (response.data['data'] != null) {
        data = response.data['data'] as List;
      } else if (response.data is List) {
        data = response.data as List;
      } else {
        data = [];
      }

      return data.map((e) => UserModel.fromJson(e)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('Endpoint /users belum tersedia di server');
      }
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil daftar user');
    }
  }

  /// Ambil satu user
  Future<UserModel> getUserById(String id, {required String token}) async {
    try {
      final response = await _dio.get(
        '/users/$id',
        options: _authHeader(token),
      );

      final userData = response.data['user'] ?? response.data['data'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil data user');
    }
  }

  /// Buat user baru (auto create di Supabase + Laravel)
  Future<UserModel> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    required String token,
  }) async {
    try {
      // Gunakan endpoint create-with-auth untuk auto create di Supabase + Laravel
      final response = await _dio.post(
        '/users/create-with-auth',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        },
        options: _authHeader(token),
      );

      final userData = response.data['user'] ?? response.data['data'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal membuat user');
    }
  }

  /// Update user
  Future<UserModel> updateUser({
    required String id,
    String? name,
    String? email,
    String? role,
    String? password,
    required String token,
  }) async {
    try {
      final Map<String, dynamic> data = {};
      if (name != null) data['name'] = name;
      if (email != null) data['email'] = email;
      if (role != null) data['role'] = role;
      if (password != null && password.isNotEmpty) data['password'] = password;

      final response = await _dio.put(
        '/users/$id',
        data: data,
        options: _authHeader(token),
      );

      final userData = response.data['user'] ?? response.data['data'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal update user');
    }
  }

  /// Hapus user
  Future<void> deleteUser({required String id, required String token}) async {
    try {
      await _dio.delete(
        '/users/$id',
        options: _authHeader(token),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal menghapus user');
    }
  }

  /// Update role user saja
  Future<UserModel> updateUserRole({
    required String id,
    required String role,
    required String token,
  }) async {
    try {
      final response = await _dio.patch(
        '/users/$id/role',
        data: {'role': role},
        options: _authHeader(token),
      );

      final userData = response.data['user'] ?? response.data['data'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal update role');
    }
  }
}
