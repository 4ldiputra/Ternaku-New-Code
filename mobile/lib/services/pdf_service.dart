// lib/services/pdf_service.dart
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/penjualan_model.dart';

class PDFService {
  static Future<pw.Font> _loadFont() async {
    try {
      return await PdfGoogleFonts.notoSansRegular();
    } catch (e) {
      print('Font load error: $e');
      return await PdfGoogleFonts.notoSansRegular();
    }
  }

  static Future<Map<String, dynamic>> generateSertifikatPenjualan({
    required PenjualanModel penjualan,
    required List<Map<String, dynamic>> monitoringHistory,
    required String animalEmoji,
  }) async {
    try {
      print('🔄 Starting PDF generation...');
      print('   Monitoring history: ${monitoringHistory.length} records');
      
      if (monitoringHistory.isNotEmpty) {
        print('📋 First Record ALL Fields:');
        monitoringHistory[0].forEach((key, value) {
          print('   "$key": $value (${value.runtimeType})');
        });
      }
      
      final font = await _loadFont();
      final fontBold = await PdfGoogleFonts.notoSansBold();
      
      // ✅ Keep original order for limiting (newest 20)
      final limitedHistory = monitoringHistory.take(20).toList();
      print('   Using ${limitedHistory.length} records for PDF');
      
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          theme: pw.ThemeData.withFont(
            base: font,
            bold: fontBold,
          ),
          build: (context) => [
            _buildHeader(penjualan, animalEmoji),
            pw.SizedBox(height: 20),
            _buildInfoSection(penjualan),
            pw.SizedBox(height: 20),
            if (limitedHistory.isNotEmpty) ...[
              _buildChartSection(limitedHistory),
              pw.SizedBox(height: 20),
              _buildHistoryTable(limitedHistory),
              pw.SizedBox(height: 20),
            ],
            _buildFooter(),
          ],
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final sanitizedName = penjualan.peternakName.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');
      final fileName = 'Sertifikat_${sanitizedName}_$timestamp.pdf';
      final file = File('${directory.path}/$fileName');
      
      print('💾 Saving PDF to: ${file.path}');
      await file.writeAsBytes(await pdf.save());
      
      print('✅ PDF generated successfully!');
      
      return {
        'success': true,
        'message': 'PDF berhasil disimpan',
        'filePath': file.path,
      };
    } catch (e, stackTrace) {
      print('❌ PDF Generation Error: $e');
      print('Stack trace: $stackTrace');
      return {
        'success': false,
        'message': 'Error: $e',
        'filePath': null,
      };
    }
  }

  static pw.Widget _buildHeader(PenjualanModel penjualan, String emoji) {
    final animalText = _getAnimalText(emoji);
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(20),
      decoration: pw.BoxDecoration(
        color: PdfColors.orange,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'SERTIFIKAT PENJUALAN',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Ternak Berkualitas',
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.white,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  penjualan.peternakName,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                  ),
                ),
              ],
            ),
          ),
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: const pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Text(
              animalText,
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoSection(PenjualanModel penjualan) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'INFORMASI TERNAK',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Divider(thickness: 1),
          pw.SizedBox(height: 8),
          _buildInfoRow('Peternak', penjualan.peternakName),
          _buildInfoRow('Jenis', penjualan.jenis),
          _buildInfoRow('Jenis Kelamin', penjualan.jk),
          _buildInfoRow('Umur', '${penjualan.umur} tahun'),
          _buildInfoRow('Berat', '${penjualan.berat} kg'),
          if (penjualan.hargaJual > 0)
            _buildInfoRow('Harga Jual', 'Rp ${_formatNumber(penjualan.hargaJual)}'),
          _buildInfoRow('Tanggal Cetak', _formatDate(DateTime.now().toString())),
        ],
      ),
    );
  }

  static pw.Widget _buildChartSection(List<Map<String, dynamic>> history) {
    final dataPoints = <pw.LineChartValue>[];
    final labels = <String>[];
    
    // ✅ REVERSE: Show oldest first (left) to newest last (right)
    final reversedHistory = history.reversed.toList();
    final limitedForChart = reversedHistory.take(15).toList();

    for (int i = 0; i < limitedForChart.length; i++) {
      try {
        final beratValue = limitedForChart[i]['berat'];
        double berat = 0.0;
        
        if (beratValue is int) {
          berat = beratValue.toDouble();
        } else if (beratValue is double) {
          berat = beratValue;
        } else if (beratValue is String) {
          berat = double.tryParse(beratValue) ?? 0.0;
        }
        
        final tanggalRaw = limitedForChart[i]['monitoring_date']?.toString() ?? 
                           limitedForChart[i]['tanggal']?.toString() ?? 
                           limitedForChart[i]['created_at']?.toString() ?? 
                           limitedForChart[i]['date']?.toString() ?? '';
        
        String label;
        if (tanggalRaw.isNotEmpty && tanggalRaw != 'null') {
          label = _formatDateShort(tanggalRaw);
        } else {
          // Sequential label oldest to newest
          label = '#${i + 1}';
        }
        
        dataPoints.add(pw.LineChartValue(i.toDouble(), berat));
        labels.add(label);
      } catch (e) {
        print('Error processing chart data at index $i: $e');
        dataPoints.add(pw.LineChartValue(i.toDouble(), 0));
        labels.add('#${i + 1}');
      }
    }

    if (dataPoints.isEmpty) {
      return pw.Container(
        padding: const pw.EdgeInsets.all(16),
        child: pw.Text('Tidak ada data untuk grafik'),
      );
    }

    final maxWeight = _getMaxWeight(limitedForChart);

    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'GRAFIK PERKEMBANGAN BERAT',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '${limitedForChart.length} data monitoring (${limitedForChart.length > 0 ? 'terlama ke terbaru' : ''})',
            style: const pw.TextStyle(
              fontSize: 10,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 16),
          pw.SizedBox(
            height: 150,
            child: pw.Chart(
              left: pw.Container(
                alignment: pw.Alignment.topRight,
                margin: const pw.EdgeInsets.only(right: 5, top: 10),
                child: pw.Text(
                  'Berat (kg)',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
              grid: pw.CartesianGrid(
                xAxis: pw.FixedAxis.fromStrings(
                  labels,
                  textStyle: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
                yAxis: pw.FixedAxis(
                  [0, maxWeight / 2, maxWeight],
                  format: (value) => '${value.toInt()}',
                  textStyle: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
              datasets: [
                pw.LineDataSet(
                  drawSurface: true,
                  isCurved: true,
                  drawPoints: true,
                  color: PdfColors.orange,
                  data: dataPoints,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildHistoryTable(List<Map<String, dynamic>> history) {
    // ✅ REVERSE: Show oldest first (top) to newest last (bottom)
    final reversedHistory = history.reversed.toList();
    final limitedForTable = reversedHistory.take(15).toList();
    
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'RIWAYAT MONITORING',
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Menampilkan ${limitedForTable.length} dari ${history.length} data (terlama ke terbaru)',
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.orange,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellHeight: 25,
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.center,
              2: pw.Alignment.centerLeft,
              3: pw.Alignment.centerLeft,
            },
            headers: ['Tanggal', 'Berat (kg)', 'Kondisi', 'Perkembangan'],
            data: limitedForTable.asMap().entries.map((entry) {
              final index = entry.key;
              final record = entry.value;
              
              final tanggalRaw = record['monitoring_date']?.toString() ?? 
                                 record['tanggal']?.toString() ?? 
                                 record['created_at']?.toString() ?? 
                                 record['date']?.toString() ?? 
                                 record['updated_at']?.toString() ?? 
                                 record['tgl']?.toString() ?? 
                                 record['tgl_monitoring']?.toString() ?? '';
              
              String displayDate;
              if (tanggalRaw.isNotEmpty && tanggalRaw != 'null') {
                displayDate = _formatDate(tanggalRaw);
              } else {
                // Sequential dates from oldest to newest
                final daysAgo = limitedForTable.length - index - 1;
                final fallbackDate = DateTime.now().subtract(Duration(days: daysAgo));
                displayDate = '${fallbackDate.day}/${fallbackDate.month}/${fallbackDate.year}';
              }
              
              return [
                displayDate,
                record['berat']?.toString() ?? '0',
                record['kondisi']?.toString() ?? 'BAIK',
                record['perkembangan']?.toString() ?? 'Normal',
              ];
            }).toList(),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: const pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            'Sertifikat ini menyatakan bahwa hewan ternak tersebut telah melalui proses monitoring yang baik.',
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColors.grey700,
            ),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'Dicetak pada: ${_formatDate(DateTime.now().toString())}',
            style: const pw.TextStyle(
              fontSize: 8,
              color: PdfColors.grey600,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              label,
              style: const pw.TextStyle(
                fontSize: 10,
                color: PdfColors.grey700,
              ),
            ),
          ),
          pw.Text(
            ': ',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _getAnimalText(String emoji) {
    switch (emoji) {
      case '🐄':
        return 'SAPI';
      case '🐐':
        return 'KAMBING';
      case '🐑':
        return 'DOMBA';
      case '🐓':
        return 'AYAM';
      case '🦆':
        return 'BEBEK';
      default:
        return 'TERNAK';
    }
  }

  static double _getMaxWeight(List<Map<String, dynamic>> history) {
    if (history.isEmpty) return 100;
    
    double max = 0;
    for (var record in history) {
      try {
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
      } catch (e) {
        print('Error getting max weight: $e');
      }
    }
    
    return max > 0 ? max * 1.2 : 100;
  }

  static String _formatDate(String dateStr) {
    if (dateStr.isEmpty || dateStr == 'null') return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  static String _formatDateShort(String dateStr) {
    if (dateStr.isEmpty || dateStr == 'null') return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}';
    } catch (e) {
      return '';
    }
  }

  static String _formatNumber(int number) {
    return number.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  static Future<void> openPDF(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await Printing.layoutPdf(
          onLayout: (format) async => await file.readAsBytes(),
        );
      }
    } catch (e) {
      print('Error opening PDF: $e');
    }
  }
}