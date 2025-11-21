import 'package:flutter/material.dart';
// import '../models/penjualan_model.dart'; // <--- HAPUS ATAU GANTI
import '../models/marketplace_model.dart'; // <--- GANTI ke MarketplaceModel
import 'package:intl/intl.dart';
import '../services/ternak_service.dart';
import '../config/app_config.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class DetailPage extends StatefulWidget {
  // Ganti tipe data product menjadi MarketplaceModel
  final MarketplaceModel product;
  const DetailPage({super.key, required this.product});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isLoadingDetails = true;
  List<dynamic> _detailPerkembangan = [];

  @override
  void initState() {
    super.initState();
    _loadDetailData();
  }

  // Helper untuk menghitung umur (karena field 'umur' tidak ada di MarketplaceModel)
  String _calculateAge(String tglLahir) {
    try {
      if (tglLahir.isEmpty) return 'N/A';
      final dateOfBirth = DateTime.parse(tglLahir);
      final today = DateTime.now();
      
      int years = today.year - dateOfBirth.year;
      int months = today.month - dateOfBirth.month;
      
      if (months < 0 || (months == 0 && today.day < dateOfBirth.day)) {
        years--;
        months += 12;
      }
      
      if (years > 0) {
          return '$years Tahun';
      } else if (months > 0) {
          return '$months Bulan';
      } else {
          return 'Baru Lahir';
      }

    } catch (e) {
      return 'N/A';
    }
  }

  // Helper untuk parsing hargaJual (String) ke int
  int _parseHargaJual(String hargaJualStr) {
    String cleanString = hargaJualStr.replaceAll(RegExp(r'[^\d]'), '');
    return int.tryParse(cleanString) ?? 0;
  }

  Future<void> _loadDetailData() async {
    setState(() {
      _isLoadingDetails = true;
    });

    try {
      final ternakId = widget.product.ternakId;
      print('🔍 Fetching development details for Ternak ID: $ternakId');

      final result = await TernakService.getDetailPerkembangan(ternakId);

      if (mounted) {
        setState(() {
          if (result['success'] && result['data'] is List) {
            _detailPerkembangan = result['data'] as List;
          } else {
            print('Error fetching detail: ${result['message']}');
          }
          _isLoadingDetails = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingDetails = false;
        });
        print('Error loading detail data: $e');
      }
    }
  }

  String _getProductName() {
    return '${widget.product.jenis} (${widget.product.ternakId.toString().padLeft(4, '0')})';
  }

  Widget _buildPlaceholder(double height) {
    return Container(
      height: height,
      color: Colors.grey[200],
      child: Center(
        child: Icon(Icons.broken_image, color: Colors.grey[400], size: 50),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDevelopmentHistory() {
    if (_isLoadingDetails) {
      return const Center(
        child: SpinKitThreeBounce(color: Colors.blue, size: 20),
      );
    }

    if (_detailPerkembangan.isEmpty) {
      return const Center(
        child: Text('Tidak ada riwayat perkembangan tersedia.',
            style: TextStyle(fontStyle: FontStyle.italic)),
      );
    }

    // Mengurutkan riwayat berdasarkan tanggal (asumsi monitoring_date adalah string tanggal-waktu)
    _detailPerkembangan.sort((a, b) => (b['monitoring_date'] ?? '').compareTo(a['monitoring_date'] ?? ''));
    
    final recentHistory = _detailPerkembangan.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Perkembangan Terakhir',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ...recentHistory.map((detail) {
          // Mengambil monitoring_date yang merupakan field di MarketplaceModel
          final tanggal = detail['tanggal'] ?? detail['monitoring_date'] ?? '-'; 
          final berat = detail['berat'] ?? 'N/A';
          final kondisi = detail['kondisi'] ?? 'N/A';
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              '• ${tanggal.toString().substring(0, 10)} | Berat: ${berat} Kg | Kondisi: $kondisi',
              style: const TextStyle(fontSize: 14),
            ),
          );
        }).toList(),
        if (_detailPerkembangan.length > 3)
          TextButton(
              onPressed: () {}, child: const Text('Lihat Semua Riwayat...')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final int hargaJualInt = _parseHargaJual(widget.product.hargaJual);
    final String age = _calculateAge(widget.product.tglLahir);
    final imageUrl = '${AppConfig.secondUrl}${widget.product.gambar}';
    
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_getProductName()),
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: (widget.product.gambar.isNotEmpty) // <--- GANTI: Pakai product.gambar
                    ? Image.network(
                        imageUrl, // <--- GANTI: Pakai product.gambar
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 250,
                            color: Colors.grey[200],
                            child: const Center(
                                child: CircularProgressIndicator()),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholder(250);
                        },
                      )
                    : _buildPlaceholder(250),
              ),
              const SizedBox(height: 24),
              Text(
                _getProductName(),
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                formatter.format(hargaJualInt), // <--- GANTI: Pakai harga yang sudah di-parse
                style: TextStyle(
                    fontSize: 24,
                    color: Colors.orange[800],
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 10),
              const Text(
                'Spesifikasi Ternak',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildDetailRow(
                  Icons.tag, 'ID Ternak', widget.product.ternakId.toString()),
              _buildDetailRow(Icons.category, 'Jenis', widget.product.jenis),
              _buildDetailRow(
                  Icons.transgender, 'Jenis Kelamin', widget.product.jk),
              _buildDetailRow(
                  Icons.cake, 'Umur', age), // <--- GANTI: Pakai hasil perhitungan umur
              _buildDetailRow(
                  Icons.monitor_weight, 'Berat', '${widget.product.berat} Kg'),
              _buildDetailRow(
                  Icons.person, 'Peternak', widget.product.peternakName),
              const SizedBox(height: 30),
              _buildDevelopmentHistory(),
              const SizedBox(height: 30),
              const Text(
                'Hubungi peternak untuk informasi lebih lanjut.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}