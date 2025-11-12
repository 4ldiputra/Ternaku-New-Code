class LaporanModel {
  final int jumlahTernak;
  final int tersedia;
  final int terjual;
  final int modalAwal;
  final int laba;
  final String? kelompokName; // ✅ TAMBAH INI

  LaporanModel({
    required this.jumlahTernak,
    required this.tersedia,
    required this.terjual,
    required this.modalAwal,
    required this.laba,
    this.kelompokName, // ✅ TAMBAH INI
  });

  factory LaporanModel.fromJson(Map<String, dynamic> json) {
    return LaporanModel(
      jumlahTernak: json['jumlah_ternak'] ?? 0,
      tersedia: json['tersedia'] ?? 0,
      terjual: json['terjual'] ?? 0,
      modalAwal: json['modal_awal'] ?? 0,
      laba: json['laba'] ?? 0,
      kelompokName: json['kelompok_name'], // ✅ TAMBAH INI
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jumlah_ternak': jumlahTernak,
      'tersedia': tersedia,
      'terjual': terjual,
      'modal_awal': modalAwal,
      'laba': laba,
      'kelompok_name': kelompokName, // ✅ TAMBAH INI
    };
  }
}