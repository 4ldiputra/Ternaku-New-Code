import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_colors.dart';
import '../models/ternak_model.dart';
import '../services/ternak_service.dart'; 

class TernakDetailScreen extends StatefulWidget {
  final TernakModel ternak;

  const TernakDetailScreen({Key? key, required this.ternak}) : super(key: key);

  @override
  State<TernakDetailScreen> createState() => _TernakDetailScreenState();
}

class _TernakDetailScreenState extends State<TernakDetailScreen> {
  
  Map<String, dynamic>? _lastMonitoringData;
  bool _isLoadingMonitoring = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadLastMonitoringData();
  }

  Future<void> _loadLastMonitoringData() async {
    setState(() {
      _isLoadingMonitoring = true;
      _errorMessage = '';
    });
    
    try {
        final int ternakId = widget.ternak.ternakId;
        final result = await TernakService.getDetailPerkembangan(ternakId); 

        if (mounted) {
            setState(() {
                if (result['success'] == true && result['data'] != null) {
                    final List<dynamic> dataList = result['data'] as List<dynamic>;
                    
                    if (dataList.isNotEmpty) {
                        _lastMonitoringData = dataList.last as Map<String, dynamic>; 
                    } else {
                        _errorMessage = 'Tidak ada data monitoring perkembangan.';
                    }
                } else {
                    _errorMessage = result['message'] ?? 'Gagal memuat data monitoring.';
                }
                _isLoadingMonitoring = false;
            });
        }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Terjadi kesalahan saat memuat data: $e';
          _isLoadingMonitoring = false;
        });
      }
    }
  }

  String _calculateAge(String birthDateStr, String currentDateStr) {
    if (birthDateStr.isEmpty || currentDateStr.isEmpty || birthDateStr == '-') return '-';
    try {
      final birthDate = DateTime.parse(birthDateStr.split(' ')[0]);
      final currentDate = DateTime.parse(currentDateStr.split(' ')[0]);
      
      int years = currentDate.year - birthDate.year;
      int months = currentDate.month - birthDate.month;
      int days = currentDate.day - birthDate.day;

      if (days < 0) {
        months--;
        days += DateTime(currentDate.year, currentDate.month, 0).day;
      }
      if (months < 0) {
        years--;
        months += 12;
      }

      List<String> parts = [];
      if (years > 0) parts.add('${years}th');
      if (months > 0) parts.add('${months}bln');
      if (days > 0 || parts.isEmpty) parts.add('${days}hr');

      return parts.join(', ');
    } catch (e) {
      return '-';
    }
  }

  Color _getPerkembanganColor(String perkembangan) {
    switch (perkembangan.toUpperCase()) {
      case 'NAIK':
      case 'BAIK':
        return AppColors.success;
      case 'TURUN':
        return AppColors.error;
      case 'NORMAL':
        return Colors.blue;
      default:
        return AppColors.grey;
    }
  }

  String _getAnimalEmoji(String jenis) {
    switch (jenis.toUpperCase()) {
      case 'KAMBING': return '🐐';
      case 'SAPI': return '🐄';
      case 'DOMBA': return '🐑';
      default: return '🐾';
    }
  }

  @override
  Widget build(BuildContext context) {
    final staticTernak = widget.ternak;
    final lastData = _lastMonitoringData;
    
  
    final berat = lastData?['berat']?.toString() ?? staticTernak.berat.toString();
    final kondisi = lastData?['kondisi']?.toString().trim() ?? staticTernak.kondisi.toString().trim();
    final perkembangan = lastData?['perkembangan']?.toString() ?? '-';
    final statusMonitoring = lastData?['status']?.toString() ?? staticTernak.status.toString();
    final monitoringDate = lastData?['monitoring_date']?.toString() ?? staticTernak.tglRegistrasi.toString(); 
    
    final tglLahir = lastData?['tgl_lahir']?.toString() ?? staticTernak.tglLahir.toString();
    final umur = _calculateAge(tglLahir, monitoringDate);
    final isAvailable = statusMonitoring == 'TERSEDIA';

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(staticTernak.kodeTernak.toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(staticTernak.jenis.toString(), style: const TextStyle(fontSize: 14, color: AppColors.grey)),
          ],
        ),
        backgroundColor: AppColors.surfaceColor,
        elevation: 0,
      ),
      body: _isLoadingMonitoring
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderCard(
                        staticTernak.kodeTernak.toString(),
                        staticTernak.jenis.toString(),
                        _getAnimalEmoji(staticTernak.jenis.toString()),
                        isAvailable,
                        statusMonitoring,
                      ),
                      const SizedBox(height: 24),

                      const Text('Monitoring Terakhir', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      // Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: AppColors.grey.withOpacity(0.1), blurRadius: 4)],
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              'Berat', 
                              berat, 
                              Icons.monitor_weight, 
                              _getPerkembanganColor(perkembangan),
                              perkembangan
                            ),
                            _buildInfoRow('Kondisi', kondisi.isEmpty ? 'Baik' : kondisi, Icons.health_and_safety, AppColors.black),
                            _buildInfoRow('Umur', umur, Icons.cake, AppColors.black),
                            _buildInfoRow('Monitoring Date', monitoringDate, Icons.calendar_month, AppColors.black),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      const Text('Data Statis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: AppColors.grey.withOpacity(0.1), blurRadius: 4)],
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow('RFID', staticTernak.rfid.toString(), Icons.credit_card, AppColors.black),
                            _buildInfoRow('Ras', staticTernak.ras.toString(), Icons.info_outline, AppColors.black),
                            _buildInfoRow('Jenis Kelamin', staticTernak.jk.toString(), Icons.transgender, AppColors.black),
                            _buildInfoRow('Tanggal Lahir', tglLahir.split(' ')[0], Icons.date_range, AppColors.black),
                            _buildInfoRow('Peternak', staticTernak.peternakName.toString(), Icons.person, AppColors.black),
                            _buildInfoRow('Tgl Registrasi', staticTernak.tglRegistrasi.split(' ')[0], Icons.app_registration, AppColors.black),
                          ],
                        ),
                      ),
                      const SizedBox(height: 50),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard(String kodeTernak, String jenis, String emoji, bool isAvailable, String status) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAvailable ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isAvailable ? AppColors.success : AppColors.error),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 36)),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kodeTernak, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.black)),
              Text(jenis, style: const TextStyle(fontSize: 16, color: AppColors.grey)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isAvailable ? AppColors.success : AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value, IconData icon, Color color, [String? badgeText]) {
    
    String formattedValue = value;
    
    
    if (label == 'Berat') {
        formattedValue = '${value.replaceAll(RegExp(r'\.0+$'), '')} kg';
    }
    else if (label.contains('Tanggal') || label.contains('Date')) {
        try {
            if (value != '-' && value.isNotEmpty) {
                final String datePart = value.split(' ')[0];
                final DateTime dateTime = DateTime.parse(datePart);
                formattedValue = DateFormat('dd MMMM yyyy').format(dateTime);
            }
        } catch (_) {
        }
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Text('$label:', style: const TextStyle(fontSize: 14, color: AppColors.grey)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              formattedValue, 
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black),
            ),
          ),
          if (badgeText != null && badgeText.isNotEmpty && badgeText != '-')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getPerkembanganColor(badgeText).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _getPerkembanganColor(badgeText), width: 0.5)
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: _getPerkembanganColor(badgeText),
                ),
              ),
            ),
        ],
      ),
    );
  }
}