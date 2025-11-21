import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart'; // Sesuaikan path
import '../../models/laporan_model.dart'; // Sesuaikan path
import '../../models/penjualan_model.dart'; // Sesuaikan path
import '../../models/monitoring_model.dart'; // Sesuaikan path
import '../../models/marketplace_model.dart'; // Sesuaikan path

class DataService {
  // --- Get Laporan Data (Tidak Diubah) ---
  static Future<Map<String, dynamic>> getLaporanData(int peternakId) async {
    // ... (kode getLaporanData) ...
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

  // --- Get Penjualan Data (Tidak Diubah) ---
  static Future<Map<String, dynamic>> getPenjualanData(int peternakId) async {
    // ... (kode getPenjualanData) ...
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

  // --- Get Monitoring Data (Tidak Diubah) ---
  static Future<Map<String, dynamic>> getMonitoringData(int peternakId) async {
    // ... (kode getMonitoringData) ...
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

  // --- Get Marketplace Data (Diperbarui) ---
  static Future<Map<String, dynamic>> getMarketplaceData() async {
    try {
      // Pastikan AppConfig.marketplaceEndpoint disetel ke endpoint yang mengembalikan daftar
      final response = await http
          .get(
            Uri.parse('${AppConfig.baseUrl}${AppConfig.marketplaceEndpoint}'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(AppConfig.timeoutDuration);

      final data = jsonDecode(response.body);
      
      // Tambahkan debug print untuk verifikasi API response
      print('API Response Status (Marketplace): ${response.statusCode}');

      if (response.statusCode == 200 && data['success'] == true) {
        List<MarketplaceModel> marketplaceList = [];
        if (data['data'] != null && data['data'] is List) {
          marketplaceList = (data['data'] as List)
              .map((item) => MarketplaceModel.fromJson(item))
              .toList();
        }

        return {
          'success': true,
          'message': data['message'],
          'data': marketplaceList,
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Gagal mengambil data marketplace',
        'data': null,
      };
    } catch (e) {
      print('Marketplace Data Error: $e'); // Log Error
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }
}