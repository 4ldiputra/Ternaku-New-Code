class AppConfig {
  // Base URL API
  static const String baseUrl = 'https://ternaku.id/api';
  static const String secondUrl = 'https://ternaku.id/';
  
  // Endpoint Authentication
  static const String loginEndpoint = '/login';
  static const String registerEndpoint = '/register';
  
  // Endpoint Data (tambahkan /{peternakid} saat request)
  static const String laporanEndpoint = '/viewlaporan/peternak';
  static const String penjualanEndpoint = '/viewpenjualan/peternak';
  static const String ternakEndpoint = '/viewternak/peternak';
  static const String peternakEndpoint = '/viewpeternak/kelompok';

  static const String marketplaceEndpoint = '/detailsupermarket/5';

  static const String perkembanganDetailEndpoint = '/perkembangan-detail';
  
  // Shared Preferences Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserType = 'user_type';
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  
  // User Types
  static const String userTypeAdmin = 'admin';
  static const String userTypeUser = 'user';
  
  // Timeout
  static const Duration timeoutDuration = Duration(seconds: 30);
}