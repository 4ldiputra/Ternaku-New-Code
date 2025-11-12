// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../config/app_colors.dart';
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'user_dashboard_screen.dart';
import '../services/session_service.dart'; // ✅ PENTING: IMPORT INI

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // Atur ke 'login' untuk produksi!!!
  final String BYPASS_MODE = 'login';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );

    _controller.forward();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Durasi splash dikurangi jadi 3 detik
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    Widget nextScreen;

    switch (BYPASS_MODE) {
      case 'admin':
        nextScreen = const AdminDashboardScreen();
        break;
      case 'user':
        nextScreen = const UserDashboardScreen();
        break;
      default:
        bool isLoggedIn = await SessionService.isLoggedIn();

        if (isLoggedIn) {
          // Jika sudah login, cek tipenya
          final userType = await SessionService.getUserType();
          if (userType == 'kelompok' || userType == 'admin') {
            nextScreen = const AdminDashboardScreen();
          } else {
            nextScreen = const UserDashboardScreen();
          }
        } else {
          // Jika belum login, baru ke LoginScreen
          nextScreen = const LoginScreen();
        }
    }

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.white,
              AppColors.primary.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Logo Section
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    children: [
                      // Logo Circle
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primary,
                              AppColors.primary.withOpacity(0.8),
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.3),
                              blurRadius: 30,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            '🐄',
                            style: TextStyle(fontSize: 80),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),

                      // App Name
                      const Text(
                        'TernaKU',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 2,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Tagline
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Manajemen Ternak Modern',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primary.withOpacity(0.8),
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Loading Indicator
                SpinKitThreeBounce(
                  color: AppColors.primary,
                  size: 30.0,
                ),

                const SizedBox(height: 20),

                // Version or Loading Text
                Text(
                  'Memuat...',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.grey.withOpacity(0.6),
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 50),

                // Bypass Indicator (hanya muncul saat testing)
                if (BYPASS_MODE != 'login')
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bug_report,
                          color: Colors.red.shade700,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Testing Mode: ${BYPASS_MODE.toUpperCase()}',
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}