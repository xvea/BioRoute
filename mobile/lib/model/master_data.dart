// Master data = daftar acuan yang dikelola admin di halaman Pengaturan (web W5).

/// Kategori residu, misalnya "Sisa sayur & buah".
/// Kategori tidak pernah dihapus, hanya dinonaktifkan, karena batch lama tetap merujuk id-nya.
class KategoriMaterial {
  const KategoriMaterial({
    required this.id,
    required this.nama,
    required this.contoh,
    this.kriteria = const [],
    this.aktif = true,
  });

  final String id;
  final String nama;
  final String contoh;
  final List<String> kriteria;
  final bool aktif;

  factory KategoriMaterial.fromJson(Map<String, dynamic> json) {
    return KategoriMaterial(
      id: (json['id'] as String?) ?? '',
      nama: (json['nama'] as String?) ?? '',
      contoh: (json['contoh'] as String?) ?? '',
      kriteria: (json['kriteria'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      aktif: (json['aktif'] as bool?) ?? true,
    );
  }
}

/// Jalur pemanfaatan residu: Kompos atau BSF / Maggot.
class JalurPemanfaatan {
  const JalurPemanfaatan({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.materialDiterima,
    this.aktif = true,
  });

  final String id;
  final String nama;
  final String deskripsi;
  final String materialDiterima;
  final bool aktif;

  factory JalurPemanfaatan.fromJson(Map<String, dynamic> json) {
    return JalurPemanfaatan(
      id: (json['id'] as String?) ?? '',
      nama: (json['nama'] as String?) ?? '',
      deskripsi: (json['deskripsi'] as String?) ?? '',
      materialDiterima: (json['materialDiterima'] as String?) ?? '',
      aktif: (json['aktif'] as bool?) ?? true,
    );
  }
}

/// Parameter yang diatur admin, misalnya batas selisih berat yang masih dianggap wajar.
class ParameterVerifikasi {
  const ParameterVerifikasi({required this.toleransiSelisihKg, required this.maksWaktuTinjauJam});

  final double toleransiSelisihKg;
  final int maksWaktuTinjauJam;

  factory ParameterVerifikasi.fromJson(Map<String, dynamic> json) {
    return ParameterVerifikasi(
      toleransiSelisihKg: (json['toleransiSelisihKg'] as num?)?.toDouble() ?? 2.5,
      maksWaktuTinjauJam: (json['maksWaktuTinjauJam'] as num?)?.toInt() ?? 12,
    );
  }
}
