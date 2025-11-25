import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart'; // ✅ Fix: gunakan ../ bukan ../../
import '../models/ternak_model.dart'; // ✅ Fix: gunakan ../ bukan ../../

class TernakService {
  // Get Ternak Data
  static Future<Map<String, dynamic>> getTernakData(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}${AppConfig.ternakEndpoint}/$userId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(AppConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        List<TernakModel> ternakList = [];
        if (data['data'] != null && data['data'] is List) {
          ternakList = (data['data'] as List)
              .map((item) => TernakModel.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'message': data['message'],
          'data': ternakList,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil data ternak',
        'data': null,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }

  // Get Detail Perkembangan by Ternak ID
  static Future<Map<String, dynamic>> getDetailPerkembangan(
      int ternakId) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/perkembangan-detail/$ternakId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(AppConfig.timeoutDuration);

      print('🔍 Detail Perkembangan - TernakID: $ternakId');
      print('📍 URL: ${AppConfig.baseUrl}/perkembangan-detail/$ternakId');
      print('📊 Status: ${response.statusCode}');

      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        print('❌ Response is HTML, not JSON');
        return {
          'success': false,
          'message': 'Endpoint tidak ditemukan',
          'data': null,
        };
      }

      final data = jsonDecode(response.body);
      print('✅ JSON Parsed - Success: ${data['success']}');

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'message': data['message'] ?? 'Data berhasil diambil',
          'data': data['data'] ?? [],
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil detail perkembangan',
        'data': null,
      };
    } catch (e) {
      print('❌ Detail Perkembangan Error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }

  // Update Status Ternak
  static Future<Map<String, dynamic>> updateStatusTernak({
    required int userId,
    required int ternakId,
    required String status,
    required String keterangan,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/updstatus'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'userid': userId.toString(),
          'ternakid': ternakId.toString(),
          'status': status,
          'keterangan': keterangan,
        },
      ).timeout(AppConfig.timeoutDuration);

      print('Update Status Response: ${response.body}');
      final data = jsonDecode(response.body);

      return {
        'success': response.statusCode == 200 && data['success'] == true,
        'message': data['message'] ??
            (response.statusCode == 200
                ? 'Status berhasil diupdate'
                : 'Gagal update status'),
        'data': data['data'],
      };
    } catch (e) {
      print('Update Status Error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }

  // Add Ternak (Tambah Hewan Ternak)
  static Future<Map<String, dynamic>> addTernak({
    required int userId,
    required String kode,
    required String kodeTernak,
    required String rfid,
    required String jenis,
    required String jk,
    required String ras,
    required String tglLahir,
    String? indukan1,
    String? indukan2,
  }) async {
    try {
      final body = {
        'userid': userId.toString(),
        'kode': kode,
        'kodeternak': kodeTernak,
        'rfid': rfid,
        'jenis': jenis,
        'jk': jk,
        'ras': ras,
        'tgllahir': tglLahir,
        'indukan1': indukan1 ?? '',
        'indukan2': indukan2 ?? '',
      };

      print('Add Ternak Request Body: $body');

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/addternak'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body,
      ).timeout(AppConfig.timeoutDuration);

      print('Add Ternak Response: ${response.body}');
      final data = jsonDecode(response.body);

      final isSuccess = response.statusCode == 200 &&
          (data['success'] == true || data['success'] == 'true');

      return {
        'success': isSuccess,
        'message': data['message'] ??
            (isSuccess ? 'Ternak berhasil ditambahkan' : 'Gagal menambah ternak'),
        'data': data['data'],
      };
    } catch (e) {
      print('Add Ternak Error: $e');
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }
}