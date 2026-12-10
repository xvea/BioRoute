// Angka-angka ringkasan untuk layar Beranda (S1 dan P1). Semua dihitung dari daftar batch, bukan ditulis tangan.

import '../model/batch.dart';
import '../model/status.dart';
import 'format.dart';
import 'hitung.dart';

/// Ringkasan untuk Beranda Mitra Sumber.
class RingkasanSumber {
  const RingkasanSumber({
    required this.totalDiterimaKg,
    required this.diterimaPerJalurKg,
    required this.aktif,
    required this.perluRevisi,
  });

  /// Total berat yang sudah ditimbang dan diterima mitra pengolah.
  final double totalDiterimaKg;

  /// Berat diterima per jalur, kunci = id jalur.
  final Map<String, double> diterimaPerJalurKg;

  /// Batch yang masih berjalan, terbaru di atas.
  final List<Batch> aktif;

  /// Batch yang perlu diperbaiki, terbaru di atas.
  final List<Batch> perluRevisi;
}

RingkasanSumber ringkasanSumber(Iterable<Batch> batchSaya) {
  final sudahTiba = batchSaya.where((b) => statusSudahTiba.contains(b.status));
  final perJalur = <String, double>{};
  for (final batch in sudahTiba) {
    perJalur[batch.jalurId] = (perJalur[batch.jalurId] ?? 0) + (batch.beratDiterimaKg ?? 0);
  }
  return RingkasanSumber(
    totalDiterimaKg: sudahTiba.fold(0, (total, b) => total + (b.beratDiterimaKg ?? 0)),
    diterimaPerJalurKg: perJalur,
    aktif: urutTerbaru(batchSaya.where((b) => statusBerjalan.contains(b.status))),
    perluRevisi: urutTerbaru(batchSaya.where((b) => b.status == StatusBatch.perluRevisi)),
  );
}

/// Ringkasan untuk Beranda Mitra Pengolah.
class RingkasanPengolah {
  const RingkasanPengolah({
    required this.totalDiterimaKg,
    required this.dalamProsesKg,
    required this.jumlahTersedia,
    required this.jadwal,
    required this.dalamProses,
  });

  /// Total berat yang sudah diterima pengolah ini.
  final double totalDiterimaKg;

  /// Berat yang sudah diterima tapi belum selesai diolah.
  final double dalamProsesKg;

  /// Jumlah batch yang ditawarkan admin dan menunggu keputusan.
  final int jumlahTersedia;

  /// Batch Dijadwalkan, urut dari jadwal paling dekat.
  final List<Batch> jadwal;

  /// Batch Diterima di tujuan atau Diproses.
  final List<Batch> dalamProses;
}

RingkasanPengolah ringkasanPengolah(Iterable<Batch> batchPengolah) {
  final sudahTiba = batchPengolah.where((b) => statusSudahTiba.contains(b.status));
  final dalamProses = urutTerbaru(
    batchPengolah.where((b) => b.status == StatusBatch.diterima || b.status == StatusBatch.diproses),
  );
  final jadwal = batchPengolah.where((b) => b.status == StatusBatch.dijadwalkan).toList()
    ..sort((a, b) => (a.jadwalSerah ?? a.diajukanPada).compareTo(b.jadwalSerah ?? b.diajukanPada));
  return RingkasanPengolah(
    totalDiterimaKg: sudahTiba.fold(0, (total, b) => total + (b.beratDiterimaKg ?? 0)),
    dalamProsesKg: dalamProses.fold(0, (total, b) => total + (b.beratDiterimaKg ?? 0)),
    jumlahTersedia: batchPengolah.where((b) => b.status == StatusBatch.tersedia).length,
    jadwal: jadwal,
    dalamProses: dalamProses,
  );
}

/// Salam sesuai jam WIB: pagi (04.00–10.59), siang (11.00–14.59), sore (15.00–17.59), malam.
String salamWaktu(DateTime waktu) {
  final jam = keWib(waktu).hour;
  if (jam >= 4 && jam < 11) return 'Selamat pagi';
  if (jam >= 11 && jam < 15) return 'Selamat siang';
  if (jam >= 15 && jam < 18) return 'Selamat sore';
  return 'Selamat malam';
}

/// Kata pertama dari nama, contoh "Budi Santoso" → "Budi".
String namaDepan(String nama) {
  final kata = nama.trim().split(RegExp(r'\s+'));
  return kata.first;
}
