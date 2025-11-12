// lib/screens/detail_perkembangan_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/app_colors.dart';
import '../models/monitoring_model.dart';
import '../services/ternak_service.dart';

class DetailPerkembanganScreen extends StatefulWidget {
  final MonitoringModel monitoring;
  final String animalEmoji;

  const DetailPerkembanganScreen({
    Key? key,
    required this.monitoring,
    required this.animalEmoji,
  }) : super(key: key);

  @override
  State<DetailPerkembanganScreen> createState() =>
      _DetailPerkembanganScreenState();
}

class _DetailPerkembanganScreenState extends State<DetailPerkembanganScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  List<dynamic> _detailData = [];
  String _errorMessage = '';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Add listener to rebuild UI when tab changes
    _tabController.addListener(() {
      setState(() {});
    });
    _loadDetailPerkembangan();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadDetailPerkembangan() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // ✅ Use ternakId (not peternakId!)
      print(
          '🔄 Loading detail perkembangan for TernakID: ${widget.monitoring.ternakId}');

      final result =
          await TernakService.getDetailPerkembangan(widget.monitoring.ternakId);

      print('📥 Result received - Success: ${result['success']}');
      print('📊 Data: ${result['data']}');

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (result['success']) {
            _detailData = result['data'] ?? [];

            print('✅ Detail data loaded: ${_detailData.length} records');

            if (_detailData.isEmpty) {
              _errorMessage = 'Belum ada data perkembangan untuk ternak ini';
              print('⚠️ Data is empty');
            }
          } else {
            _errorMessage = result['message'] ?? 'Gagal memuat data';
            print('❌ Load failed: $_errorMessage');
          }
        });
      }
    } on FormatException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Response API tidak valid. Mohon hubungi administrator.';
        });
      }
      print('❌ Format Error: $e');
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal memuat data. Coba lagi.';
        });
      }
      print('❌ General Error: $e');
    }
  }

  // Hitung umur dari tanggal lahir ke tanggal monitoring
  String _calculateAgeFromBirthDate(
      String birthDateStr, String monitoringDateStr) {
    if (birthDateStr.isEmpty ||
        birthDateStr == '-' ||
        monitoringDateStr.isEmpty ||
        monitoringDateStr == '-') {
      return '-';
    }

    try {
      final birthDate = DateTime.parse(birthDateStr);
      final monitoringDate = DateTime.parse(monitoringDateStr);

      // Hitung selisih
      int years = monitoringDate.year - birthDate.year;
      int months = monitoringDate.month - birthDate.month;
      int days = monitoringDate.day - birthDate.day;

      // Adjust jika hari negatif
      if (days < 0) {
        months--;
        final previousMonth =
            DateTime(monitoringDate.year, monitoringDate.month, 0);
        days += previousMonth.day;
      }

      // Adjust jika bulan negatif
      if (months < 0) {
        years--;
        months += 12;
      }

      // Format output
      List<String> parts = [];
      if (years > 0) parts.add('${years}th');
      if (months > 0) parts.add('${months}bln');
      if (days > 0 || parts.isEmpty) parts.add('${days}hr');

      return parts.join(', ');
    } catch (e) {
      return '-';
    }
  }

  String _calculateAgeFromDateString(String dateString) {
    if (dateString.isEmpty || dateString == '-') return '-';

    try {
      final now = DateTime.now();
      final date = DateTime.parse(dateString);
      final age = now.year - date.year;
      if (now.month < date.month ||
          (now.month == date.month && now.day < date.day)) {
        return '${age - 1}th';
      }
      return '${age}th';
    } catch (e) {
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail Perkembangan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              widget.monitoring.kodeTernak,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: SpinKitThreeBounce(
                color: AppColors.primary,
                size: 30,
              ),
            )
          : _errorMessage.isNotEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadDetailPerkembangan,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : _detailData.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.event_note_outlined,
                              size: 64,
                              color: AppColors.grey,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Belum ada data perkembangan',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Data perkembangan untuk ${widget.monitoring.kodeTernak} belum tersedia.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.grey,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _loadDetailPerkembangan,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Muat Ulang'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    if (_tabController.index != 0) {
                                      _tabController.animateTo(0);
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 300),
                                    curve: Curves.easeOut,
                                    decoration: BoxDecoration(
                                      color: _tabController.index == 0
                                          ? AppColors.primary
                                          : AppColors.grey.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: _tabController.index == 0
                                            ? AppColors.primary
                                            : AppColors.grey.withOpacity(0.2),
                                      ),
                                      boxShadow: _tabController.index == 0
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withOpacity(0.3),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.show_chart,
                                          color: _tabController.index == 0
                                              ? Colors.white
                                              : AppColors.grey,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Grafik',
                                          style: TextStyle(
                                            color: _tabController.index == 0
                                                ? Colors.white
                                                : AppColors.grey,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    if (_tabController.index != 1) {
                                      _tabController.animateTo(1);
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 300),
                                    curve: Curves.easeOut,
                                    decoration: BoxDecoration(
                                      color: _tabController.index == 1
                                          ? AppColors.primary
                                          : AppColors.grey.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: _tabController.index == 1
                                            ? AppColors.primary
                                            : AppColors.grey.withOpacity(0.2),
                                      ),
                                      boxShadow: _tabController.index == 1
                                          ? [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withOpacity(0.3),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ]
                                          : null,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.list,
                                          color: _tabController.index == 1
                                              ? Colors.white
                                              : AppColors.grey,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'List',
                                          style: TextStyle(
                                            color: _tabController.index == 1
                                                ? Colors.white
                                                : AppColors.grey,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildGraphView(),
                              _buildListView(),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildGraphView() {
    final sortedData = List<dynamic>.from(_detailData);

    // Format standar: X=index (#), Y=berat (kg)
    List<FlSpot> beratSpots = [];
    for (int i = 0; i < sortedData.length; i++) {
      final berat =
          double.tryParse(sortedData[i]['berat']?.toString() ?? '0') ?? 0;
      beratSpots.add(FlSpot(i.toDouble(), berat));
    }

    if (beratSpots.isEmpty) {
      return const Center(child: Text('Tidak ada data'));
    }

    double minY = beratSpots.map((e) => e.y).reduce((a, b) => a < b ? a : b);
    double maxY = beratSpots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
    double padding = (maxY - minY) * 0.15;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Berat Awal',
                  '${beratSpots.first.y} kg',
                  Icons.start,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Berat Akhir',
                  '${beratSpots.last.y} kg',
                  Icons.flag,
                  AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Perubahan',
                  '${(beratSpots.last.y - beratSpots.first.y).toStringAsFixed(2)} kg',
                  Icons.trending_up,
                  beratSpots.last.y >= beratSpots.first.y
                      ? AppColors.success
                      : AppColors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Total Data',
                  '${sortedData.length}',
                  Icons.data_usage,
                  AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Grafik Perkembangan Berat',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 300,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.grey.withOpacity(0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.grey.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: LineChart(
              LineChartData(
                minY: minY - padding,
                maxY: maxY + padding,
                lineBarsData: [
                  LineChartBarData(
                    spots: beratSpots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 4,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: Colors.white,
                          strokeWidth: 3,
                          strokeColor: AppColors.primary,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.15),
                    ),
                  ),
                ],
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toStringAsFixed(0)}kg',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      interval: sortedData.length > 10 ? 2 : 1,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index >= 0 && index < sortedData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              '#${index + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.grey,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: (maxY - minY) / 5,
                  verticalInterval: sortedData.length > 10 ? 2 : 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.grey.withOpacity(0.1),
                      strokeWidth: 1,
                    );
                  },
                  getDrawingVerticalLine: (value) {
                    return FlLine(
                      color: AppColors.grey.withOpacity(0.1),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: AppColors.grey.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) => AppColors.primary,
                    tooltipRoundedRadius: 8,
                    tooltipPadding: const EdgeInsets.all(10),
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final index = spot.x.toInt();
                        final detail = sortedData[index];
                        final tanggal = detail['tanggal']?.toString() ??
                            detail['monitoring_date']?.toString() ??
                            '-';
                        final formattedDate = _formatTanggal(tanggal);
                        return LineTooltipItem(
                          '#${index + 1}\n${spot.y.toStringAsFixed(1)} kg\n$formattedDate',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper function to get nice interval for axis
  double _getNiceInterval(double range) {
    if (range <= 0) return 10;

    double rawInterval = range / 5; // Target ~5 labels
    double magnitude = pow(10, (log(rawInterval) / ln10).floor()).toDouble();
    double normalized = rawInterval / magnitude;

    double niceNormalized;
    if (normalized < 1.5) {
      niceNormalized = 1;
    } else if (normalized < 3) {
      niceNormalized = 2;
    } else if (normalized < 7) {
      niceNormalized = 5;
    } else {
      niceNormalized = 10;
    }

    return niceNormalized * magnitude;
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _detailData.length,
      itemBuilder: (context, index) {
        final detail = _detailData[index];
        return _buildPerkembanganItem(detail, index);
      },
    );
  }

  Widget _buildPerkembanganItem(Map<String, dynamic> detail, int index) {
    final perkembangan = detail['perkembangan']?.toString() ?? '-';
    // Gunakan monitoring_date jika tanggal tidak ada
    final tanggal =
        detail['tanggal']?.toString() ?? detail['monitoring_date']?.toString() ?? '-';
    final berat = detail['berat']?.toString() ?? '-';
    // Handle kondisi yang kosong
    final kondisiRaw = detail['kondisi']?.toString() ?? '';
    final kondisi = kondisiRaw.trim().isEmpty ? 'Tidak ada data' : kondisiRaw;
    final tglLahir = detail['tgl_lahir']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.grey.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getPerkembanganColor(perkembangan).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPerkembanganIcon(perkembangan),
                      size: 16,
                      color: _getPerkembanganColor(perkembangan),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      perkembangan,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getPerkembanganColor(perkembangan),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '#${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
          const Divider(height: 20, thickness: 1, color: AppColors.grey),
          const SizedBox(height: 8),
          _buildDetailItemRow(
              Icons.calendar_today, 'Tanggal', _formatTanggal(tanggal)),
          const SizedBox(height: 8),
          _buildDetailItemRow(Icons.monitor_weight, 'Berat', '$berat kg'),
          const SizedBox(height: 8),
          _buildDetailItemRow(
              Icons.cake, 'Umur', _calculateAgeFromBirthDate(tglLahir, tanggal)),
          const SizedBox(height: 8),
          _buildDetailItemRow(Icons.health_and_safety, 'Kondisi', kondisi),
        ],
      ),
    );
  }

  String _formatTanggal(String dateStr) {
    if (dateStr == '-' || dateStr.isEmpty) return '-';

    try {
      final date = DateTime.parse(dateStr);
      // Format: 31 Okt 2025, 16:01
      final months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agt',
        'Sep',
        'Okt',
        'Nov',
        'Des'
      ];
      return '${date.day} ${months[date.month]} ${date.year}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildDetailItemRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.primary,
        ),
        const SizedBox(width: 8),
        Text(
          '$label:',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Color _getPerkembanganColor(String perkembangan) {
    switch (perkembangan.toUpperCase()) {
      case 'BAIK':
      case 'NAIK':
        return AppColors.success;
      case 'NORMAL':
        return Colors.blue;
      case 'TURUN':
        return AppColors.error;
      default:
        return AppColors.grey;
    }
  }

  IconData _getPerkembanganIcon(String perkembangan) {
    switch (perkembangan.toUpperCase()) {
      case 'BAIK':
      case 'NAIK':
        return Icons.trending_up;
      case 'NORMAL':
        return Icons.trending_flat;
      case 'TURUN':
        return Icons.trending_down;
      default:
        return Icons.help_outline;
    }
  }
}