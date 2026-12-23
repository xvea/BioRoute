import 'status.dart';

/// Satu baris riwayat batch, misalnya "Diterima pengolah, dijadwalkan diambil".
class RiwayatBatch {
  const RiwayatBatch({required this.waktu, required this.keterangan});

  final DateTime waktu;
  final String keterangan;

  factory RiwayatBatch.fromJson(Map<String, dynamic> json) {
    return RiwayatBatch(
      waktu: DateTime.tryParse((json['waktu'] as String?) ?? '') ?? DateTime.now(),
      keterangan: (json['keterangan'] as String?) ?? '',
    );
  }
}

// Penanda "tidak diubah" untuk copyWith, supaya kolom yang boleh kosong (null) tetap bisa sengaja dikosongkan.
const Object _tetap = Object();

// Angka bulat (misalnya 11) dibaca Dart sebagai int, jadi diubah dulu ke double.
double? _keDouble(Object? nilai) => (nilai as num?)?.toDouble();

/// Satu batch = satu kali setoran residu dari Mitra Sumber.
/// Kode batch berformat `BR-YYMM-NNN` (tahun, bulan, nomor urut), contoh `BR-2611-001` = November 2026, batch ke-1.
class Batch {
  const Batch({
    required this.kode,
    required this.sumberId,
    required this.kategoriId,
    required this.jalurId,
    required this.namaMaterial,
    required this.beratKg,
    required this.metode,
    required this.status,
    required this.diajukanPada,
    required this.riwayat,
    this.beratDiterimaKg,
    this.pengolahId,
    this.alasan,
    this.jumlahFoto = 0,
    this.fotoUrls = const [],
    this.kondisi = const [],
    this.catatan,
    this.waktuDihasilkan,
    this.jadwalSerah,
    this.kondisiTiba = const [],
    this.beratHasilKg,
    this.catatanProses,
  });

  final String kode;
  final String sumberId;
  final String kategoriId;
  final String jalurId;
  final String namaMaterial;

  /// Berat yang dilaporkan Mitra Sumber.
  final double beratKg;

  /// Berat hasil timbang pengolah saat serah terima (null = belum ditimbang).
  final double? beratDiterimaKg;

  final MetodeSerah metode;

  /// Mitra Pengolah yang ditawari batch ini oleh admin (null = belum ada).
  final String? pengolahId;

  final StatusBatch status;

  /// Alasan revisi atau penolakan.
  final String? alasan;

  final DateTime diajukanPada;
  final List<RiwayatBatch> riwayat;

  // Diisi Mitra Sumber saat mencatat batch
  final int jumlahFoto;
  final List<String> fotoUrls;
  final List<String> kondisi;
  final String? catatan;
  final DateTime? waktuDihasilkan;

  // Diisi Mitra Pengolah
  final DateTime? jadwalSerah;
  final List<String> kondisiTiba;
  final double? beratHasilKg;
  final String? catatanProses;

  /// Membuat salinan batch dengan sebagian kolom diganti. Data lama tidak pernah diubah langsung.
  Batch copyWith({
    String? namaMaterial,
    String? kategoriId,
    String? jalurId,
    double? beratKg,
    MetodeSerah? metode,
    StatusBatch? status,
    List<RiwayatBatch>? riwayat,
    int? jumlahFoto,
    List<String>? fotoUrls,
    List<String>? kondisi,
    List<String>? kondisiTiba,
    Object? beratDiterimaKg = _tetap,
    Object? pengolahId = _tetap,
    Object? alasan = _tetap,
    Object? catatan = _tetap,
    Object? waktuDihasilkan = _tetap,
    Object? jadwalSerah = _tetap,
    Object? beratHasilKg = _tetap,
    Object? catatanProses = _tetap,
  }) {
    return Batch(
      kode: kode,
      sumberId: sumberId,
      diajukanPada: diajukanPada,
      kategoriId: kategoriId ?? this.kategoriId,
      jalurId: jalurId ?? this.jalurId,
      namaMaterial: namaMaterial ?? this.namaMaterial,
      beratKg: beratKg ?? this.beratKg,
      metode: metode ?? this.metode,
      status: status ?? this.status,
      riwayat: riwayat ?? this.riwayat,
      jumlahFoto: jumlahFoto ?? this.jumlahFoto,
      fotoUrls: fotoUrls ?? this.fotoUrls,
      kondisi: kondisi ?? this.kondisi,
      kondisiTiba: kondisiTiba ?? this.kondisiTiba,
      beratDiterimaKg: identical(beratDiterimaKg, _tetap) ? this.beratDiterimaKg : _keDouble(beratDiterimaKg),
      pengolahId: identical(pengolahId, _tetap) ? this.pengolahId : pengolahId as String?,
      alasan: identical(alasan, _tetap) ? this.alasan : alasan as String?,
      catatan: identical(catatan, _tetap) ? this.catatan : catatan as String?,
      waktuDihasilkan: identical(waktuDihasilkan, _tetap) ? this.waktuDihasilkan : waktuDihasilkan as DateTime?,
      jadwalSerah: identical(jadwalSerah, _tetap) ? this.jadwalSerah : jadwalSerah as DateTime?,
      beratHasilKg: identical(beratHasilKg, _tetap) ? this.beratHasilKg : _keDouble(beratHasilKg),
      catatanProses: identical(catatanProses, _tetap) ? this.catatanProses : catatanProses as String?,
    );
  }

  /// Menambah satu baris riwayat di akhir.
  Batch tambahRiwayat(DateTime waktu, String keterangan) {
    return copyWith(
      riwayat: [
        ...riwayat,
        RiwayatBatch(waktu: waktu, keterangan: keterangan),
      ],
    );
  }

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      kode: (json['kode'] as String?) ?? '',
      sumberId: (json['sumberId'] as String?) ?? '',
      kategoriId: (json['kategoriId'] as String?) ?? '',
      jalurId: (json['jalurId'] as String?) ?? '',
      namaMaterial: (json['namaMaterial'] as String?) ?? '',
      beratKg: (json['beratKg'] as num?)?.toDouble() ?? 0,
      beratDiterimaKg: (json['beratDiterimaKg'] as num?)?.toDouble(),
      metode: MetodeSerah.dariLabel(json['metode'] as String?),
      pengolahId: json['pengolahId'] as String?,
      status: StatusBatch.dariLabel(json['status'] as String?),
      alasan: json['alasan'] as String?,
      diajukanPada: DateTime.tryParse((json['diajukanPada'] as String?) ?? '') ?? DateTime.now(),
      waktuDihasilkan: json['waktuDihasilkan'] != null ? DateTime.tryParse(json['waktuDihasilkan'] as String) : null,
      jumlahFoto: (json['jumlahFoto'] as num?)?.toInt() ?? 0,
      fotoUrls: (json['fotoUrls'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      kondisi: (json['kondisi'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      catatan: json['catatan'] as String?,
      jadwalSerah: json['jadwalSerah'] != null ? DateTime.tryParse(json['jadwalSerah'] as String) : null,
      kondisiTiba: (json['kondisiTiba'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      beratHasilKg: (json['beratHasilKg'] as num?)?.toDouble(),
      catatanProses: json['catatanProses'] as String?,
      riwayat: (json['riwayat'] as List<dynamic>?)
              ?.map((e) => RiwayatBatch.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
