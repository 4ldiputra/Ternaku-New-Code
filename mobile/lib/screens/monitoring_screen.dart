// lib/screens/monitoring_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../config/app_colors.dart';
import '../services/api_service.dart';
import '../models/monitoring_model.dart';
import '../widgets/monitoring_card.dart';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({Key? key}) : super(key: key);

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<MonitoringModel> _allMonitoring = [];
  List<MonitoringModel> _filteredMonitoring = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _filterJenis;

  final List<String> _jenisHewan = [
    'Semua',
    'KAMBING',
    'SAPI',
    'DOMBA',
    'AYAM',
    'BEBEK',
  ];

  @override
  void initState() {
    super.initState();
    _loadMonitoringData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      _filterMonitoring();
    });
  }

  void _filterMonitoring() {
    List<MonitoringModel> filtered = _allMonitoring;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((monitoring) {
        return monitoring.kodeTernak.toLowerCase().contains(_searchQuery) ||
            monitoring.jenis.toLowerCase().contains(_searchQuery) ||
            monitoring.ras.toLowerCase().contains(_searchQuery) ||
            monitoring.rfid.toLowerCase().contains(_searchQuery) ||
            monitoring.peternakName.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    // Filter by jenis
    if (_filterJenis != null && _filterJenis != 'Semua') {
      filtered = filtered
          .where((monitoring) => monitoring.jenis.toUpperCase() == _filterJenis)
          .toList();
    }

    setState(() {
      _filteredMonitoring = filtered;
    });
  }

  Future<void> _loadMonitoringData() async {
    setState(() => _isLoading = true);

    try {
      int userId = await ApiService.getUserId();
      final result = await ApiService.getMonitoringData(userId);

      if (mounted) {
        setState(() {
          if (result['success']) {
            _allMonitoring = result['data'] ?? [];
            _filteredMonitoring = _allMonitoring;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text(
          'Monitoring Ternak',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        // ✅ Refresh icon removed - only pull-to-refresh available
      ),
      body: Column(
        children: [
          // Search Bar Section
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                // Search TextField
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari kode, jenis, ras, RFID, peternak...',
                      hintStyle: TextStyle(
                        color: AppColors.grey,
                        fontSize: 14,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.primary,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: AppColors.grey,
                              ),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
                
                // Filter Chips
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _jenisHewan.length,
                    itemBuilder: (context, index) {
                      final jenis = _jenisHewan[index];
                      final isSelected = _filterJenis == jenis ||
                          (jenis == 'Semua' && _filterJenis == null);
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            jenis,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _filterJenis = jenis == 'Semua' ? null : jenis;
                              _filterMonitoring();
                            });
                          },
                          backgroundColor: Colors.white,
                          selectedColor: AppColors.primary,
                          checkmarkColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Results count and filters
          if (!_isLoading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppColors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Menampilkan ${_filteredMonitoring.length} dari ${_allMonitoring.length} data',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  if (_searchQuery.isNotEmpty || _filterJenis != null)
                    TextButton.icon(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _filterJenis = null;
                          _filterMonitoring();
                        });
                      },
                      icon: const Icon(Icons.clear_all, size: 16),
                      label: const Text(
                        'Reset',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                ],
              ),
            ),

          // Monitoring List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: SpinKitThreeBounce(
                      color: AppColors.primary,
                      size: 40,
                    ),
                  )
                : _filteredMonitoring.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadMonitoringData,
                        color: AppColors.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredMonitoring.length,
                          itemBuilder: (context, index) {
                            return MonitoringCard(
                              monitoring: _filteredMonitoring[index],
                              onStatusUpdated: _loadMonitoringData, // ✅ TAMBAHKAN INI!
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasActiveFilter = _searchQuery.isNotEmpty || _filterJenis != null;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
                hasActiveFilter ? Icons.search_off : Icons.event_note_outlined,
                size: 64,
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              hasActiveFilter
                  ? 'Tidak ada hasil'
                  : 'Belum ada data monitoring',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasActiveFilter
                  ? 'Coba gunakan kata kunci\natau filter yang berbeda'
                  : 'Data monitoring ternak\nakan muncul di sini',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.grey,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasActiveFilter) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _filterJenis = null;
                    _filterMonitoring();
                  });
                },
                icon: const Icon(Icons.clear_all),
                label: const Text('Reset Pencarian'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}