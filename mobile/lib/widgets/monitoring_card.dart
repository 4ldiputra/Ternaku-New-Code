// lib/widgets/monitoring_card.dart
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../models/monitoring_model.dart';
import '../screens/detail_perkembangan_screen.dart';
import '../services/ternak_service.dart';
import '../services/session_service.dart';

class MonitoringCard extends StatelessWidget {
  final MonitoringModel monitoring;
  final VoidCallback? onStatusUpdated; // Callback untuk refresh data

  const MonitoringCard({
    Key? key,
    required this.monitoring,
    this.onStatusUpdated,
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

  // Check if has status monitoring (selain SEHAT/kosong)
  bool _hasStatusMonitoring(String kondisi) {
    if (kondisi.isEmpty || kondisi == '-') return false;

    final statusList = [
      'VAKSIN',
      'BUNTING',
      'MELAHIRKAN',
      'SAKIT',
      'BIRAHI',
      'JUAL'
    ];

    // Check if kondisi contains any of the status keywords
    final kondisiUpper = kondisi.toUpperCase();
    for (var status in statusList) {
      if (kondisiUpper.contains(status)) {
        return true;
      }
    }

    // Check if kondisi equals status exactly
    return statusList.contains(kondisiUpper);
  }

  // Extract status from kondisi (e.g., "Bunting - tess" -> "BUNTING")
  String _extractStatus(String kondisi) {
    final kondisiUpper = kondisi.toUpperCase();
    final statusList = [
      'VAKSIN',
      'BUNTING',
      'MELAHIRKAN',
      'SAKIT',
      'BIRAHI',
      'JUAL'
    ];

    for (var status in statusList) {
      if (kondisiUpper.contains(status)) {
        return status;
      }
    }

    return kondisi.toUpperCase();
  }

  // Get status monitoring color
  Color _getStatusMonitoringColor(String kondisi) {
    final status = _extractStatus(kondisi);
    switch (status) {
      case 'VAKSIN':
        return Colors.blue;
      case 'BUNTING':
        return Colors.purple;
      case 'MELAHIRKAN':
        return Colors.pink;
      case 'SAKIT':
        return Colors.red;
      case 'BIRAHI':
        return Colors.orange;
      case 'JUAL':
        return Colors.amber;
      default:
        return AppColors.grey;
    }
  }

  // Get status monitoring icon
  IconData _getStatusMonitoringIcon(String kondisi) {
    final status = _extractStatus(kondisi);
    switch (status) {
      case 'VAKSIN':
        return Icons.vaccines;
      case 'BUNTING':
        return Icons.pregnant_woman;
      case 'MELAHIRKAN':
        return Icons.child_care;
      case 'SAKIT':
        return Icons.local_hospital;
      case 'BIRAHI':
        return Icons.favorite;
      case 'JUAL':
        return Icons.sell;
      default:
        return Icons.info;
    }
  }

  // Get status monitoring text (extract from kondisi)
  String _getStatusMonitoringText(String kondisi) {
    final status = _extractStatus(kondisi);
    return status;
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _showBasicInfoDialog(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Emoji di kiri (diperbesar)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppColors.cardGradient2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _getAnimalEmoji(monitoring.jenis),
                    style: const TextStyle(fontSize: 32),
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
                        monitoring.peternakName ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Kode Ternak di bawah
                      Text(
                        monitoring.kodeTernak,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${monitoring.jenis} - ${monitoring.ras}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildCompactInfo(Icons.transgender, monitoring.jk),
                          const SizedBox(width: 12),
                          _buildCompactInfo(
                              Icons.cake, _calculateAge(monitoring.tglLahir)),
                          const SizedBox(width: 12),
                          _buildCompactInfo(
                              Icons.monitor_weight, '${monitoring.berat}kg'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Kolom kanan: Status + Status Monitoring + Buttons
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Status badge TERSEDIA/TERJUAL di atas
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: monitoring.status == 'TERSEDIA'
                            ? AppColors.success.withOpacity(0.1)
                            : AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        monitoring.status,
                        style: TextStyle(
                          color: monitoring.status == 'TERSEDIA'
                              ? AppColors.success
                              : AppColors.error,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Status Monitoring badge (Vaksin, Bunting, dll) - jika ada
                    if (_hasStatusMonitoring(monitoring.kondisi))
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusMonitoringColor(monitoring.kondisi)
                                .withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _getStatusMonitoringColor(monitoring.kondisi)
                                  .withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getStatusMonitoringIcon(monitoring.kondisi),
                                size: 10,
                                color:
                                    _getStatusMonitoringColor(monitoring.kondisi),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getStatusMonitoringText(monitoring.kondisi),
                                style: TextStyle(
                                  color: _getStatusMonitoringColor(
                                      monitoring.kondisi),
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    // Button Detail
                    Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailPerkembanganScreen(
                                monitoring: monitoring,
                                animalEmoji: _getAnimalEmoji(monitoring.jenis),
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Detail',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Button Update Status
                    Material(
                      color: Colors.green.shade600,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () {
                          _showUpdateStatusDialog(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.update,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Status',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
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

  void _showBasicInfoDialog(BuildContext context) {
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
                        gradient: AppColors.cardGradient2,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getAnimalEmoji(monitoring.jenis),
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            monitoring.kodeTernak,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            monitoring.jenis,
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
                _buildDetailRow('RFID', monitoring.rfid),
                _buildDetailRow('Ras', monitoring.ras),
                _buildDetailRow('Jenis Kelamin', monitoring.jk),
                _buildDetailRow('Tanggal Lahir', monitoring.tglLahir),
                _buildDetailRow('Umur', _calculateAge(monitoring.tglLahir)),
                _buildDetailRow('Berat', '${monitoring.berat} kg'),
                _buildDetailRow('Kondisi', monitoring.kondisi),
                _buildDetailRow('Status', monitoring.status),
                _buildDetailRow('Peternak', monitoring.peternakName ?? 'N/A'),
                _buildDetailRow(
                    'Tanggal Registrasi', monitoring.tglRegistrasi),
                _buildDetailRow('Perkembangan', monitoring.perkembangan),
                _buildDetailRow(
                    'Monitoring Date', _formatDate(monitoring.monitoringDate)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showUpdateStatusDialog(BuildContext context) {
    String? selectedStatus;
    final keteranganController = TextEditingController();
    final statusOptions = [
      'Melahirkan',
      'Bunting',
      'Sakit',
      'Vaksin',
      'Birahi',
      'Jual',
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.update,
                        color: Colors.green.shade600,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Update Status',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  monitoring.kodeTernak,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Divider(height: 24),
                const Text(
                  'Status',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.grey.withOpacity(0.3)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      hint: const Text('Pilih Status'),
                      value: selectedStatus,
                      items: statusOptions.map((String status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedStatus = newValue;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Keterangan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: keteranganController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Masukkan keterangan...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.grey.withOpacity(0.3),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.grey.withOpacity(0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.primary,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: selectedStatus == null
                        ? null
                        : () async {
                            // Get userId from SharedPreferences
                            final userId = await SessionService.getUserId();

                            // Call API to update status
                            final result = await TernakService.updateStatusTernak(
                              userId: userId,
                              ternakId: monitoring.ternakId,
                              status: selectedStatus!,
                              keterangan: keteranganController.text,
                            );

                            if (context.mounted) {
                              Navigator.pop(context);

                              // Show result message
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    result['message'] ??
                                        (result['success']
                                            ? 'Status berhasil diupdate!'
                                            : 'Gagal update status'),
                                  ),
                                  backgroundColor: result['success']
                                      ? Colors.green
                                      : Colors.red,
                                  duration: const Duration(seconds: 3),
                                ),
                              );

                              // Refresh data if success
                              if (result['success'] && onStatusUpdated != null) {
                                onStatusUpdated!(); // Trigger refresh
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      disabledBackgroundColor: AppColors.grey.withOpacity(0.3),
                    ),
                    child: const Text(
                      'Update Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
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

  String _calculateAge(String birthDateStr) {
    final now = DateTime.now();
    final birthDate = DateTime.parse(birthDateStr);
    final age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      return '${age - 1}th';
    }
    return '${age}th';
  }

  String _formatDate(String dateTimeStr) {
    final dt = DateTime.parse(dateTimeStr);
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}