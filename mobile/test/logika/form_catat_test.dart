import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/logika/form_catat.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

final sekarang = DateTime.utc(2026, 12, 10, 3);

DraftBatch draftLengkap() => DraftBatch(
  jumlahFoto: 2,
  kategoriId: 'KAT-01',
  namaMaterial: 'Sisa sayur',
  beratKg: 8,
  waktuDihasilkan: DateTime.utc(2026, 12, 10, 1),
  kondisi: {'Sudah terpilah'},
  jalurId: 'JLR-01',
);

void main() {
  group('cekLangkah1 (foto & jenis)', () {
    test('foto minimal 1 dan maksimal 3', () {
      expect(cekLangkah1(draftLengkap()..jumlahFoto = 0), 'Tambahkan minimal 1 foto material.');
      expect(cekLangkah1(draftLengkap()..jumlahFoto = 4), 'Foto paling banyak 3.');
    });

    test('jenis material dan nama material wajib', () {
      expect(cekLangkah1(draftLengkap()..kategoriId = null), 'Pilih jenis material.');
      expect(cekLangkah1(draftLengkap()..namaMaterial = '   '), 'Nama material wajib diisi.');
      expect(cekLangkah1(draftLengkap()), isNull);
    });
  });

  group('cekLangkah2 (berat & kondisi)', () {
    test('berat wajib, minimal 0,5 kg, maksimal 500 kg', () {
      expect(cekLangkah2(draftLengkap()..beratKg = null, sekarang: sekarang), 'Berat wajib diisi.');
      expect(cekLangkah2(draftLengkap()..beratKg = 0.2, sekarang: sekarang), 'Berat minimal 0,5 kg.');
      expect(cekLangkah2(draftLengkap()..beratKg = 600, sekarang: sekarang), 'Berat paling besar 500 kg per batch.');
      expect(cekLangkah2(draftLengkap()..beratKg = 0.5, sekarang: sekarang), isNull);
      expect(cekLangkah2(draftLengkap()..beratKg = 500, sekarang: sekarang), isNull);
    });

    test('waktu dihasilkan tidak boleh di masa depan', () {
      final draft = draftLengkap()..waktuDihasilkan = sekarang.add(const Duration(minutes: 1));
      expect(cekLangkah2(draft, sekarang: sekarang), 'Waktu dihasilkan tidak boleh di masa depan.');
    });

    test('kondisi minimal satu dan catatan paling banyak 200 karakter', () {
      expect(cekLangkah2(draftLengkap()..kondisi = {}, sekarang: sekarang), 'Pilih minimal satu kondisi material.');
      expect(
        cekLangkah2(draftLengkap()..catatan = 'a' * 201, sekarang: sekarang),
        'Catatan paling banyak 200 karakter.',
      );
      expect(cekLangkah2(draftLengkap()..catatan = 'a' * 200, sekarang: sekarang), isNull);
    });
  });

  test('cekLangkah3: jalur wajib dipilih', () {
    expect(cekLangkah3(draftLengkap()..jalurId = null), 'Pilih jalur pemanfaatan.');
    expect(cekLangkah3(draftLengkap()), isNull);
  });

  test('DraftBatch.dariBatch mengubah waktu UTC dari backend ke waktu HP, saatnya tetap sama', () {
    final waktuUtc = DateTime.utc(2026, 12, 23, 6);
    final draft = DraftBatch.dariBatch(batchDummy.first.copyWith(waktuDihasilkan: waktuUtc));
    expect(draft.waktuDihasilkan.isUtc, isFalse);
    expect(draft.waktuDihasilkan.isAtSameMomentAs(waktuUtc), isTrue);
  });

  test('DraftBatch.dariBatch menyalin isian batch untuk mode perbaiki', () {
    final batch = batchDummy.firstWhere((b) => b.kode == 'BR-2611-009');
    final draft = DraftBatch.dariBatch(batch);
    expect(draft.kategoriId, batch.kategoriId);
    expect(draft.namaMaterial, batch.namaMaterial);
    expect(draft.beratKg, batch.beratKg);
    expect(draft.jalurId, batch.jalurId);
    expect(draft.kondisi, batch.kondisi.toSet());
    expect(draft.jumlahFoto, batch.jumlahFoto);
    expect(draft.metode, batch.metode);
    // Kondisi di draft adalah salinan, jadi mengubahnya tidak mengubah batch asli
    draft.kondisi.add('Ada kemasan');
    expect(batch.kondisi, isNot(contains('Ada kemasan')));
  });

  test('adaKondisiBerisiko benar kalau ada kondisi tercampur minyak atau kemasan', () {
    expect(draftLengkap().adaKondisiBerisiko, isFalse);
    expect((draftLengkap()..kondisi = {'Sudah terpilah', 'Ada kemasan'}).adaKondisiBerisiko, isTrue);
  });

  group('berat', () {
    test('beratDariTeks menerima koma dan membulatkan ke 0,1 kg', () {
      expect(beratDariTeks('12,34'), 12.3);
      expect(beratDariTeks('8'), 8);
      expect(beratDariTeks(''), isNull);
      expect(beratDariTeks('delapan'), isNull);
    });

    test('ubahBerat menambah/mengurangi 0,5 kg dan tetap dalam batas', () {
      expect(ubahBerat(null, 0.5), 0.5);
      expect(ubahBerat(2, 0.5), 2.5);
      expect(ubahBerat(0.5, -0.5), minBeratKg);
      expect(ubahBerat(499.8, 0.5), maksBeratKg);
    });
  });

  test('metode bawaan form adalah Diambil pengolah', () {
    expect(DraftBatch().metode, MetodeSerah.diambilPengolah);
  });
}
