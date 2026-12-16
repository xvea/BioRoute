// Logika layar Batch Tersedia (P2) dan Tinjau Batch (P3):
// pencarian dan saringan batch tersedia, batas waktu tinjau, jadwal serah terima, dan alasan tindak lanjut.

import '../model/batch.dart';

/// Awal teks riwayat saat admin menyetujui batch dan menawarkannya ke pengolah.
const awalanDitawarkan = 'Disetujui admin';

/// Kondisi dari mitra sumber yang perlu dicek pengolah sebelum menerima (sama dengan form catat batch).
const kondisiPerluPerhatian = {'Tercampur minyak', 'Ada kemasan'};

/// Jadwal serah terima paling lambat sekian hari dari sekarang, supaya residu tidak terlalu lama menunggu.
const maksHariJadwal = 7;

/// Jam jadwal awal yang disarankan (besok pagi).
const jamJadwalAwal = 9;

/// Waktu batch ditawarkan ke pengolah: riwayat persetujuan admin yang terakhir.
/// Kalau tidak ada, dipakai waktu batch diajukan.
DateTime waktuDitawarkan(Batch batch) {
  for (final riwayat in batch.riwayat.reversed) {
    if (riwayat.keterangan.startsWith(awalanDitawarkan)) return riwayat.waktu;
  }
  return batch.diajukanPada;
}

/// Batas waktu pengolah memberi keputusan: waktu ditawarkan + batas tinjau dari parameter admin (jam).
DateTime batasTinjau(Batch batch, int maksWaktuTinjauJam) {
  return waktuDitawarkan(batch).add(Duration(hours: maksWaktuTinjauJam));
}

/// Menyaring batch tersedia berdasarkan kategori (null = semua kategori) dan kata kunci.
///
/// Kata kunci dicocokkan ke kode, nama material, dan teks sumber dari [teksSumber]
/// (misalnya nama usaha dan kecamatan), tanpa membedakan huruf besar dan kecil.
/// Hasilnya diurutkan dari yang paling lama ditawarkan, karena batas tinjaunya paling dekat.
List<Batch> saringTersedia(
  Iterable<Batch> daftar, {
  String? kategoriId,
  String kueri = '',
  String Function(Batch batch)? teksSumber,
}) {
  final kata = kueri.trim().toLowerCase();
  final hasil = daftar.where((batch) {
    if (kategoriId != null && batch.kategoriId != kategoriId) return false;
    if (kata.isEmpty) return true;
    final sumber = teksSumber?.call(batch) ?? '';
    return [batch.kode, batch.namaMaterial, sumber].any((teks) => teks.toLowerCase().contains(kata));
  }).toList();
  hasil.sort((a, b) => waktuDitawarkan(a).compareTo(waktuDitawarkan(b)));
  return hasil;
}

/// Jumlah batch untuk setiap id kategori (untuk angka di chip saringan).
Map<String, int> hitungPerKategori(Iterable<Batch> daftar) {
  final hasil = <String, int>{};
  for (final batch in daftar) {
    hasil[batch.kategoriId] = (hasil[batch.kategoriId] ?? 0) + 1;
  }
  return hasil;
}

/// Jadwal awal yang disarankan saat menerima batch: besok jam 09.00 (waktu HP).
DateTime jadwalAwal(DateTime sekarang) => DateTime(sekarang.year, sekarang.month, sekarang.day + 1, jamJadwalAwal);

/// Menggabungkan tanggal dari pemilih tanggal dengan jam dan menit dari pemilih jam.
DateTime gabungWaktu(DateTime tanggal, {required int jam, required int menit}) {
  return DateTime(tanggal.year, tanggal.month, tanggal.day, jam, menit);
}

/// Memeriksa jadwal serah terima. Mengembalikan pesan error, atau null kalau jadwal boleh dipakai.
String? cekJadwal(DateTime jadwal, DateTime sekarang) {
  if (jadwal.isBefore(sekarang)) return 'Jadwal tidak boleh di waktu yang sudah lewat.';
  if (jadwal.isAfter(sekarang.add(const Duration(days: maksHariJadwal)))) {
    return 'Jadwal paling lambat $maksHariJadwal hari dari sekarang.';
  }
  return null;
}

/// Pilihan saat pengolah tidak menerima batch.
enum TindakLanjut {
  mintaRevisi('Minta revisi', 'Batch dikembalikan ke mitra sumber untuk diperbaiki, lalu diajukan ulang ke admin.', [
    'Foto material kurang jelas, mohon unggah ulang.',
    'Berat yang dilaporkan perlu dicek ulang.',
    'Mohon pisahkan material dari kemasan dulu.',
  ]),
  tolak('Tolak batch', 'Batch ditolak dan tidak diolah. Mitra sumber dapat melihat alasanmu.', [
    'Material tercampur plastik atau kemasan.',
    'Material tidak sesuai jalur pengolahan kami.',
    'Kapasitas pengolahan sedang penuh.',
  ]);

  const TindakLanjut(this.label, this.keterangan, this.contohAlasan);

  final String label;

  /// Penjelasan singkat akibat pilihan ini.
  final String keterangan;

  /// Contoh alasan yang bisa diketuk supaya pengolah tidak perlu mengetik dari awal.
  final List<String> contohAlasan;
}
