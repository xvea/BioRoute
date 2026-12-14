import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/logika/daftar_batch.dart';
import 'package:bioroute/model/batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

// Batch milik Dapur Sehat Purwokerto: 011 Diajukan, 009 Perlu revisi, 006 Dijadwalkan, 004 Diproses, 001 Selesai
final batchRina = batchDummy.where((b) => b.sumberId == 'MTR-001').toList();

Batch ambil(String kode) => batchDummy.firstWhere((b) => b.kode == kode);

void main() {
  group('saringBatch', () {
    test('saringan status', () {
      expect(saringBatch(batchRina).length, 5);
      expect(saringBatch(batchRina, saringan: SaringanBatch.perluRevisi).map((b) => b.kode), ['BR-2611-009']);
      expect(saringBatch(batchRina, saringan: SaringanBatch.diolah).map((b) => b.kode), ['BR-2611-004']);
      expect(saringBatch(batchRina, saringan: SaringanBatch.ditolak), isEmpty);
    });

    test('kata kunci mencari kode atau nama material tanpa peduli huruf besar', () {
      expect(saringBatch(batchRina, kueri: '2611-006').map((b) => b.kode), ['BR-2611-006']);
      final sayur = saringBatch(batchRina, kueri: '  SAYUR ');
      expect(sayur, isNotEmpty);
      expect(sayur.every((b) => b.namaMaterial.toLowerCase().contains('sayur')), isTrue);
      expect(saringBatch(batchRina, kueri: 'tidak ada'), isEmpty);
    });

    test('saringan dan kata kunci bisa digabung', () {
      expect(saringBatch(batchRina, saringan: SaringanBatch.selesai, kueri: 'sayur').map((b) => b.kode), [
        'BR-2611-001',
      ]);
    });
  });

  test('hitungPerSaringan: Semua = jumlah seluruh batch dan setiap batch masuk tepat satu saringan lain', () {
    final jumlah = hitungPerSaringan(batchDummy);
    expect(jumlah[SaringanBatch.semua], batchDummy.length);
    final totalLain = SaringanBatch.values.where((s) => s != SaringanBatch.semua).fold(0, (t, s) => t + jumlah[s]!);
    expect(totalLain, batchDummy.length);
  });

  test('kelompokkanPerBulan: bulan terbaru di atas, batch terbaru di atas', () {
    final november = ambil('BR-2611-001');
    final novemberAkhir = november.copyWith(namaMaterial: 'x');
    final desember = Batch(
      kode: 'BR-2612-001',
      sumberId: 'MTR-001',
      kategoriId: 'KAT-01',
      jalurId: 'JLR-01',
      namaMaterial: 'Baru',
      beratKg: 3,
      metode: MetodeSerah.diambilPengolah,
      status: StatusBatch.diajukan,
      diajukanPada: DateTime.parse('2026-12-01T08:00:00+07:00'),
      riwayat: const [],
    );
    final hasil = kelompokkanPerBulan([novemberAkhir, ambil('BR-2611-011'), desember]);
    expect(hasil.map((k) => k.judul), ['Desember 2026', 'November 2026']);
    expect(hasil.last.batch.map((b) => b.kode), ['BR-2611-011', 'BR-2611-001']);
  });

  test('kelompokkanPerBulan memakai bulan WIB (1 Des 03.00 WIB = 30 Nov UTC)', () {
    final batch = ambil('BR-2611-001').copyWith();
    final dini = Batch(
      kode: 'BR-2612-002',
      sumberId: batch.sumberId,
      kategoriId: batch.kategoriId,
      jalurId: batch.jalurId,
      namaMaterial: 'Dini hari',
      beratKg: 1,
      metode: batch.metode,
      status: StatusBatch.diajukan,
      diajukanPada: DateTime.utc(2026, 11, 30, 20),
      riwayat: const [],
    );
    expect(kelompokkanPerBulan([dini]).single.judul, 'Desember 2026');
  });

  group('indeksTahap', () {
    test('status normal sesuai urutan tahap', () {
      expect(indeksTahap(ambil('BR-2611-011')), 0); // Diajukan
      expect(indeksTahap(ambil('BR-2611-008')), 1); // Tersedia
      expect(indeksTahap(ambil('BR-2611-006')), 2); // Dijadwalkan
      expect(indeksTahap(ambil('BR-2611-005')), 3); // Diterima di tujuan
      expect(indeksTahap(ambil('BR-2611-004')), 4); // Diproses
      expect(indeksTahap(ambil('BR-2611-001')), 5); // Selesai
    });

    test('Perlu revisi kembali ke tahap Diajukan', () {
      expect(indeksTahap(ambil('BR-2611-009')), 0);
    });

    test('Ditolak pengolah berhenti di Tersedia, ditolak admin berhenti di Diajukan', () {
      expect(indeksTahap(ambil('BR-2611-007')), 1);
      expect(indeksTahap(ambil('BR-2611-007').copyWith(pengolahId: null)), 0);
    });
  });
}
