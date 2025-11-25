import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../config/app_colors.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../services/session_service.dart';
import '../models/laporan_model.dart';
import '../widgets/info_card.dart';
import 'login_screen.dart';
import 'monitoring_screen.dart';
import 'data_ternak_screen.dart';
import 'tambah_anggota_screen.dart';
import 'daftar_anggota_screen.dart';
import 'tambah_ternak_screen.dart';
import 'penjualan_screen.dart';
import 'marketplace.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  String _userName = '';
  bool _isLoading = true;

  LaporanModel? _laporan;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _userName = await SessionService.getUserName();
      int userId = await SessionService.getUserId();

      final laporanResult = await DataService.getLaporanData(userId);

      if (mounted) {
        setState(() {
          if (laporanResult['success'] && laporanResult['data'] != null) {
            _laporan = (laporanResult['data'] as List).isNotEmpty
                ? laporanResult['data'][0]
                : null;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await AuthService.logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToMonitoring() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MonitoringScreen(),
      ),
    );
  }

  void _navigateToDataTernak() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DataTernakScreen(),
      ),
    );
  }

  // ✅ Navigasi ke PenjualanScreen (halaman lama)
  void _navigateToPenjualan() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PenjualanScreen(),
      ),
    );
  }

  // ✅ Navigasi ke MarketplacePage (halaman baru)
  void _navigateToMarketplace() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text('Marketplace'),
            leading: const BackButton(),
            scrolledUnderElevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          body: const MarketplacePage(isLoggedIn: true),
        ),
      ),
    );
  }

  void _navigateToTambahAnggota() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahAnggotaScreen(),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  void _navigateToDaftarAnggota() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DaftarAnggotaScreen(),
      ),
    );
  }

  void _navigateToTambahTernak() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahTernakScreen(),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.backgroundColor,
      drawer: _buildDrawer(),
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceColor,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.grey.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
                    icon: const Icon(
                      Icons.menu,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _getPageTitle(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _loadData,
                    icon: const Icon(
                      Icons.refresh,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),

            // Content: hanya Laporan
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: SpinKitThreeBounce(
                        color: AppColors.primary,
                        size: 40,
                      ),
                    )
                  : _buildLaporanTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.surfaceColor,
      child: Column(
        children: [
          // Header Drawer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings,
                    color: AppColors.primary,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _userName.isEmpty ? 'User' : _userName,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Admin Panel',
                  style: TextStyle(
                    color: AppColors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // Laporan tetap sebagai halaman utama dashboard
                _buildDrawerItem(
                  icon: Icons.dashboard,
                  title: 'Laporan',
                  index: 0,
                ),

                // Tambah Anggota
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToTambahAnggota();
                    },
                    leading: const Icon(
                      Icons.person_add,
                      color: AppColors.grey,
                    ),
                    title: const Text(
                      'Tambah Anggota',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                // Daftar Anggota
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToDaftarAnggota();
                    },
                    leading: const Icon(
                      Icons.people,
                      color: AppColors.grey,
                    ),
                    title: const Text(
                      'Daftar Anggota',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                // Tambah Hewan Ternak (moved above Data Hewan Ternak)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToTambahTernak();
                    },
                    leading: const Icon(
                      Icons.add_circle,
                      color: AppColors.grey,
                    ),
                    title: const Text(
                      'Tambah Hewan Ternak',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                // Data Hewan Ternak (moved below Tambah)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToDataTernak();
                    },
                    leading: const Icon(
                      Icons.format_list_bulleted,
                      color: AppColors.grey,
                    ),
                    title: const Text(
                      'Data Hewan Ternak',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                // Monitoring
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToMonitoring();
                    },
                    leading: const Icon(
                      Icons.event_note,
                      color: AppColors.grey,
                    ),
                    title: const Text(
                      'Monitoring',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                // ✅ Menu Penjualan (halaman lama)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToPenjualan(); // Ke PenjualanScreen
                    },
                    leading: const Icon(
                      Icons.sell,
                      color: AppColors.grey,
                    ),
                    title: const Text(
                      'Penjualan',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                // ✅ Menu Marketplace (halaman baru)
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToMarketplace(); // Ke MarketplacePage
                    },
                    leading: const Icon(
                      Icons.shopping_cart,
                      color: AppColors.grey,
                    ),
                    title: const Text(
                      'Marketplace',
                      style: TextStyle(
                        color: AppColors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.grey.withOpacity(0.2),
                ),
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  onTap: () {
                    Navigator.pop(context);
                    _loadData();
                  },
                  leading: const Icon(
                    Icons.refresh,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Refresh',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                ListTile(
                  onTap: () {
                    Navigator.pop(context);
                    _handleLogout();
                  },
                  leading: const Icon(
                    Icons.logout,
                    color: AppColors.error,
                  ),
                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.error,
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.15),
                  AppColors.primary.withOpacity(0.05),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        onTap: () {
          setState(() {
            _selectedIndex = index;
          });
          Navigator.pop(context);
        },
        leading: Icon(
          icon,
          color: isSelected ? AppColors.primary : AppColors.grey,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.primary : AppColors.black,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  String _getPageTitle() {
    return 'Laporan';
  }

  Widget _buildLaporanTab() {
    if (_laporan == null) {
      return const Center(
        child: Text('Data laporan tidak tersedia'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Laporan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  title: 'Total Ternak',
                  value: _laporan!.jumlahTernak.toString(),
                  icon: Icons.agriculture,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoCard(
                  title: 'Tersedia',
                  value: _laporan!.tersedia.toString(),
                  icon: Icons.check_circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  title: 'Terjual',
                  value: _laporan!.terjual.toString(),
                  icon: Icons.sell,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFf093fb), Color(0xFFF5576c)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InfoCard(
                  title: 'Laba',
                  value: 'Rp ${_formatNumber(_laporan!.laba)}',
                  icon: Icons.attach_money,
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD166), Color(0xFFFF8C00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}