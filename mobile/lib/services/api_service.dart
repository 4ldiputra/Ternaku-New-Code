import 'dart:convert';
import 'dart:ffi';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/user_model.dart';
import '../models/laporan_model.dart';
import '../models/penjualan_model.dart';
import '../models/ternak_model.dart';
import '../models/monitoring_model.dart';

class ApiService {
  // ========== UNIVERSAL LOGIN & REGISTER ==========
  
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
          'email': username,  // Backend pakai field 'email' untuk username
          'password': password,
        },
      ).timeout(AppConfig.timeoutDuration);

      print('Login Response: ${response.body}');
      final data = jsonDecode(response.body);
      
      // ✅ Check success as both string and boolean
      final isSuccess = response.statusCode == 200 && 
                       (data['success'] == true || data['success'] == 'true');
      
      if (isSuccess) {
        // Ambil data langsung dari root response (tidak ada nested 'data')
        final userId = data['userid'] ?? 0;
        final userRole = data['role'] ?? 'peternak';
        final userName = data['username'] ?? username;
        final fullName = data['fullname'] ?? '';
        final kelompokId = data['kelompokid'] ?? userId;
        final kode = data['kode'] ?? ''; // ✅ Ambil kode dari response login
        
        // Simpan ke SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(AppConfig.keyIsLoggedIn, true);
        await prefs.setString(AppConfig.keyUserType, userRole);
        await prefs.setInt(AppConfig.keyUserId, userId);
        await prefs.setString(AppConfig.keyUserName, fullName.isNotEmpty ? fullName : userName);
        await prefs.setString(AppConfig.keyUserEmail, username);
        await prefs.setInt('kelompokId', kelompokId);
        await prefs.setString('kode', kode); // ✅ Simpan kode
        
        // Jika ada token, simpan juga
        if (data['token'] != null) {
          await prefs.setString('token', data['token']);
        }
        
        print('✅ Login Success - Role: $userRole, UserID: $userId, KelompokID: $kelompokId, Kode: $kode');
        
        return {
          'success': true,
          'message': data['message'] ?? 'Login berhasil',
          'user_type': userRole,
          'role': userRole,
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

  // ========== LEGACY LOGIN (Backup - bisa dihapus nanti) ==========
  
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String userType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}${AppConfig.loginEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'user_type': userType,
        }),
      ).timeout(AppConfig.timeoutDuration);

      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 && data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(AppConfig.keyIsLoggedIn, true);
        await prefs.setString(AppConfig.keyUserType, userType);
        await prefs.setInt(AppConfig.keyUserId, data['data']['id'] ?? 12);
        await prefs.setString(AppConfig.keyUserName, data['data']['name'] ?? '');
        await prefs.setString(AppConfig.keyUserEmail, email);
      }

      return {
        'success': response.statusCode == 200 && data['success'] == true,
        'message': data['message'] ?? 'Login gagal',
        'data': data['data'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Error: $e',
        'data': null,
      };
    }
  }

  // ========== DATA ENDPOINTS ==========
  
  // Get Laporan Data
  static Future<Map<String, dynamic>> getLaporanData(int peternakId) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}${AppConfig.laporanEndpoint}/$peternakId'),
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
        Uri.parse('${AppConfig.baseUrl}${AppConfig.penjualanEndpoint}/$peternakId'),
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

  // Get Detail Perkembangan by Ternak ID (not peternak!)
  static Future<Map<String, dynamic>> getDetailPerkembangan(int ternakId) async {
    try {
      // Backend endpoint: /perkembangan-detail/{ternakId}
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/perkembangan-detail/$ternakId'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(AppConfig.timeoutDuration);

      print('🔍 Detail Perkembangan - TernakID: $ternakId');
      print('📍 URL: ${AppConfig.baseUrl}/perkembangan-detail/$ternakId');
      print('📊 Status: ${response.statusCode}');
      print('📦 Response Length: ${response.body.length} chars');
      
      // Check if response is HTML (error page)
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
      print('📋 Data Count: ${data['data']?.length ?? 0}');
      
      if (response.statusCode == 200 && data['success'] == true) {
        final dataList = data['data'] ?? [];
        print('✅ Detail Perkembangan Success - ${dataList.length} records');
        
        return {
          'success': true,
          'message': data['message'] ?? 'Data berhasil diambil',
          'data': dataList,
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
        'message': data['message'] ?? (response.statusCode == 200 ? 'Status berhasil diupdate' : 'Gagal update status'),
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

  // ========== USER SESSION MANAGEMENT ==========
  
  // Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Check Login Status
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConfig.keyIsLoggedIn) ?? false;
  }

  // Get User Type
  static Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.keyUserType);
  }

  // Get User ID
  static Future<int> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(AppConfig.keyUserId) ?? 0;
  }

  // Get User Name
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.keyUserName) ?? 'User';
  }

  // Get User Email
  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConfig.keyUserEmail) ?? '';
  }

  // Get Kelompok ID
  static Future<int> getKelompokId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('kelompokId') ?? 0;
  }

  // Get Kode (for Tambah Ternak auto-fill)
  static Future<String> getKode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('kode') ?? '';
  }

  // Get Token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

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
        'message': data['message'] ?? (isSuccess ? 'Peternak berhasil ditambahkan' : 'Gagal menambah peternak'),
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
        'message': data['message'] ?? (isSuccess ? 'Ternak berhasil ditambahkan' : 'Gagal menambah ternak'),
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