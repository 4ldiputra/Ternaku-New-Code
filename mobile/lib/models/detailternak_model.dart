class TernakDetailData {
  final String kodeTernak;
  final String jenis;
  final String rfid;
  final String ras;
  final String jk;
  final String tglLahir;
  final String peternakName;
  final String tglRegistrasi;
  
  // Data Monitoring Terakhir (dari JSON)
  final String berat;
  final String perkembangan;
  final String kondisi;
  final String statusMonitoring;
  final String monitoringDate;

  TernakDetailData({
    required this.kodeTernak,
    required this.jenis,
    required this.rfid,
    required this.ras,
    required this.jk,
    required this.tglLahir,
    required this.peternakName,
    required this.tglRegistrasi,
    required this.berat,
    required this.perkembangan,
    required this.kondisi,
    required this.statusMonitoring,
    required this.monitoringDate,
  });
}