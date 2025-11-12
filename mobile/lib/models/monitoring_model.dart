class MonitoringModel {
  final int ternakId;
  final int investorid;
  final String kodeTernak;
  final String rfid;
  final int peternakId;
  final String tglRegistrasi;
  final String induk1;
  final String induk2;
  final String jenis;
  final String jk;
  final String ras;
  final String tglLahir;
  final String kondisi;
  final int hargaAwal;
  final String status;
  final String peternakName;
  final String berat;
  final String perkembangan;
  final String monitoringDate;

  MonitoringModel({
    required this.ternakId,
    required this.investorid,
    required this.kodeTernak,
    required this.rfid,
    required this.peternakId,
    required this.tglRegistrasi,
    required this.induk1,
    required this.induk2,
    required this.jenis,
    required this.jk,
    required this.ras,
    required this.tglLahir,
    required this.kondisi,
    required this.hargaAwal,
    required this.status,
    required this.peternakName,
    required this.berat,
    required this.perkembangan,
    required this.monitoringDate,
  });

  factory MonitoringModel.fromJson(Map<String, dynamic> json) {
    return MonitoringModel(
      ternakId: json['ternakid'] as int,
      investorid: json['investorid'] as int,
      kodeTernak: json['kodeternak'] as String,
      rfid: json['rfid'] as String,
      peternakId: json['peternakid'] as int,
      tglRegistrasi: json['tgl_registrasi'] as String,
      induk1: json['induk1'] as String,
      induk2: json['induk2'] as String,
      jenis: json['jenis'] as String,
      jk: json['jk'] as String,
      ras: json['ras'] as String,
      tglLahir: json['tgl_lahir'] as String,
      kondisi: json['kondisi'] as String,
      hargaAwal: json['harga_awal'] as int,
      status: json['status'] as String,
      peternakName: json['peternak_name'] as String,
      berat: json['berat'] as String,
      perkembangan: json['perkembangan'] as String,
      monitoringDate: json['monitoring_date'] as String,
    );
  }
}