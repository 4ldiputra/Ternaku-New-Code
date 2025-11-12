// lib/widgets/ternak_card.dart
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/ternak_model.dart';

class TernakCard extends StatelessWidget {
  final TernakModel ternak;

  const TernakCard({
    Key? key,
    required this.ternak,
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
        color: AppColors.surfaceColor,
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
            // Emoji di kiri (diperbesar)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: AppColors.cardGradient1,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _getAnimalEmoji(ternak.jenis),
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
                    ternak.peternakName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Kode Ternak di bawah
                  Text(
                    ternak.kodeTernak,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500, // Sedikit lebih tebal
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${ternak.jenis} - ${ternak.ras}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildCompactInfo(Icons.transgender, ternak.jk),
                      const SizedBox(width: 12),
                      _buildCompactInfo(Icons.cake, '${ternak.umur}th'),
                      const SizedBox(width: 12),
                      _buildCompactInfo(
                          Icons.monitor_weight, '${ternak.berat}kg'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Status badge di kanan
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: ternak.status == 'TERSEDIA'
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                ternak.status,
                style: TextStyle(
                  color: ternak.status == 'TERSEDIA'
                      ? AppColors.success
                      : AppColors.error,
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
}