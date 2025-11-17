import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/penjualan_model.dart';
import '../services/data_service.dart';
import '../services/session_service.dart';
import '../widgets/sell_card.dart';
import 'sell_page.dart';

class PenjualanAktifScreen extends StatefulWidget {
  const PenjualanAktifScreen({super.key});

  @override
  State<PenjualanAktifScreen> createState() => _PenjualanAktifScreenState();
}

class _PenjualanAktifScreenState extends State<PenjualanAktifScreen> {
  List<PenjualanModel> _activeSales = [];
  bool _isLoading = true;
  int _userId = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserAndSalesData();
  }

  Future<void> _fetchUserAndSalesData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _userId = await SessionService.getUserId();
      await _loadActiveSales();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error memuat data pengguna: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadActiveSales() async {
    if (_userId == 0) return;

    try {
      final result = await DataService.getPenjualanData(_userId);

      if (mounted) {
        setState(() {
          if (result['success'] && result['data'] is List) {
            _activeSales = result['data'] as List<PenjualanModel>;
          } else {
            _activeSales = [];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error memuat penjualan: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToCreateOffer() async {
    final userName = await SessionService.getUserName();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TawarkanBaruScreen(userName: userName),
      ),
    );

    if (result == true) {
      _loadActiveSales();
    }
  }

  void _handleDelete(PenjualanModel sale) {
    _showDeleteConfirmationDialog(context, sale);
  }

  void _handleEdit(PenjualanModel sale) {
    print('Mengedit penjualan ID: ${sale.ternakId}');
  }

  void _showDeleteConfirmationDialog(BuildContext context, PenjualanModel sale) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Penawaran'),
        content: Text('Anda yakin ingin menghapus penawaran "${sale.jenis}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _performDelete(sale.ternakId);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performDelete(int ternakId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      await _loadActiveSales();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Penawaran berhasil dihapus (Simulasi).')),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saat menghapus: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Penjualan Aktif'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _navigateToCreateOffer,
                icon: const Icon(Icons.add),
                label: const Text('Buat Tawaran'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 5,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  )
                : _activeSales.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: _activeSales.length,
                        itemBuilder: (context, index) {
                          final sale = _activeSales[index];
                          return PenjualanCard(
                            sale: sale,
                            onDelete: _handleDelete,
                            onEdit: _handleEdit,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.store_mall_directory_outlined,
            size: 80,
            color: AppColors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Belum ada Penawaran Aktif',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40.0, vertical: 8.0),
            child: Text(
              'Buat tawaran pertama Anda untuk menjual ternak di Marketplace.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
