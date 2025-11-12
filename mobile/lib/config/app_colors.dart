import 'package:flutter/material.dart';

class AppColors {
  // Warna utama dari TernaKU (Orange) — sebagai aksen, bukan background
  static const Color primary = Color(0xFFFF8C00);
  static const Color primaryDark = Color(0xFFE67E00);
  static const Color primaryLight = Color(0xFFFFAA33);

  // Warna netral — untuk background & surface
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF212121);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color darkGrey = Color(0xFF424242);
  

  // Background utama — lebih kalem
  static const Color backgroundColor = Color(0xFFFDF6E3); // Krem lembut
  static const Color surfaceColor = Colors.white; // Putih bersih untuk card

  // Gradient untuk card — lebih halus dan estetik
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gradient card — lebih soft dan modern
  static const LinearGradient cardGradient1 = LinearGradient(
    colors: [Color(0xFFFFD166), Color(0xFFFF8C00)], // Oranye muda ke oranye
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient2 = LinearGradient(
    colors: [Color(0xFFFFA726), Color(0xFFFF6B00)], // Oranye hangat ke oranye gelap
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient3 = LinearGradient(
    colors: [Color(0xFFFF9800), Color(0xFFFF5722)], // Oranye cerah ke oranye terang
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Status color — tetap sama, tapi gunakan transparansi
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF2196F3);
}