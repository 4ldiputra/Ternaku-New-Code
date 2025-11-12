import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart'; // Sesuaikan path
import '../../models/laporan_model.dart'; // Sesuaikan path
import '../../models/penjualan_model.dart'; // Sesuaikan path
import '../../models/monitoring_model.dart'; // Sesuaikan path

class DataService {
  // Get Laporan Data
  static Future<Map<String, dynamic>> getLaporanData(int peternakId) async {
    try {
      final response = await http.get(
        Uri.parse(
            '${AppConfig.baseUrl}${AppConfig.laporanEndpoint}/$peternakId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(AppConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        List<LaporanModel> laporanList = [];
        if (data['data'] != null && data['data'] is List) {
          laporanList = (data['data'] as List)
              .map((item) => LaporanModel.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'message': data['message'],
          'data': laporanList,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil data laporan',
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

  // Get Penjualan Data
  static Future<Map<String, dynamic>> getPenjualanData(int peternakId) async {
    try {
      final response = await http.get(
        Uri.parse(
            '${AppConfig.baseUrl}${AppConfig.penjualanEndpoint}/$peternakId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(AppConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        List<PenjualanModel> penjualanList = [];
        if (data['data'] != null && data['data'] is List) {
          penjualanList = (data['data'] as List)
              .map((item) => PenjualanModel.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'message': data['message'],
          'data': penjualanList,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil data penjualan',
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

  // Get Monitoring Data
  static Future<Map<String, dynamic>> getMonitoringData(int peternakId) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/viewmonitoring/peternak/$peternakId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(AppConfig.timeoutDuration);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        List<MonitoringModel> monitoringList = [];
        if (data['data'] != null && data['data'] is List) {
          monitoringList = (data['data'] as List)
              .map((item) => MonitoringModel.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'message': data['message'],
          'data': monitoringList,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil data monitoring',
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
}