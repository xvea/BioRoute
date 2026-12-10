// Penyaringan, pencarian, pengelompokan, dan tahapan batch untuk layar Batch Saya (S6) dan Detail Batch (S7).

import '../model/batch.dart';
import '../model/status.dart';
import 'format.dart';
import 'hitung.dart';

/// Pilihan saringan di layar Batch Saya.
enum SaringanBatch {
  semua('Semua', null),
  perluRevisi('Perlu revisi', {StatusBatch.perluRevisi}),
  menunggu('Menunggu', {StatusBatch.diajukan, StatusBatch.tersedia}),
  dijadwalkan('Dijadwalkan', {StatusBatch.dijadwalkan}),
  diolah('Diolah', {StatusBatch.diterima, StatusBatch.diproses}),
  selesai('Selesai', {StatusBatch.selesai}),
  ditolak('Ditolak', {StatusBatch.ditolak});

  const SaringanBatch(this.label, this.status);

  final String label;

  /// Status yang termasuk saringan ini (null = semua status).
  final Set<StatusBatch>? status;

  bool cocok(Batch batch) => status == null || status!.contains(batch.status);
}

/// Menyaring batch berdasarkan saringan dan kata kunci (kode atau nama material, tidak peka huruf besar).
List<Batch> saringBatch(Iterable<Batch> daftar, {SaringanBatch saringan = SaringanBatch.semua, String kueri = ''}) {
  final kata = kueri.trim().toLowerCase();
  return daftar.where((batch) {
    if (!saringan.cocok(batch)) return false;
    if (kata.isEmpty) return true;
    return batch.kode.toLowerCase().contains(kata) || batch.namaMaterial.toLowerCase().contains(kata);
  }).toList();
}

/// Jumlah batch untuk setiap saringan (untuk angka di chip).
Map<SaringanBatch, int> hitungPerSaringan(Iterable<Batch> daftar) {
  return {for (final saringan in SaringanBatch.values) saringan: daftar.where(saringan.cocok).length};
}

const _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Mengelompokkan batch per bulan pengajuan (WIB), bulan terbaru di atas, batch terbaru di atas.
/// Contoh kunci: "November 2026".
List<({String judul, List<Batch> batch})> kelompokkanPerBulan(Iterable<Batch> daftar) {
  final kelompok = <String, List<Batch>>{};
  for (final batch in urutTerbaru(daftar)) {
    final wib = keWib(batch.diajukanPada);
    kelompok.putIfAbsent('${_namaBulan[wib.month - 1]} ${wib.year}', () => []).add(batch);
  }
  return [for (final entri in kelompok.entries) (judul: entri.key, batch: entri.value)];
}

/// Urutan tahap normal sebuah batch (untuk pelacakan status di S7).
const tahapBatch = [
  StatusBatch.diajukan,
  StatusBatch.tersedia,
  StatusBatch.dijadwalkan,
  StatusBatch.diterima,
  StatusBatch.diproses,
  StatusBatch.selesai,
];

/// Posisi batch di [tahapBatch] (0 = Diajukan). Perlu revisi dianggap masih di tahap Diajukan,
/// Ditolak dianggap berhenti di tahap terakhir yang tercatat sebelum ditolak.
int indeksTahap(Batch batch) {
  switch (batch.status) {
    case StatusBatch.perluRevisi:
      return 0;
    case StatusBatch.ditolak:
      // Ditolak admin → berhenti di Diajukan; ditolak pengolah (sudah ditawarkan) → berhenti di Tersedia
      return batch.pengolahId == null ? 0 : 1;
    default:
      return tahapBatch.indexOf(batch.status);
  }
}
