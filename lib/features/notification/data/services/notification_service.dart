import 'package:dio/dio.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/constants/app_constants.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/data/models/notification_model.dart';

class NotificationService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ));

  Options _authHeader(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  // =============================================
  // AMBIL NOTIFICATIONS DARI LARAVEL API
  // =============================================
  Future<List<NotificationModel>> getNotifications(String userId, String token) async {
    try {
      final response = await _dio.get(
        '/notifications',
        options: _authHeader(token),
      );
      final List data = response.data['notifications'] ?? [];
      return data.map((e) => NotificationModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil notifikasi');
    }
  }

  // =============================================
  // AMBIL NOTIFICATIONS BERDASARKAN ROLE
  // =============================================
  Future<List<NotificationModel>> getNotificationsByRole(String role, String token) async {
    try {
      final response = await _dio.get(
        '/notifications',
        queryParameters: {'role': role},
        options: _authHeader(token),
      );
      final List data = response.data['notifications'] ?? [];
      return data.map((e) => NotificationModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil notifikasi');
    }
  }

  // =============================================
  // MARK AS READ - Single notification
  // =============================================
  Future<void> markAsRead(String id, String token) async {
    try {
      // Route: PATCH /notifications/{id}
      await _dio.patch(
        '/notifications/$id',
        options: _authHeader(token),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal menandai notifikasi');
    }
  }

  // =============================================
  // MARK ALL AS READ
  // =============================================
  Future<void> markAllAsRead(String token) async {
    try {
      // Route: PATCH /notifications/read-all
      await _dio.patch(
        '/notifications/read-all',
        options: _authHeader(token),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal menandai semua notifikasi');
    }
  }

  // =============================================
  // DELETE
  // =============================================
  Future<void> deleteNotification(String id, String token) async {
    try {
      await _dio.delete(
        '/notifications/$id',
        options: _authHeader(token),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal menghapus notifikasi');
    }
  }
}
