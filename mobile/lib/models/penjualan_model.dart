class PenjualanModel {
  final int ternakId;
  final String jk;
  final String peternakName;
  final String jenis;
  final int umur;
  final int berat;
  final int hargaJual;
  final String tglJual;  // ✅ TAMBAHKAN INI
  final String? imageUrl;

  PenjualanModel({
    required this.ternakId,
    required this.jk,
    required this.peternakName,
    required this.jenis,
    required this.umur,
    required this.berat,
    required this.hargaJual,
    required this.tglJual,  // ✅ TAMBAHKAN INI
    this.imageUrl,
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
      tglJual: json['tgl_jual'] ?? json['tanggal_jual'] ?? json['tgljual'] ?? '',
      imageUrl: json['image_url'],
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
       'tgl_jual': tglJual,  // ✅ TAMBAHKAN INI
      'image_url': imageUrl,
    };
  }
}