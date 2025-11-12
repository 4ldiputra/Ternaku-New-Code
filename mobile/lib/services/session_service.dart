import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart'; // Sesuaikan path jika perlu

class SessionService {
  // Simpan data setelah login berhasil
  static Future<void> saveLoginData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    final userId = data['userid'] ?? 0;
    final userRole = data['role'] ?? 'peternak';
    final userName = data['username'] ?? '';
    final fullName = data['fullname'] ?? '';
    final userEmail = data['email'] ?? userName; // Fallback ke username jika email field tidak ada
    final kelompokId = data['kelompokid'] ?? userId;
    final kode = data['kode'] ?? '';
    final token = data['token'];

    await prefs.setBool(AppConfig.keyIsLoggedIn, true);
    await prefs.setString(AppConfig.keyUserType, userRole);
    await prefs.setInt(AppConfig.keyUserId, userId);
    await prefs.setString(
        AppConfig.keyUserName, fullName.isNotEmpty ? fullName : userName);
    await prefs.setString(AppConfig.keyUserEmail, userEmail);
    await prefs.setInt('kelompokId', kelompokId);
    await prefs.setString('kode', kode);

    if (token != null) {
      await prefs.setString('token', token);
    }

    print(
        '✅ Session Saved - Role: $userRole, UserID: $userId, KelompokID: $kelompokId, Kode: $kode');
  }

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
}