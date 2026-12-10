import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/data/master_data_dummy.dart';
import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

// Test ini menjaga data dummy tetap masuk akal: semua id yang dirujuk benar-benar ada,
// dan setiap batch punya kolom yang sesuai statusnya. Kalau ada yang mengubah data lalu salah, test ini gagal.
void main() {
  final idKategori = kategoriDummy.map((k) => k.id).toSet();
  final idJalur = jalurDummy.map((j) => j.id).toSet();
  final mitraById = {for (final m in mitraDummy) m.id: m};

  group('master data', () {
    test('4 kategori dan 2 jalur, semuanya aktif', () {
      expect(kategoriDummy, hasLength(4));
      expect(jalurDummy, hasLength(2));
      expect(kategoriDummy.every((k) => k.aktif), isTrue);
      expect(jalurDummy.every((j) => j.aktif), isTrue);
    });

    test('toleransi selisih berat 2,5 kg seperti di web', () {
      expect(parameterDummy.toleransiSelisihKg, 2.5);
    });
  });

  group('mitra', () {
    test('id dan email tidak ada yang kembar', () {
      expect(mitraById, hasLength(mitraDummy.length));
      expect(mitraDummy.map((m) => m.email).toSet(), hasLength(mitraDummy.length));
    });

    test('mitra sumber merujuk kategori yang ada, mitra pengolah merujuk jalur yang ada', () {
      for (final m in mitraDummy) {
        if (m.peran == PeranMitra.sumber) {
          expect(m.kategoriIds, isNotEmpty, reason: m.id);
          expect(idKategori.containsAll(m.kategoriIds), isTrue, reason: m.id);
        } else {
          expect(idJalur, contains(m.jalurId), reason: m.id);
        }
      }
    });

    test('mitra yang ditolak punya alasan', () {
      for (final m in mitraDummy.where((m) => m.statusVerifikasi == StatusVerifikasi.ditolak)) {
        expect(m.alasan, isNotEmpty, reason: m.id);
      }
    });

    test('setiap jalur punya minimal satu mitra pengolah terverifikasi', () {
      for (final jalur in jalurDummy) {
        final ada = mitraDummy.any((m) => m.peran == PeranMitra.pengolah && m.terverifikasi && m.jalurId == jalur.id);
        expect(ada, isTrue, reason: jalur.id);
      }
    });
  });

  group('batch', () {
    test('kode tidak kembar dan berformat BR-YYMM-NNN', () {
      expect(batchDummy.map((b) => b.kode).toSet(), hasLength(batchDummy.length));
      for (final b in batchDummy) {
        expect(b.kode, matches(RegExp(r'^BR-\d{4}-\d{3}$')));
      }
    });

    test('sumber, kategori, dan jalur yang dirujuk ada', () {
      for (final b in batchDummy) {
        expect(mitraById[b.sumberId]?.peran, PeranMitra.sumber, reason: b.kode);
        expect(idKategori, contains(b.kategoriId), reason: b.kode);
        expect(idJalur, contains(b.jalurId), reason: b.kode);
      }
    });

    test('pengolah yang dirujuk adalah mitra pengolah dengan jalur yang sama', () {
      for (final b in batchDummy.where((b) => b.pengolahId != null)) {
        final pengolah = mitraById[b.pengolahId];
        expect(pengolah?.peran, PeranMitra.pengolah, reason: b.kode);
        expect(pengolah?.jalurId, b.jalurId, reason: b.kode);
      }
    });

    test('hanya batch yang sudah tiba yang punya berat diterima', () {
      const sudahTiba = [StatusBatch.diterima, StatusBatch.diproses, StatusBatch.selesai];
      for (final b in batchDummy) {
        expect(b.beratDiterimaKg != null, sudahTiba.contains(b.status), reason: b.kode);
      }
    });

    test('batch yang perlu revisi atau ditolak punya alasan', () {
      for (final b in batchDummy.where((b) => [StatusBatch.perluRevisi, StatusBatch.ditolak].contains(b.status))) {
        expect(b.alasan, isNotEmpty, reason: b.kode);
      }
    });

    test('riwayat dimulai saat diajukan dan urut dari yang paling lama', () {
      for (final b in batchDummy) {
        expect(b.riwayat, isNotEmpty, reason: b.kode);
        expect(b.riwayat.first.waktu, b.diajukanPada, reason: b.kode);
        for (var i = 1; i < b.riwayat.length; i++) {
          expect(b.riwayat[i].waktu.isBefore(b.riwayat[i - 1].waktu), isFalse, reason: b.kode);
        }
      }
    });

    test('ada contoh untuk setiap status batch, supaya semua layar bisa didemokan', () {
      final statusAda = batchDummy.map((b) => b.status).toSet();
      expect(statusAda, containsAll(StatusBatch.values));
    });
  });
}
