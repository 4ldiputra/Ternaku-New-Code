import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ternaku_app/services/session_service.dart'; // Import service baru
import '../../config/app_config.dart'; // Sesuaikan path

class AuthService {
  // Register User (Universal - bisa jadi admin atau user)
  static Future<Map<String, dynamic>> register({
    required String namaLengkap,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nama_lengkap': namaLengkap,
          'email': email,
          'password': password,
        }),
      ).timeout(AppConfig.timeoutDuration);

      print('Register Response: ${response.body}');
      final data = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200 || response.statusCode == 201,
        'message': data['message'] ?? 'Registrasi gagal',
        'data': data,
      };
    } catch (e) {
      print('Register Error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }

  // Login Universal (untuk kelompok & peternak)
  static Future<Map<String, dynamic>> loginUniversal({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/login'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'email': username, // Backend pakai field 'email' untuk username
          'password': password,
        },
      ).timeout(AppConfig.timeoutDuration);

      print('Login Response: ${response.body}');
      final data = jsonDecode(response.body);

      final isSuccess = response.statusCode == 200 &&
          (data['success'] == true || data['success'] == 'true');

      if (isSuccess) {
        // ✅ Delegasikan penyimpanan ke SessionService
        // Tambahkan 'email' ke data map untuk disimpan
        data['email'] = username;
        await SessionService.saveLoginData(data);

        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil',
          'user_type': data['role'] ?? 'peternak',
          'role': data['role'] ?? 'peternak',
          'data': data,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Username atau password salah',
        'data': null,
      };
    } catch (e) {
      print('❌ Login Error: $e');
      return {
        'success': false,
        'message': 'Error koneksi: $e',
        'data': null,
      };
    }
  }

  // Logout (memanggil SessionService)
  static Future<void> logout() async {
    await SessionService.logout();
  }
}