import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../config/app_colors.dart';
import '../services/api_service.dart';
import '../models/laporan_model.dart';
import '../models/penjualan_model.dart';
import '../models/ternak_model.dart';
import '../models/monitoring_model.dart';
import '../widgets/info_card.dart';
import '../widgets/ternak_card.dart';
import '../widgets/monitoring_card.dart';
import 'login_screen.dart';
import 'tambah_ternak_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({Key? key}) : super(key: key);

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  int _selectedIndex = 0;
  String _userName = '';
  String _userEmail = '';
  String _kelompokName = '';
  bool _isLoading = true;
  
  LaporanModel? _laporan;
  List<PenjualanModel> _penjualanList = [];
  List<TernakModel> _ternakList = [];
  List<MonitoringModel> _monitoringList = []; // ✅ ADD THIS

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
      _userName = await ApiService.getUserName();
      _userEmail = await ApiService.getUserEmail();
      int userId = await ApiService.getUserId();
      int kelompokId = await ApiService.getKelompokId();

      // Load all data
      final laporanResult = await ApiService.getLaporanData(userId);
      final penjualanResult = await ApiService.getPenjualanData(userId);
      final ternakResult = await ApiService.getTernakData(userId);
      final monitoringResult = await ApiService.getMonitoringData(userId); // ✅ ADD THIS
      
      // ✅ Get kelompok name from peternak list
      if (kelompokId > 0) {
        final peternakResult = await ApiService.getListPeternak(kelompokId);
        if (peternakResult['success'] && peternakResult['data'] != null) {
          final peternakList = peternakResult['data'] as List;
          if (peternakList.isNotEmpty) {
            // Ambil kelompok_name dari data peternak pertama
            _kelompokName = peternakList[0]['kelompok_name'] ?? 'Belum terdaftar';
          }
        }
      }

      if (mounted) {
        setState(() {
          if (laporanResult['success'] && laporanResult['data'] != null) {
            final data = laporanResult['data'];
            if (data is List && data.isNotEmpty) {
              _laporan = data[0];
              // Try to get kelompok name from laporan (might be null)
              if (_kelompokName.isEmpty) {
                try {
                  _kelompokName = _laporan?.kelompokName ?? 'Belum terdaftar';
                } catch (e) {
                  _kelompokName = 'Belum terdaftar';
                  print('Error getting kelompokName: $e');
                }
              }
            }
          }
          if (penjualanResult['success']) {
            _penjualanList = penjualanResult['data'] ?? [];
          }
          if (ternakResult['success']) {
            _ternakList = ternakResult['data'] ?? [];
          }
          if (monitoringResult['success']) { // ✅ ADD THIS
            _monitoringList = monitoringResult['data'] ?? [];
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
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Icon(Icons.logout, color: AppColors.error),
            const SizedBox(width: 12),
            const Text('Konfirmasi Logout'),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ApiService.logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Modern App Bar
            _buildModernAppBar(),
            
            // Content
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: SpinKitThreeBounce(
                        color: AppColors.primary,
                        size: 40,
                      ),
                    )
                  : IndexedStack(
                      index: _selectedIndex,
                      children: [
                        _buildDashboardTab(),
                        _buildPenjualanTab(),
                        _buildMonitoringTab(), // ✅ ADD THIS
                        _buildTernakTab(),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
      // ✅ FAB untuk tambah ternak (muncul di tab Ternak - index 3)
      floatingActionButton: _selectedIndex == 3 
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TambahTernakScreen(),
                  ),
                );
                if (result == true) {
                  _loadData(); // Refresh data setelah tambah ternak
                }
              },
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Ternak'),
            )
          : null,
    );
  }

  Widget _buildModernAppBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.person,
                  color: AppColors.white,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selamat Datang',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _userName.isEmpty ? 'Peternak' : _userName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Refresh Button
              IconButton(
                onPressed: _loadData,
                icon: Icon(
                  Icons.refresh_rounded,
                  color: AppColors.primary,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                ),
              ),
              const SizedBox(width: 8),
              // Logout Button
              IconButton(
                onPressed: _handleLogout,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.error,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.error.withOpacity(0.1),
                ),
              ),
            ],
          ),
          
          // Kelompok Badge
          if (_kelompokName.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.group,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _kelompokName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.dashboard_rounded,
                label: 'Dashboard',
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.sell_rounded,
                label: 'Penjualan',
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.monitor_heart_rounded, // ✅ ADD THIS
                label: 'Monitoring',
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.pets_rounded,
                label: 'Ternak',
                index: 3, // ✅ CHANGED from 2 to 3
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.primary.withOpacity(0.1) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.grey,
              size: 26,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTab() {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_laporan != null) ...[
              // Section Title - More subtle
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Ringkasan Data',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Stats Cards - Simpler, cleaner design
              _buildSimpleStatCard(
                title: 'Total Ternak',
                value: _laporan!.jumlahTernak.toString(),
                subtitle: 'Jumlah keseluruhan',
                icon: Icons.pets_outlined,
                color: const Color(0xFF5B8DEF),
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildCompactStatCard(
                      title: 'Tersedia',
                      value: _laporan!.tersedia.toString(),
                      icon: Icons.check_circle_outline,
                      color: const Color(0xFF38B87C),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCompactStatCard(
                      title: 'Terjual',
                      value: _laporan!.terjual.toString(),
                      icon: Icons.sell_outlined,
                      color: const Color(0xFFEB8C3A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              _buildSimpleStatCard(
                title: 'Total Laba',
                value: 'Rp ${_formatNumber(_laporan!.laba)}',
                subtitle: 'Keuntungan penjualan',
                icon: Icons.account_balance_wallet_outlined,
                color: const Color(0xFF38B87C),
              ),
              
              const SizedBox(height: 24),
              
              // Info card - softer design
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE9ECEF),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.info_outline,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tarik ke bawah untuk memperbarui data',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.grey.withOpacity(0.8),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              _buildEmptyState(
                icon: Icons.analytics_outlined,
                title: 'Data Laporan Kosong',
                subtitle: 'Belum ada data statistik peternakan',
              ),
          ],
        ),
      ),
    );
  }

  // Simple, clean stat card with white background
  Widget _buildSimpleStatCard({
    required String title,
    required String value,
    String? subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE9ECEF),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon container
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          // Text info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.grey,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.5,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.grey.withOpacity(0.7),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Compact stat card for smaller stats
  Widget _buildCompactStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE9ECEF),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPenjualanTab() {
    if (_penjualanList.isEmpty) {
      return _buildEmptyState(
        icon: Icons.shopping_cart_outlined,
        title: 'Belum Ada Penjualan',
        subtitle: 'Data penjualan akan muncul di sini',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _penjualanList.length,
        itemBuilder: (context, index) {
          return _buildPenjualanCard(_penjualanList[index]);
        },
      ),
    );
  }

  Widget _buildPenjualanCard(PenjualanModel penjualan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppColors.cardGradient2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.sell,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      penjualan.jenis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ID: ${penjualan.ternakId}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (penjualan.hargaJual > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Rp ${_formatNumber(penjualan.hargaJual)}',
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildInfoChip(Icons.transgender, penjualan.jk),
              const SizedBox(width: 8),
              _buildInfoChip(Icons.cake, '${penjualan.umur} thn'),
              const SizedBox(width: 8),
              _buildInfoChip(Icons.monitor_weight, '${penjualan.berat} kg'),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ Monitoring Tab with auto-refresh on status update
  Widget _buildMonitoringTab() {
    if (_monitoringList.isEmpty) {
      return _buildEmptyState(
        icon: Icons.monitor_heart_outlined,
        title: 'Belum Ada Data Monitoring',
        subtitle: 'Data monitoring ternak akan muncul di sini',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _monitoringList.length,
        itemBuilder: (context, index) {
          return MonitoringCard(
            monitoring: _monitoringList[index],
            onStatusUpdated: _loadData, // ✅ Auto refresh when status updated
          );
        },
      ),
    );
  }

  Widget _buildTernakTab() {
    if (_ternakList.isEmpty) {
      return _buildEmptyState(
        icon: Icons.pets_outlined,
        title: 'Belum Ada Ternak',
        subtitle: 'Data ternak Anda akan muncul di sini',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _ternakList.length,
        itemBuilder: (context, index) {
          return TernakCard(ternak: _ternakList[index]);
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.black,
            ),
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