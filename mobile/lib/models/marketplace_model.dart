class MarketplaceModel {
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
  final String gambar;
  final String peternakName;
  final String phone1;
  final String hargaJual;
  final String berat;
  final String perkembangan;
  final String monitoringDate;

  MarketplaceModel({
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
    required this.gambar,
    required this.peternakName,
    required this.phone1,
    required this.hargaJual,
    required this.berat,
    required this.perkembangan,
    required this.monitoringDate,
  });

  factory MarketplaceModel.fromJson(Map<String, dynamic> json) {
    return MarketplaceModel(
      ternakId: json['ternakid'] is String
          ? int.tryParse(json['ternakid']) ?? 0
          : json['ternakid'] ?? 0,
      investorId: json['investorid'] is String
          ? int.tryParse(json['investorid']) ?? 0
          : json['investorid'] ?? 0,
      kodeTernak: json['kodeternak'] ?? '',
      rfid: json['rfid'] ?? '',
      peternakId: json['peternakid'] is String
          ? int.tryParse(json['peternakid']) ?? 0
          : json['peternakid'] ?? 0,
      tglRegistrasi: json['tgl_registrasi'] ?? '',
      induk1: json['induk1'] ?? '',
      induk2: json['induk2'] ?? '',
      jenis: json['jenis'] ?? '',
      jk: json['jk'] ?? '',
      ras: json['ras'] ?? '',
      tglLahir: json['tgl_lahir'] ?? '',
      kondisi: json['kondisi'] ?? '',
      hargaAwal: json['harga_awal'] is String
          ? int.tryParse(json['harga_awal']) ?? 0
          : json['harga_awal'] ?? 0,
      status: json['status'] ?? '',
      gambar: json['gambar'] ?? '',
      peternakName: json['peternak_name'] ?? '',
      phone1: json['phone1'] ?? '',
      hargaJual: json['harga_jual'] ?? '0',
      berat: json['berat'] ?? '0',
      perkembangan: json['perkembangan'] ?? '',
      monitoringDate: json['monitoring_date'] ?? '',
    );
  }
}