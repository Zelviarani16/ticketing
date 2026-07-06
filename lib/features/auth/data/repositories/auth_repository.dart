import 'package:dio/dio.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/constants/app_constants.dart';

class AuthRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  ));

  // ============================================================
  // LOGIN - via Supabase
  // ============================================================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return {
        'token': response.data['token'],
        'user': response.data['user'],
      };
    } on DioException catch (e) {
      if (e.response?.data?['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal terhubung ke server');
    }
  }

  // ============================================================
  // REGISTER
  // ============================================================
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String token,
    String role = 'user',
  }) async {
    try {
      await _dio.post('/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      if (e.response?.data?['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Registrasi gagal');
    }
  }

  // ============================================================
  // LOGOUT
  // ============================================================
  Future<void> logout({required String token}) async {
    try {
      await _dio.post('/auth/logout',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } catch (_) {}
  }

  // ============================================================
  // FORGOT PASSWORD - Kirim reset code ke email
  // ============================================================
  Future<void> forgotPassword({required String email}) async {
    try {
      await _dio.post('/auth/forgot-password', data: {'email': email});
    } on DioException catch (e) {
      if (e.response?.data?['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal mengirim link reset password');
    }
  }

  // ============================================================
  // VERIFY RESET CODE - Cek apakah code valid
  // ============================================================
  Future<bool> verifyResetCode({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _dio.post('/auth/verify-reset-code', data: {
        'email': email,
        'code': code,
      });
      return response.data['valid'] == true;
    } on DioException catch (e) {
      if (e.response?.data?['valid'] == false) {
        return false;
      }
      throw Exception('Gagal verifikasi code');
    }
  }

  // ============================================================
  // RESET PASSWORD - Dengan code (TIDAK PERLU DEEP LINK!)
  // ============================================================
  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    try {
      await _dio.post('/auth/reset-password', data: {
        'email': email,
        'code': code,
        'password': password,
        'password_confirmation': password,
      });
    } on DioException catch (e) {
      if (e.response?.data?['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal reset password');
    }
  }

  // ============================================================
  // UPDATE PASSWORD (untuk change password di settings)
  // ============================================================
  Future<void> updatePassword({required String token, required String password}) async {
    try {
      await _dio.post('/auth/update-password',
        data: {'password': password},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
    } on DioException catch (e) {
      if (e.response?.data?['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal update password');
    }
  }

  // ============================================================
  // GET PROFILE
  // ============================================================
  Future<Map<String, dynamic>> getProfile(String token) async {
    try {
      final response = await _dio.get('/auth/profile',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['user'] as Map<String, dynamic>;
    } on DioException catch (e) {
      if (e.response?.data?['message'] != null) {
        throw Exception(e.response!.data['message']);
      }
      throw Exception('Gagal mengambil profile');
    }
  }
}
