// lib/screens/penjualan_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../config/app_colors.dart';
import '../services/api_service.dart';
import '../models/penjualan_model.dart';
import '../widgets/penjualan_card.dart';

class PenjualanScreen extends StatefulWidget {
  const PenjualanScreen({Key? key}) : super(key: key);

  @override
  State<PenjualanScreen> createState() => _PenjualanScreenState();
}

class _PenjualanScreenState extends State<PenjualanScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<PenjualanModel> _allPenjualan = [];
  List<PenjualanModel> _filteredPenjualan = [];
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
    _loadData();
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
      _filterPenjualan();
    });
  }

  void _filterPenjualan() {
    List<PenjualanModel> filtered = _allPenjualan;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((penjualan) {
        return penjualan.jenis.toLowerCase().contains(_searchQuery) ||
            penjualan.peternakName.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    if (_filterJenis != null && _filterJenis != 'Semua') {
      filtered = filtered
          .where((penjualan) => penjualan.jenis.toUpperCase() == _filterJenis)
          .toList();
    }

    setState(() {
      _filteredPenjualan = filtered;
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      int userId = await ApiService.getUserId();
      final result = await ApiService.getPenjualanData(userId);

      if (mounted) {
        setState(() {
          if (result['success']) {
            _allPenjualan = result['data'] ?? [];
            _filteredPenjualan = _allPenjualan;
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
          'Penjualan',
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
          // Search & Filter Section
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
                      hintText: 'Cari jenis, peternak...',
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
                              _filterPenjualan();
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

          // Results count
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
                    'Menampilkan ${_filteredPenjualan.length} dari ${_allPenjualan.length} data',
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
                          _filterPenjualan();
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

          // Penjualan List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: SpinKitThreeBounce(
                      color: AppColors.primary,
                      size: 40,
                    ),
                  )
                : _filteredPenjualan.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        color: AppColors.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredPenjualan.length,
                          itemBuilder: (context, index) {
                            return PenjualanCard(penjualan: _filteredPenjualan[index]);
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
                hasActiveFilter ? Icons.search_off : Icons.shopping_cart_outlined,
                size: 64,
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              hasActiveFilter
                  ? 'Tidak ada hasil'
                  : 'Belum ada data penjualan',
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
                  : 'Data penjualan akan muncul di sini',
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
                    _filterPenjualan();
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