// lib/widgets/penjualan_card.dart
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/penjualan_model.dart';
import '../screens/detail_sertifikat_screen.dart';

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
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // ✅ Navigate to detail sertifikat screen
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailSertifikatScreen(
                  penjualan: penjualan,
                  animalEmoji: _getAnimalEmoji(penjualan.jenis),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Emoji di kiri
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _getAnimalEmoji(penjualan.jenis),
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(width: 12),
                // Info utama
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        penjualan.peternakName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        penjualan.jenis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey,
                        ),
                      ),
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
                // Harga + Certificate Icon
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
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
                    const SizedBox(height: 8),
                    // Certificate icon
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.workspace_premium,
                        color: Colors.blue.shade700,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactInfo(IconData icon, String value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 14),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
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