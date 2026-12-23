// Isian dan aturan form Catat Batch (S2–S4). Dipisah dari layar supaya mudah diuji.

import '../model/batch.dart';
import '../model/status.dart';
import 'validasi.dart';

/// Jumlah foto paling banyak per batch.
const maksFoto = 3;

/// Batas berat per batch (kg).
const minBeratKg = 0.5;
const maksBeratKg = 500.0;

/// Panjang maksimal catatan tambahan.
const maksPanjangCatatan = 200;

/// Pilihan kondisi material (S3).
const opsiKondisi = ['Sudah terpilah', 'Bebas plastik', 'Tercampur minyak', 'Ada kemasan'];

/// Kondisi yang membuat material berisiko ditolak pengolah, jadi pengguna diberi peringatan.
const kondisiBerisiko = {'Tercampur minyak', 'Ada kemasan'};

/// Isian form catat batch. Satu objek dipakai untuk ketiga langkah.
class DraftBatch {
  DraftBatch({
    this.jumlahFoto = 0,
    List<String>? fotoUrls,
    this.kategoriId,
    this.namaMaterial = '',
    this.beratKg,
    DateTime? waktuDihasilkan,
    Set<String>? kondisi,
    this.catatan = '',
    this.jalurId,
    this.metode = MetodeSerah.diambilPengolah,
  }) : fotoUrls = fotoUrls ?? [],
       waktuDihasilkan = waktuDihasilkan ?? DateTime.now(),
       kondisi = kondisi ?? {};

  /// Mengisi form dari batch yang sudah ada (mode perbaiki batch Perlu revisi).
  factory DraftBatch.dariBatch(Batch batch) {
    return DraftBatch(
      jumlahFoto: batch.fotoUrls.isNotEmpty ? batch.fotoUrls.length : batch.jumlahFoto,
      fotoUrls: [...batch.fotoUrls],
      kategoriId: batch.kategoriId,
      namaMaterial: batch.namaMaterial,
      beratKg: batch.beratKg,
      // Dari backend waktunya UTC. Diubah ke waktu HP, karena pemilih tanggal dan jam memakai waktu HP
      waktuDihasilkan: (batch.waktuDihasilkan ?? batch.diajukanPada).toLocal(),
      kondisi: {...batch.kondisi},
      catatan: batch.catatan ?? '',
      jalurId: batch.jalurId,
      metode: batch.metode,
    );
  }

  int jumlahFoto;
  List<String> fotoUrls;
  String? kategoriId;
  String namaMaterial;
  double? beratKg;
  DateTime waktuDihasilkan;
  Set<String> kondisi;
  String catatan;
  String? jalurId;
  MetodeSerah metode;

  /// true kalau ada kondisi yang berisiko ditolak pengolah.
  bool get adaKondisiBerisiko => kondisi.any(kondisiBerisiko.contains);
}

/// Langkah 1 (foto & jenis): minimal 1 foto, kategori dipilih, nama material diisi.
String? cekLangkah1(DraftBatch draft) {
  if (draft.jumlahFoto < 1) return 'Tambahkan minimal 1 foto material.';
  if (draft.jumlahFoto > maksFoto) return 'Foto paling banyak $maksFoto.';
  if (draft.kategoriId == null) return 'Pilih jenis material.';
  if (draft.namaMaterial.trim().isEmpty) return 'Nama material wajib diisi.';
  return null;
}

/// Langkah 2 (berat & kondisi): berat masuk akal, waktu tidak di masa depan, kondisi dipilih, catatan tidak terlalu panjang.
String? cekLangkah2(DraftBatch draft, {required DateTime sekarang}) {
  final berat = draft.beratKg;
  if (berat == null) return 'Berat wajib diisi.';
  if (berat < minBeratKg) return 'Berat minimal ${minBeratKg.toString().replaceAll('.', ',')} kg.';
  if (berat > maksBeratKg) return 'Berat paling besar ${maksBeratKg.toStringAsFixed(0)} kg per batch.';
  if (draft.waktuDihasilkan.isAfter(sekarang)) return 'Waktu dihasilkan tidak boleh di masa depan.';
  if (draft.kondisi.isEmpty) return 'Pilih minimal satu kondisi material.';
  if (draft.catatan.trim().length > maksPanjangCatatan) {
    return 'Catatan paling banyak $maksPanjangCatatan karakter.';
  }
  return null;
}

/// Langkah 3 (serah & kirim): jalur pemanfaatan dipilih.
String? cekLangkah3(DraftBatch draft) {
  if (draft.jalurId == null) return 'Pilih jalur pemanfaatan.';
  return null;
}

/// Mengubah isian berat (teks) menjadi angka yang dibulatkan ke 0,1 kg. Isian tidak valid → null.
double? beratDariTeks(String teks) {
  final angka = ubahKeAngka(teks);
  if (angka == null) return null;
  return (angka * 10).round() / 10;
}

/// Menambah atau mengurangi berat dengan tombol −/+ (langkah 0,5 kg), tetap dalam batas.
double ubahBerat(double? sekarang, double selisih) {
  final hasil = (sekarang ?? 0) + selisih;
  if (hasil < minBeratKg) return minBeratKg;
  if (hasil > maksBeratKg) return maksBeratKg;
  return (hasil * 10).round() / 10;
}
