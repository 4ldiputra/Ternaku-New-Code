class PenjualanModel {
  final int ternakId;
  final String jk;
  final String peternakName;
  final String jenis;
  final int umur;
  final int berat;
  final int hargaJual;

  PenjualanModel({
    required this.ternakId,
    required this.jk,
    required this.peternakName,
    required this.jenis,
    required this.umur,
    required this.berat,
    required this.hargaJual,
  });

  factory PenjualanModel.fromJson(Map<String, dynamic> json) {
    return PenjualanModel(
      ternakId: json['ternakid'] ?? 0,
      jk: json['jk'] ?? '',
      peternakName: json['peternak_name'] ?? '',
      jenis: json['jenis'] ?? '',
      umur: json['umur'] ?? 0,
      berat: json['berat'] ?? 0,
      hargaJual: json['harga_jual'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ternakid': ternakId,
      'jk': jk,
      'peternak_name': peternakName,
      'jenis': jenis,
      'umur': umur,
      'berat': berat,
      'harga_jual': hargaJual,
    };
  }
}