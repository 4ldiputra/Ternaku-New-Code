// lib/widgets/penjualan_card.dart
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/penjualan_model.dart';

class PenjualanCard extends StatelessWidget {
  final PenjualanModel penjualan;

  const PenjualanCard({
    Key? key,
    required this.penjualan,
  }) : super(key: key);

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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.white, // <-- Background putih seperti Data Ternak
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Emoji di kiri — dalam kotak oranye kecil (diperbesar)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.3), // <-- Oranye lembut
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _getAnimalEmoji(penjualan.jenis),
                style: const TextStyle(fontSize: 32), // Diperbesar dari 24 ke 32
              ),
            ),
            const SizedBox(width: 12),
            // Info utama
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama Peternak di atas (bold)
                  Text(
                    penjualan.peternakName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black, // <-- Hitam agar jelas
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Jenis di bawah
                  Text(
                    penjualan.jenis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500, // Sedikit lebih tebal
                      color: AppColors.grey, // <-- Abudabu gelap
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Tidak ada ras di penjualan, jadi kosong atau bisa ditambahkan jika perlu
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildCompactInfo(Icons.transgender, penjualan.jk),
                      const SizedBox(width: 12),
                      _buildCompactInfo(Icons.cake, '${penjualan.umur}th'),
                      const SizedBox(width: 12),
                      _buildCompactInfo(
                          Icons.monitor_weight, '${penjualan.berat}kg'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Harga Jual sebagai badge
            if (penjualan.hargaJual > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Rp ${_formatNumber(penjualan.hargaJual)}',
                  style: TextStyle(
                    color: AppColors.success,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactInfo(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 14), // Ikon oranye
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.black, // Teks hitam agar jelas
          ),
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}