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
}

/// Parameter yang diatur admin, misalnya batas selisih berat yang masih dianggap wajar.
class ParameterVerifikasi {
  const ParameterVerifikasi({required this.toleransiSelisihKg, required this.maksWaktuTinjauJam});

  final double toleransiSelisihKg;
  final int maksWaktuTinjauJam;
}
