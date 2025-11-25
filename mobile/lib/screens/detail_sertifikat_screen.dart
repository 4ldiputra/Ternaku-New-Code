// lib/screens/detail_sertifikat_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/app_colors.dart';
import '../models/penjualan_model.dart';
import '../services/data_service.dart';
import '../services/pdf_service.dart';
import '../services/ternak_service.dart';

class DetailSertifikatScreen extends StatefulWidget {
  final PenjualanModel penjualan;
  final String animalEmoji;

  const DetailSertifikatScreen({
    Key? key,
    required this.penjualan,
    required this.animalEmoji,
  }) : super(key: key);

  @override
  State<DetailSertifikatScreen> createState() => _DetailSertifikatScreenState();
}

class _DetailSertifikatScreenState extends State<DetailSertifikatScreen> {
  List<Map<String, dynamic>> _monitoringHistory = [];
  bool _isLoading = true;
  bool _isGeneratingPDF = false;

  @override
  void initState() {
    super.initState();
    _loadMonitoringHistory();
  }

  Future<void> _loadMonitoringHistory() async {
    setState(() => _isLoading = true);

    try {
      print('🔍 Loading monitoring for ternakId: ${widget.penjualan.ternakId}');
      final result = await TernakService.getDetailPerkembangan(widget.penjualan.ternakId);

      print('📦 API Response:');
      print('   Success: ${result['success']}');
      print('   Data Count: ${result['data']?.length ?? 0}');
      
      if (result['data'] != null && result['data'].isNotEmpty) {
        print('📋 Sample Record:');
        print(result['data'][0]);
      }

      if (mounted) {
        setState(() {
          if (result['success']) {
            _monitoringHistory = List<Map<String, dynamic>>.from(result['data'] ?? []);
            print('✅ Loaded ${_monitoringHistory.length} monitoring records');
          } else {
            print('❌ Failed: ${result['message']}');
          }
          _isLoading = false;
        });
      }
    } catch (e, stackTrace) {
      print('❌ Error loading monitoring: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading data: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _generatePDF() async {
    setState(() => _isGeneratingPDF = true);

    try {
      print('📄 Starting PDF generation...');
      final result = await PDFService.generateSertifikatPenjualan(
        penjualan: widget.penjualan,
        monitoringHistory: _monitoringHistory,
        animalEmoji: widget.animalEmoji,
      );

      if (mounted) {
        setState(() => _isGeneratingPDF = false);

        if (result['success']) {
          print('✅ PDF generated: ${result['filePath']}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Sertifikat berhasil disimpan!'),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Buka',
                textColor: Colors.white,
                onPressed: () {
                  PDFService.openPDF(result['filePath']);
                },
              ),
            ),
          );
        } else {
          print('❌ PDF failed: ${result['message']}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal generate PDF'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      print('❌ PDF generation error: $e');
      print('Stack trace: $stackTrace');
      if (mounted) {
        setState(() => _isGeneratingPDF = false);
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
          'Sertifikat Penjualan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          if (!_isLoading && !_isGeneratingPDF)
            IconButton(
              onPressed: _generatePDF,
              icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
              tooltip: 'Cetak PDF',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: SpinKitThreeBounce(
                color: AppColors.primary,
                size: 40,
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadMonitoringHistory,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 16),
                    _buildInfoSection(),
                    const SizedBox(height: 16),
                    if (_monitoringHistory.isNotEmpty) ...[
                      _buildChartSection(),
                      const SizedBox(height: 16),
                      _buildHistorySection(),
                      const SizedBox(height: 16),
                    ] else
                      _buildNoDataSection(),
                    _buildGeneratePDFButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.animalEmoji,
              style: const TextStyle(fontSize: 48),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SERTIFIKAT PENJUALAN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.penjualan.peternakName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.penjualan.jenis} • ${widget.penjualan.jk}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi Ternak',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const Divider(height: 24),
          _buildInfoRow('Jenis', widget.penjualan.jenis),
          _buildInfoRow('Jenis Kelamin', widget.penjualan.jk),
          _buildInfoRow('Umur', '${widget.penjualan.umur} tahun'),
          _buildInfoRow('Berat', '${widget.penjualan.berat} kg'),
          _buildInfoRow('Harga Jual', 'Rp ${_formatNumber(widget.penjualan.hargaJual)}'),
          _buildInfoRow('Tanggal Jual', widget.penjualan.tglJual.isNotEmpty ? widget.penjualan.tglJual : 'N/A'),  // ✅ Use tglJual
          _buildInfoRow('Peternak', widget.penjualan.peternakName),
          _buildInfoRow('Data Monitoring', '${_monitoringHistory.length} records'),
        ],
      ),
    );
  }

  Widget _buildChartSection() {
    final chartData = _prepareChartData();

    if (chartData.isEmpty) {
      return _buildNoDataSection();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Grafik Perkembangan Berat',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${chartData.length} data monitoring',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.grey,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _getMaxWeight() / 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.grey.withOpacity(0.2),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}kg',
                          style: TextStyle(
                            color: AppColors.grey,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: chartData.length > 10 ? 2 : 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < chartData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              chartData[index]['label'],
                              style: TextStyle(
                                color: AppColors.grey,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.grey.withOpacity(0.3),
                      width: 1,
                    ),
                    left: BorderSide(
                      color: AppColors.grey.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                ),
                minX: 0,
                maxX: (chartData.length - 1).toDouble(),
                minY: 0,
                maxY: _getMaxWeight() * 1.2,
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData.map((data) => data['spot'] as FlSpot).toList(),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.primary,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Riwayat Monitoring',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 16),
          ..._monitoringHistory.map((record) => _buildHistoryItem(record)),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> record) {
    // ✅ PRIORITY: monitoring_date (from MonitoringModel)
    final tanggal = record['monitoring_date']?.toString() ?? 
                    record['tanggal']?.toString() ?? 
                    record['created_at']?.toString() ?? 
                    record['tgl_monitoring']?.toString() ?? 
                    record['date']?.toString() ?? '';
    
    final kondisi = record['kondisi']?.toString() ?? 
                    record['status']?.toString() ?? 
                    record['condition']?.toString() ?? 
                    'Baik';
    
    final beratValue = record['berat'];
    String beratText = '0';
    if (beratValue != null) {
      if (beratValue is int) {
        beratText = beratValue.toString();
      } else if (beratValue is double) {
        beratText = beratValue.toStringAsFixed(1);
      } else if (beratValue is String) {
        beratText = beratValue;
      }
    }
    
    final displayDate = tanggal.isNotEmpty ? _formatDate(tanggal) : 'Tanggal tidak tersedia';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightGrey.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.calendar_today,
              color: AppColors.primary,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayDate,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Berat: $beratText kg • $kondisi',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataSection() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.event_note_outlined,
              size: 64,
              color: AppColors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada data monitoring',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGeneratePDFButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isGeneratingPDF ? null : _generatePDF,
        icon: _isGeneratingPDF
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.picture_as_pdf),
        label: Text(
          _isGeneratingPDF ? 'Generating PDF...' : 'Cetak Sertifikat PDF',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.shade700,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.grey,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _prepareChartData() {
    List<Map<String, dynamic>> data = [];
    
    for (int i = 0; i < _monitoringHistory.length; i++) {
      final record = _monitoringHistory[i];
      
      final beratValue = record['berat'];
      double berat = 0.0;
      if (beratValue is int) {
        berat = beratValue.toDouble();
      } else if (beratValue is double) {
        berat = beratValue;
      } else if (beratValue is String) {
        berat = double.tryParse(beratValue) ?? 0.0;
      }
      
      // ✅ PRIORITY: monitoring_date
      final tanggal = record['monitoring_date']?.toString() ?? 
                      record['tanggal']?.toString() ?? 
                      record['created_at']?.toString() ?? 
                      record['date']?.toString() ?? '';
      
      data.add({
        'spot': FlSpot(i.toDouble(), berat),
        'label': _formatDateShort(tanggal),
        'berat': berat,
        'tanggal': tanggal,
      });
    }
    
    return data;
  }

  double _getMaxWeight() {
    if (_monitoringHistory.isEmpty) return 100;
    
    double max = 0;
    for (var record in _monitoringHistory) {
      final beratValue = record['berat'];
      double berat = 0.0;
      if (beratValue is int) {
        berat = beratValue.toDouble();
      } else if (beratValue is double) {
        berat = beratValue;
      } else if (beratValue is String) {
        berat = double.tryParse(beratValue) ?? 0.0;
      }
      if (berat > max) max = berat;
    }
    
    return max > 0 ? max : 100;
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  String _formatDateShort(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}';
    } catch (e) {
      return '';
    }
  }

  String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}