class TernakModel {
  final int ternakId;
  final int investorId;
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
  final String? ternak1Name;
  final String? ternak2Name;
  final int umur;
  final int berat;

  TernakModel({
    required this.ternakId,
    required this.investorId,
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
    this.ternak1Name,
    this.ternak2Name,
    required this.umur,
    required this.berat,
  });

  factory TernakModel.fromJson(Map<String, dynamic> json) {
    return TernakModel(
      ternakId: json['ternakid'] ?? 0,
      investorId: json['investorid'] ?? 0,
      kodeTernak: json['kodeternak'] ?? '',
      rfid: json['rfid'] ?? '',
      peternakId: json['peternakid'] ?? 0,
      tglRegistrasi: json['tgl_registrasi'] ?? '',
      induk1: json['induk1'] ?? '',
      induk2: json['induk2'] ?? '',
      jenis: json['jenis'] ?? '',
      jk: json['jk'] ?? '',
      ras: json['ras'] ?? '',
      tglLahir: json['tgl_lahir'] ?? '',
      kondisi: json['kondisi'] ?? '',
      hargaAwal: json['harga_awal'] ?? 0,
      status: json['status'] ?? '',
      peternakName: json['peternak_name'] ?? '',
      ternak1Name: json['ternak1name'],
      ternak2Name: json['ternak2name'],
      umur: json['umur'] ?? 0,
      berat: json['berat'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ternakid': ternakId,
      'investorid': investorId,
      'kodeternak': kodeTernak,
      'rfid': rfid,
      'peternakid': peternakId,
      'tgl_registrasi': tglRegistrasi,
      'induk1': induk1,
      'induk2': induk2,
      'jenis': jenis,
      'jk': jk,
      'ras': ras,
      'tgl_lahir': tglLahir,
      'kondisi': kondisi,
      'harga_awal': hargaAwal,
      'status': status,
      'peternak_name': peternakName,
      'ternak1name': ternak1Name,
      'ternak2name': ternak2Name,
      'umur': umur,
      'berat': berat,
    };
  }
}