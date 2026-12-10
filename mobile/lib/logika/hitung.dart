// Fungsi hitung untuk angka di layar. Semua angka dihitung dari data, tidak ada angka yang ditulis tangan.

import '../model/batch.dart';
import '../model/status.dart';

/// Status batch yang materialnya sudah sampai di pengolah dan sudah ditimbang.
const statusSudahTiba = {StatusBatch.diterima, StatusBatch.diproses, StatusBatch.selesai};

/// Status batch yang masih berjalan (belum selesai dan belum ditolak).
const statusBerjalan = {
  StatusBatch.diajukan,
  StatusBatch.perluRevisi,
  StatusBatch.tersedia,
  StatusBatch.dijadwalkan,
  StatusBatch.diterima,
  StatusBatch.diproses,
};

/// Berat yang dipakai untuk total: hasil timbang kalau sudah ada, kalau belum pakai berat yang dilaporkan.
double beratTercatat(Batch batch) => batch.beratDiterimaKg ?? batch.beratKg;

/// Jumlah berat dari beberapa batch.
double totalKg(Iterable<Batch> daftar) => daftar.fold(0, (total, batch) => total + beratTercatat(batch));

/// Selisih berat dilaporkan − diterima (sama dengan web). null kalau belum ditimbang.
/// Positif = yang diterima lebih ringan dari laporan, negatif = lebih berat.
double? selisihBerat(Batch batch) {
  final diterima = batch.beratDiterimaKg;
  if (diterima == null) return null;
  return batch.beratKg - diterima;
}

/// true kalau besar selisih lebih dari toleransi. Selisih yang sama persis dengan toleransi masih dianggap wajar.
bool melebihiToleransi(Batch batch, double toleransiKg) {
  final selisih = selisihBerat(batch);
  return selisih != null && selisih.abs() > toleransiKg;
}

/// Jumlah batch untuk setiap status. Status yang tidak ada batch-nya bernilai 0.
Map<StatusBatch, int> hitungPerStatus(Iterable<Batch> daftar) {
  final hasil = {for (final status in StatusBatch.values) status: 0};
  for (final batch in daftar) {
    hasil[batch.status] = hasil[batch.status]! + 1;
  }
  return hasil;
}

/// Mengurutkan batch dari yang paling baru diajukan. Daftar aslinya tidak diubah.
List<Batch> urutTerbaru(Iterable<Batch> daftar) {
  return [...daftar]..sort((a, b) => b.diajukanPada.compareTo(a.diajukanPada));
}
