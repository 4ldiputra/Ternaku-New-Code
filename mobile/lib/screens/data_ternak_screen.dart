// lib/screens/data_ternak_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../config/app_colors.dart';
import '../services/session_service.dart';
import '../services/ternak_service.dart';
import '../models/ternak_model.dart';
import '../widgets/ternak_card.dart';

class DataTernakScreen extends StatefulWidget {
  const DataTernakScreen({Key? key}) : super(key: key);

  @override
  State<DataTernakScreen> createState() => _DataTernakScreenState();
}

class _DataTernakScreenState extends State<DataTernakScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<TernakModel> _allTernakList = [];
  List<TernakModel> _filteredTernakList = [];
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
      _filterTernak();
    });
  }

  void _filterTernak() {
    List<TernakModel> filtered = _allTernakList;

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((ternak) {
        return ternak.kodeTernak.toLowerCase().contains(_searchQuery) ||
            ternak.jenis.toLowerCase().contains(_searchQuery) ||
            ternak.ras.toLowerCase().contains(_searchQuery) ||
            ternak.rfid.toLowerCase().contains(_searchQuery) ||
            ternak.peternakName.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    if (_filterJenis != null && _filterJenis != 'Semua') {
      filtered = filtered
          .where((ternak) => ternak.jenis.toUpperCase() == _filterJenis)
          .toList();
    }

    setState(() {
      _filteredTernakList = filtered;
    });
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      int userId = await SessionService.getUserId();
      final result = await TernakService.getTernakData(userId);

      if (mounted) {
        setState(() {
          if (result['success']) {
            _allTernakList = result['data'] ?? [];
            _filteredTernakList = _allTernakList;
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

  String _getAnimalEmoji(String jenis) {
    switch (jenis.toUpperCase()) {
      case 'KAMBING':
        return '🐐';
      case 'SAPI':
        return '🐄';
      case 'DOMBA':
        return '🐑';
      case 'AYAM':
        return '🐓';
      case 'BEBEK':
        return '🦆';
      default:
        return '🐾';
    }
  }

  void _showDetailDialog(TernakModel ternak) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: AppColors.cardGradient1,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getAnimalEmoji(ternak.jenis),
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ternak.kodeTernak,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            ternak.jenis,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(height: 32),
                _buildDetailRow('RFID', ternak.rfid),
                _buildDetailRow('Ras', ternak.ras),
                _buildDetailRow('Jenis Kelamin', ternak.jk),
                _buildDetailRow('Tanggal Lahir', ternak.tglLahir),
                _buildDetailRow('Umur', '${ternak.umur} tahun'),
                _buildDetailRow('Berat', '${ternak.berat} kg'),
                _buildDetailRow('Kondisi', ternak.kondisi),
                _buildDetailRow('Status', ternak.status),
                _buildDetailRow('Peternak', ternak.peternakName),
                _buildDetailRow('Tanggal Registrasi', ternak.tglRegistrasi),
                if (ternak.hargaAwal > 0)
                  _buildDetailRow(
                    'Harga Awal',
                    'Rp ${_formatNumber(ternak.hargaAwal)}',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.black,
                fontWeight: FontWeight.w600,
              ),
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
          'Data Hewan Ternak',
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
          // Search & Filter
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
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
                              _filterTernak();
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

          // Info & Reset
          if (!_isLoading)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppColors.grey),
                  const SizedBox(width: 4),
                  Text(
                    'Menampilkan ${_filteredTernakList.length} dari ${_allTernakList.length} data',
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
                          _filterTernak();
                        });
                      },
                      icon: const Icon(Icons.clear_all, size: 16),
                      label: const Text('Reset', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                ],
              ),
            ),

          // List Ternak
          Expanded(
            child: _isLoading
                ? const Center(
                    child: SpinKitThreeBounce(
                      color: AppColors.primary,
                      size: 40,
                    ),
                  )
                : _filteredTernakList.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        color: AppColors.primary,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredTernakList.length,
                          itemBuilder: (context, index) {
                            final ternak = _filteredTernakList[index];
                            return Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _showDetailDialog(ternak),
                                child: TernakCard(ternak: ternak),
                              ),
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
                hasActiveFilter ? Icons.search_off : Icons.agriculture_outlined,
                size: 64,
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              hasActiveFilter ? 'Tidak ada hasil' : 'Belum ada data ternak',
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
                  : 'Data ternak akan muncul di sini',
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
                    _filterTernak();
                  });
                },
                icon: const Icon(Icons.clear_all),
                label: const Text('Reset Pencarian'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}