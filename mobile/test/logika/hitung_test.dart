import 'package:bioroute/logika/hitung.dart';
import 'package:bioroute/model/batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

Batch buatBatch(
  String kode, {
  double berat = 10,
  double? diterima,
  StatusBatch status = StatusBatch.diajukan,
  int hari = 1,
}) {
  final waktu = DateTime.utc(2026, 11, hari);
  return Batch(
    kode: kode,
    sumberId: 'MTR-001',
    kategoriId: 'KAT-01',
    jalurId: 'JLR-01',
    namaMaterial: 'Sisa sayur',
    beratKg: berat,
    beratDiterimaKg: diterima,
    metode: MetodeSerah.diambilPengolah,
    status: status,
    diajukanPada: waktu,
    riwayat: [RiwayatBatch(waktu: waktu, keterangan: 'Diajukan oleh mitra sumber')],
  );
}

void main() {
  group('beratTercatat dan totalKg', () {
    test('memakai berat diterima kalau sudah ditimbang, kalau belum memakai berat laporan', () {
      expect(beratTercatat(buatBatch('A', berat: 10, diterima: 9.5)), 9.5);
      expect(beratTercatat(buatBatch('B', berat: 10)), 10);
    });

    test('menjumlahkan berat semua batch, daftar kosong = 0', () {
      final daftar = [buatBatch('A', berat: 10, diterima: 9.5), buatBatch('B', berat: 4)];
      expect(totalKg(daftar), 13.5);
      expect(totalKg([]), 0);
    });
  });

  group('selisihBerat dan melebihiToleransi', () {
    test('selisih = dilaporkan − diterima, null kalau belum ditimbang', () {
      expect(selisihBerat(buatBatch('A', berat: 10, diterima: 9.5)), 0.5);
      expect(selisihBerat(buatBatch('B', berat: 10, diterima: 12)), -2);
      expect(selisihBerat(buatBatch('C', berat: 10)), isNull);
    });

    test('ditandai hanya kalau besar selisih lebih dari toleransi', () {
      expect(melebihiToleransi(buatBatch('A', berat: 10, diterima: 7), 2.5), isTrue);
      expect(melebihiToleransi(buatBatch('B', berat: 10, diterima: 13), 2.5), isTrue);
      expect(melebihiToleransi(buatBatch('C', berat: 10, diterima: 7.5), 2.5), isFalse);
      expect(melebihiToleransi(buatBatch('D', berat: 10, diterima: 9), 2.5), isFalse);
      expect(melebihiToleransi(buatBatch('E', berat: 10), 2.5), isFalse);
    });
  });

  group('hitungPerStatus', () {
    test('menghitung jumlah per status dan status kosong bernilai 0', () {
      final hasil = hitungPerStatus([
        buatBatch('A', status: StatusBatch.selesai),
        buatBatch('B', status: StatusBatch.selesai),
        buatBatch('C', status: StatusBatch.diajukan),
      ]);
      expect(hasil[StatusBatch.selesai], 2);
      expect(hasil[StatusBatch.diajukan], 1);
      expect(hasil[StatusBatch.ditolak], 0);
      expect(hasil.keys, containsAll(StatusBatch.values));
    });
  });

  group('urutTerbaru', () {
    test('batch paling baru di atas dan daftar asli tidak berubah', () {
      final asli = [buatBatch('LAMA', hari: 1), buatBatch('BARU', hari: 9), buatBatch('TENGAH', hari: 5)];
      final hasil = urutTerbaru(asli);
      expect(hasil.map((b) => b.kode), ['BARU', 'TENGAH', 'LAMA']);
      expect(asli.first.kode, 'LAMA');
    });
  });

  test('status sudah tiba dan status berjalan tidak tumpang tindih dengan Selesai/Ditolak', () {
    expect(statusSudahTiba, {StatusBatch.diterima, StatusBatch.diproses, StatusBatch.selesai});
    expect(statusBerjalan.contains(StatusBatch.selesai), isFalse);
    expect(statusBerjalan.contains(StatusBatch.ditolak), isFalse);
  });
}
