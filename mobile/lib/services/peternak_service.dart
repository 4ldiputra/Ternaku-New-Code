import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart'; // Sesuaikan path

class PeternakService {
  // Get List Peternak by Kelompok
  static Future<Map<String, dynamic>> getListPeternak(int kelompokId) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/viewpeternak/kelompok/$kelompokId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(AppConfig.timeoutDuration);

      print('List Peternak Response: ${response.body}');
      final data = jsonDecode(response.body);

      final isSuccess = response.statusCode == 200 &&
          (data['success'] == true || data['success'] == 'true');

      if (isSuccess) {
        return {
          'success': true,
          'message': data['message'] ?? 'Data berhasil diambil',
          'data': data['data'], // List of peternak
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil data peternak',
        'data': [],
      };
    } catch (e) {
      print('List Peternak Error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
        'data': [],
      };
    }
  }

  // Add Peternak (Tambah Anggota Kelompok)
  static Future<Map<String, dynamic>> addPeternak({
    required int userId,
    required int kelompokId,
    required String peternakName,
    required String alamat,
    required String phone,
    required String email,
    required String username,
    required String password,
    String? gender,
  }) async {
    try {
      final body = {
        'userid': userId.toString(),
        'kelompokid': kelompokId.toString(),
        'peternak_name': peternakName,
        'alamat': alamat,
        'phone1': phone,
        'phone2': phone,
        'email': email,
        'username': username,
        'password': password,
        'gender': gender ?? 'L',
        'status': 'ACTIVE',
      };

      print('Add Peternak Request Body: $body');

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/addpeternak'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body,
      ).timeout(AppConfig.timeoutDuration);

      print('Add Peternak Response: ${response.body}');
      final data = jsonDecode(response.body);

      final isSuccess = response.statusCode == 200 &&
          (data['success'] == true || data['success'] == 'true');

      return {
        'success': isSuccess,
        'message': data['message'] ??
            (isSuccess
                ? 'Peternak berhasil ditambahkan'
                : 'Gagal menambah peternak'),
        'data': data['data'],
      };
    } catch (e) {
      print('Add Peternak Error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }
}