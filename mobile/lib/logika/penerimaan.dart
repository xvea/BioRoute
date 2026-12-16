// Logika layar Penerimaan (P4), Konfirmasi Penerimaan (P5), dan Update Proses (P6):
// pengelompokan per tahap, kondisi saat tiba, selisih timbangan, dan tahap proses.

import '../model/batch.dart';
import '../model/status.dart';
import 'format.dart';
import 'validasi.dart';

/// Tab di layar Penerimaan. Setiap tab mewakili satu status batch.
enum TahapPenerimaan {
  terjadwal('Terjadwal', 'Jadwal kedatangan', StatusBatch.dijadwalkan),
  diTujuan('Di tujuan', 'Sudah ditimbang, menunggu diolah', StatusBatch.diterima),
  diproses('Diproses', 'Sedang diolah', StatusBatch.diproses),
  selesai('Selesai', 'Riwayat batch selesai', StatusBatch.selesai);

  const TahapPenerimaan(this.label, this.judulDaftar, this.status);

  final String label;

  /// Judul di atas daftar batch untuk tab ini.
  final String judulDaftar;

  final StatusBatch status;
}

/// Batch untuk satu tab Penerimaan.
/// Tab yang masih berjalan diurutkan dari jadwal paling awal (yang datang duluan diolah duluan);
/// tab Selesai diurutkan dari yang terbaru.
List<Batch> saringPenerimaan(Iterable<Batch> daftar, TahapPenerimaan tahap) {
  DateTime waktu(Batch batch) => batch.jadwalSerah ?? batch.diajukanPada;
  final hasil = daftar.where((batch) => batch.status == tahap.status).toList();
  if (tahap == TahapPenerimaan.selesai) {
    hasil.sort((a, b) => waktu(b).compareTo(waktu(a)));
  } else {
    hasil.sort((a, b) => waktu(a).compareTo(waktu(b)));
  }
  return hasil;
}

/// Jumlah batch untuk setiap tab Penerimaan.
Map<TahapPenerimaan, int> hitungPerTahap(Iterable<Batch> daftar) {
  return {
    for (final tahap in TahapPenerimaan.values) tahap: daftar.where((batch) => batch.status == tahap.status).length,
  };
}

/// Tab yang dibuka pertama kali: tab berjalan pertama yang ada isinya, kalau semua kosong tab Terjadwal.
TahapPenerimaan tahapAwal(Map<TahapPenerimaan, int> jumlah) {
  for (final tahap in [TahapPenerimaan.terjadwal, TahapPenerimaan.diTujuan, TahapPenerimaan.diproses]) {
    if ((jumlah[tahap] ?? 0) > 0) return tahap;
  }
  return TahapPenerimaan.terjadwal;
}

// ---------- Konfirmasi penerimaan (P5) ----------

/// Kondisi material saat tiba yang bisa dipilih pengolah.
const kondisiSesuai = 'Sesuai kriteria';
const opsiKondisiTiba = [kondisiSesuai, 'Ada kontaminasi', 'Terlalu basah', 'Wadah rusak'];

/// Kondisi yang menandakan ada masalah saat material tiba.
const kondisiTibaBermasalah = {'Ada kontaminasi', 'Terlalu basah', 'Wadah rusak'};

/// Memilih atau melepas satu kondisi saat tiba, lalu mengembalikan pilihan yang baru.
/// "Sesuai kriteria" tidak bisa dipilih bersama kondisi bermasalah, jadi yang lama dilepas otomatis.
Set<String> ubahKondisiTiba(Set<String> sekarang, String kondisi, {required bool pilih}) {
  final hasil = {...sekarang};
  if (!pilih) {
    hasil.remove(kondisi);
    return hasil;
  }
  if (kondisi == kondisiSesuai) {
    hasil.removeAll(kondisiTibaBermasalah);
  } else {
    hasil.remove(kondisiSesuai);
  }
  hasil.add(kondisi);
  return hasil;
}

/// Memeriksa kondisi saat tiba. Mengembalikan pesan error, atau null kalau sudah benar.
String? cekKondisiTiba(Set<String> kondisi) {
  if (kondisi.isEmpty) return 'Pilih minimal satu kondisi material saat tiba.';
  return null;
}

/// Kondisi terpilih dalam urutan yang sama dengan [opsiKondisiTiba], supaya rapi saat disimpan.
List<String> urutKondisiTiba(Set<String> kondisi) => opsiKondisiTiba.where(kondisi.contains).toList();

/// Ringkasan perbandingan berat timbangan pengolah dengan laporan sumber.
typedef InfoSelisih = ({double laporanKg, double diterimaKg, double persen, bool lewatToleransi});

/// Membandingkan berat timbangan dengan laporan sumber. null kalau berat timbangan belum diisi dengan benar.
///
/// [InfoSelisih.persen] negatif kalau timbangan lebih ringan dari laporan.
/// Batas toleransi sama dengan web: selisih yang sama persis dengan toleransi masih dianggap wajar.
InfoSelisih? hitungInfoSelisih({required double laporanKg, required double? diterimaKg, required double toleransiKg}) {
  if (diterimaKg == null || diterimaKg <= 0 || laporanKg <= 0) return null;
  final selisih = diterimaKg - laporanKg;
  return (
    laporanKg: laporanKg,
    diterimaKg: diterimaKg,
    persen: selisih / laporanKg * 100,
    lewatToleransi: selisih.abs() > toleransiKg,
  );
}

/// Kalimat selisih untuk pengguna, contoh "Lebih ringan 0,4 kg dari laporan sumber (-5%)".
String teksSelisih(InfoSelisih info) {
  final selisih = info.diterimaKg - info.laporanKg;
  // Dibandingkan dalam satuan persepuluh kg, sama dengan pembulatan di formatKg
  if ((selisih * 10).round() == 0) return 'Sama dengan laporan sumber';
  final persen = formatAngka(info.persen.abs());
  if (selisih < 0) return 'Lebih ringan ${formatKg(-selisih)} dari laporan sumber (-$persen%)';
  return 'Lebih berat ${formatKg(selisih)} dari laporan sumber (+$persen%)';
}

// ---------- Update proses (P6) ----------

/// Tahap pengolahan di layar Update Proses. "Antre" = sudah diterima di tujuan, belum mulai diolah.
enum TahapProses {
  antre('Antre', 'Diterima di tujuan', 'Material sudah ditimbang dan menunggu diolah.', StatusBatch.diterima),
  diproses(
    'Diproses',
    'Dalam pengolahan',
    'Material sedang dikomposkan atau diberikan ke larva BSF.',
    StatusBatch.diproses,
  ),
  selesai(
    'Selesai',
    'Selesai diolah',
    'Pengolahan selesai. Isi berat hasil kalau sudah ditimbang.',
    StatusBatch.selesai,
  );

  const TahapProses(this.label, this.judul, this.keterangan, this.status);

  /// Teks pendek di tombol pilihan tahap.
  final String label;

  /// Judul tahap di garis waktu.
  final String judul;

  final String keterangan;
  final StatusBatch status;
}

/// Tahap proses dari status batch. null kalau batch belum sampai di tujuan.
TahapProses? tahapProsesDari(StatusBatch status) {
  for (final tahap in TahapProses.values) {
    if (tahap.status == status) return tahap;
  }
  return null;
}

/// Tahap proses tidak bisa mundur: tahap tujuan harus sama atau sesudah tahap sekarang.
bool bolehPilihTahap(TahapProses sekarang, TahapProses tujuan) => tujuan.index >= sekarang.index;

// Awal teks riwayat untuk setiap tahap, sama dengan teks yang ditulis BioRouteState
const _awalanRiwayatTahap = {
  TahapProses.antre: 'Tiba dan ditimbang',
  TahapProses.diproses: 'Mulai diproses',
  TahapProses.selesai: 'Proses pengolahan selesai',
};

/// Waktu batch masuk ke sebuah tahap, diambil dari riwayat. null kalau tahap itu belum tercatat.
DateTime? waktuTahapProses(Batch batch, TahapProses tahap) {
  final awalan = _awalanRiwayatTahap[tahap]!;
  for (final riwayat in batch.riwayat.reversed) {
    if (riwayat.keterangan.startsWith(awalan)) return riwayat.waktu;
  }
  return null;
}

/// Memeriksa isian berat hasil olahan (boleh kosong). Mengembalikan pesan error, atau null kalau benar.
String? cekBeratHasil(String? teks, double beratDiterimaKg) {
  if ((teks ?? '').trim().isEmpty) return null;
  final angka = ubahKeAngka(teks);
  if (angka == null) return 'Berat hasil harus berupa angka.';
  if (angka <= 0) return 'Berat hasil harus lebih dari 0 kg.';
  if (angka > beratDiterimaKg) {
    return 'Berat hasil tidak boleh lebih dari berat diterima (${formatKg(beratDiterimaKg)}).';
  }
  return null;
}
