import 'package:dio/dio.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/constants/app_constants.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/models/ticket_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/models/ticket_history_model.dart';

class TicketRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ));

  Options _authHeader(String token) =>
      Options(headers: {'Authorization': 'Bearer $token'});

  // ============================================================
  // GET TICKETS - Filter sesuai role di backend
  // ============================================================
  Future<List<TicketModel>> getTickets({String? status, String? userId, required String token}) async {
    try {
      final response = await _dio.get('/tickets', options: _authHeader(token));
      final List data = response.data['tickets'];
      return data.map((e) => TicketModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil tiket');
    }
  }

  // ============================================================
  // GET TICKET DETAIL
  // ============================================================
  Future<TicketModel> getTicketDetail(String id, {required String token}) async {
    try {
      final response = await _dio.get('/tickets/$id', options: _authHeader(token));
      return TicketModel.fromJson(response.data['ticket']);
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Tiket tidak ditemukan');
    }
  }

  // ============================================================
  // GET HELPDESK USERS - Untuk dropdown assign
  // ============================================================
  Future<List<Map<String, dynamic>>> getHelpdeskUsers({required String token}) async {
    try {
      final response = await _dio.get('/users/helpdesk', options: _authHeader(token));
      final List data = response.data['helpdesks'];
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil helpdesk');
    }
  }

  // ============================================================
  // GET TICKET STATS - 3 status: open, in_progress, closed
  // ============================================================
  Future<TicketStatsModel> getTicketStats({String? userId, required String token}) async {
    try {
      final response = await _dio.get('/tickets/stats', options: _authHeader(token));
      final s = response.data['stats'];
      return TicketStatsModel(
        total: s['total'] ?? 0,
        open: s['open'] ?? 0,
        inProgress: s['in_progress'] ?? 0,
        closed: s['closed'] ?? 0,
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil statistik');
    }
  }

  // ============================================================
  // GET HELPDESK STATS - Hanya tiket yang di-assign
  // ============================================================
  Future<TicketStatsModel> getHelpdeskStats({required String helpdeskId, required String token}) async {
    try {
      final response = await _dio.get(
        '/tickets/stats',
        queryParameters: {'assigned_to': helpdeskId},
        options: _authHeader(token),
      );
      final s = response.data['stats'];
      return TicketStatsModel(
        total: s['total'] ?? 0,
        open: s['open'] ?? 0,
        inProgress: s['in_progress'] ?? 0,
        closed: s['closed'] ?? 0,
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil statistik helpdesk');
    }
  }

  // ============================================================
  // GET ASSIGNED TICKETS - Untuk helpdesk
  // ============================================================
  Future<List<TicketModel>> getAssignedTickets({required String helpdeskId, String? status, required String token}) async {
    try {
      final Map<String, dynamic> queryParams = {'assigned_to': helpdeskId};
      if (status != null) queryParams['status'] = status;
      final response = await _dio.get(
        '/tickets',
        queryParameters: queryParams,
        options: _authHeader(token),
      );
      final List data = response.data['tickets'];
      return data.map((e) => TicketModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil tiket helpdesk');
    }
  }

  // ============================================================
  // CREATE TICKET - Hanya untuk role user
  // ============================================================
  Future<TicketModel> createTicket({
    required String title,
    required String description,
    required String priority,
    required String category,
    required String createdBy,
    required String token,
  }) async {
    try {
      final response = await _dio.post('/tickets',
        data: {
          'title': title,
          'description': description,
          'priority': priority,
          'category': category,
        },
        options: _authHeader(token),
      );
      return TicketModel.fromJson(response.data['ticket']);
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Gagal membuat tiket';
      throw Exception(message);
    }
  }

  // ============================================================
  // ASSIGN TICKET - Admin only, auto set status = in_progress
  // ============================================================
  Future<TicketModel> assignTicket({
    required String ticketId,
    required String assignedTo,
    required String token,
  }) async {
    try {
      final response = await _dio.patch('/tickets/$ticketId/assign',
        data: {'assigned_to': assignedTo},
        options: _authHeader(token),
      );
      return TicketModel.fromJson(response.data['ticket']);
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Gagal assign tiket';
      throw Exception(message);
    }
  }

  // ============================================================
  // FINISH TICKET - Helpdesk only, set status = closed
  // ============================================================
  Future<TicketModel> finishTicket({
    required String ticketId,
    required String token,
  }) async {
    try {
      final response = await _dio.patch('/tickets/$ticketId/finish',
        options: _authHeader(token),
      );
      return TicketModel.fromJson(response.data['ticket']);
    } on DioException catch (e) {
      final message = e.response?.data?['message'] ?? 'Gagal menyelesaikan tiket';
      throw Exception(message);
    }
  }

  // ============================================================
  // ADD COMMENT
  // ============================================================
  Future<void> addComment({
    required String ticketId,
    required String content,
    required String token,
  }) async {
    try {
      await _dio.post('/tickets/$ticketId/comments',
        data: {'content': content},
        options: _authHeader(token),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal menambah komentar');
    }
  }

  // ============================================================
  // DELETE TICKET - Admin only
  // ============================================================
  Future<void> deleteTicket({required String ticketId, required String token}) async {
    try {
      await _dio.delete('/tickets/$ticketId',
        options: _authHeader(token),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal menghapus tiket');
    }
  }

  // ============================================================
  // GET TICKET HISTORY - Semua perubahan status tiket
  // ============================================================
  Future<List<TicketHistoryModel>> getTicketHistory(String ticketId, {required String token}) async {
    try {
      final response = await _dio.get(
        '/tickets/$ticketId/history',
        options: _authHeader(token),
      );
      final List data = response.data['history'] ?? [];
      return data.map((e) => TicketHistoryModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil riwayat tiket');
    }
  }

  // ============================================================
  // GET TICKET COMMENTS - Semua komentar di tiket
  // ============================================================
  Future<List<TicketCommentModel>> getTicketComments(String ticketId, {required String token}) async {
    try {
      final response = await _dio.get(
        '/tickets/$ticketId/comments',
        options: _authHeader(token),
      );
      final List data = response.data['comments'] ?? [];
      return data.map((e) => TicketCommentModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Gagal mengambil komentar');
    }
  }
}
