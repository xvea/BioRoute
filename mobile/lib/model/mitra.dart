import 'status.dart';

/// Akun mitra: Mitra Sumber (penghasil residu) atau Mitra Pengolah (kompos / BSF).
class Mitra {
  const Mitra({
    required this.id,
    required this.nama,
    required this.peran,
    required this.penanggungJawab,
    required this.telepon,
    required this.email,
    required this.alamat,
    required this.kecamatan,
    required this.statusVerifikasi,
    required this.diajukanPada,
    this.kategoriIds = const [],
    this.estimasiKgPerHari,
    this.jalurId,
    this.kapasitasKgPerHari,
    this.alasan,
  });

  final String id;
  final String nama;
  final PeranMitra peran;
  final String penanggungJawab;
  final String telepon;
  final String email;
  final String alamat;
  final String kecamatan;
  final StatusVerifikasi statusVerifikasi;
  final DateTime diajukanPada;

  // Khusus Mitra Sumber: kategori yang biasa dihasilkan dan perkiraan berat per hari
  final List<String> kategoriIds;
  final double? estimasiKgPerHari;

  // Khusus Mitra Pengolah: jalur yang dilayani dan kapasitas per hari
  final String? jalurId;
  final double? kapasitasKgPerHari;

  /// Alasan penolakan dari admin (hanya terisi kalau statusnya Ditolak).
  final String? alasan;

  bool get terverifikasi => statusVerifikasi == StatusVerifikasi.terverifikasi;

  /// Inisial nama untuk avatar, misalnya "Dapur Sehat Purwokerto" → "DS".
  String get inisial {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty).toList();
    if (kata.isEmpty) return '?';
    final huruf = kata.take(2).map((k) => k[0].toUpperCase());
    return huruf.join();
  }

  factory Mitra.fromJson(Map<String, dynamic> json) {
    return Mitra(
      id: (json['id'] as String?) ?? '',
      nama: (json['nama'] as String?) ?? '',
      peran: PeranMitra.dariKode(json['peran'] as String?),
      penanggungJawab: (json['penanggungJawab'] as String?) ?? '',
      telepon: (json['telepon'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      alamat: (json['alamat'] as String?) ?? '',
      kecamatan: (json['kecamatan'] as String?) ?? '',
      statusVerifikasi: StatusVerifikasi.dariLabel(json['statusVerifikasi'] as String?),
      diajukanPada: DateTime.tryParse((json['diajukanPada'] as String?) ?? '') ?? DateTime.now(),
      kategoriIds: (json['kategoriIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      estimasiKgPerHari: (json['estimasiKgPerHari'] as num?)?.toDouble(),
      jalurId: json['jalurId'] as String?,
      kapasitasKgPerHari: (json['kapasitasKgPerHari'] as num?)?.toDouble(),
      alasan: json['alasan'] as String?,
    );
  }
}
