import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/logika/penerimaan.dart';
import 'package:bioroute/model/batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

Batch ambil(String kode) => batchDummy.firstWhere((b) => b.kode == kode);

void main() {
  group('tab penerimaan', () {
    test('Terjadwal diurutkan dari jadwal paling awal', () {
      final daftar = [
        ambil('BR-2611-006').copyWith(jadwalSerah: DateTime.parse('2026-11-16T09:00:00+07:00')),
        ambil('BR-2611-008')
            .copyWith(status: StatusBatch.dijadwalkan, jadwalSerah: DateTime.parse('2026-11-15T13:00:00+07:00')),
        ambil('BR-2611-005'),
      ];
      final hasil = saringPenerimaan(daftar, TahapPenerimaan.terjadwal);
      expect(hasil.map((b) => b.kode), ['BR-2611-008', 'BR-2611-006']);
    });

    test('Selesai diurutkan dari yang terbaru', () {
      final hasil = saringPenerimaan(batchDummy, TahapPenerimaan.selesai);
      expect(hasil.map((b) => b.kode), ['BR-2611-003', 'BR-2611-002', 'BR-2611-001']);
    });

    test('hitungPerTahap menghitung setiap tab, termasuk yang kosong', () {
      final milikPengolah = batchDummy.where((b) => b.pengolahId == 'MTR-101');
      expect(hitungPerTahap(milikPengolah), {
        TahapPenerimaan.terjadwal: 1,
        TahapPenerimaan.diTujuan: 1,
        TahapPenerimaan.diproses: 0,
        TahapPenerimaan.selesai: 1,
      });
    });

    test('tab awal = tab berjalan pertama yang ada isinya', () {
      expect(tahapAwal({TahapPenerimaan.terjadwal: 0, TahapPenerimaan.diTujuan: 2}), TahapPenerimaan.diTujuan);
      expect(tahapAwal({TahapPenerimaan.diproses: 1, TahapPenerimaan.selesai: 4}), TahapPenerimaan.diproses);
    });

    test('tab awal = Terjadwal kalau semua tab berjalan kosong (Selesai tidak dipilih otomatis)', () {
      expect(tahapAwal({TahapPenerimaan.selesai: 3}), TahapPenerimaan.terjadwal);
      expect(tahapAwal({}), TahapPenerimaan.terjadwal);
    });
  });

  group('kondisi saat tiba', () {
    test('memilih kondisi bermasalah melepas "Sesuai kriteria"', () {
      final hasil = ubahKondisiTiba({kondisiSesuai}, 'Terlalu basah', pilih: true);
      expect(hasil, {'Terlalu basah'});
    });

    test('memilih "Sesuai kriteria" melepas semua kondisi bermasalah', () {
      final hasil = ubahKondisiTiba({'Terlalu basah', 'Wadah rusak'}, kondisiSesuai, pilih: true);
      expect(hasil, {kondisiSesuai});
    });

    test('beberapa kondisi bermasalah boleh dipilih bersamaan', () {
      final hasil = ubahKondisiTiba({'Terlalu basah'}, 'Wadah rusak', pilih: true);
      expect(hasil, {'Terlalu basah', 'Wadah rusak'});
    });

    test('melepas pilihan tidak mengubah pilihan lain, dan pilihan lama tidak diubah langsung', () {
      final lama = {'Terlalu basah', 'Wadah rusak'};
      final hasil = ubahKondisiTiba(lama, 'Wadah rusak', pilih: false);
      expect(hasil, {'Terlalu basah'});
      expect(lama, {'Terlalu basah', 'Wadah rusak'});
    });

    test('cekKondisiTiba: minimal satu kondisi', () {
      expect(cekKondisiTiba({}), 'Pilih minimal satu kondisi material saat tiba.');
      expect(cekKondisiTiba({kondisiSesuai}), isNull);
    });

    test('urutKondisiTiba mengikuti urutan pilihan di layar', () {
      expect(urutKondisiTiba({'Wadah rusak', 'Ada kontaminasi'}), ['Ada kontaminasi', 'Wadah rusak']);
    });
  });

  group('selisih timbangan', () {
    test('lebih ringan dari laporan, masih dalam toleransi', () {
      final info = hitungInfoSelisih(laporanKg: 8, diterimaKg: 7.6, toleransiKg: 2.5)!;
      expect(info.persen, closeTo(-5, 0.0001));
      expect(info.lewatToleransi, isFalse);
      expect(teksSelisih(info), 'Lebih ringan 0,4 kg dari laporan sumber (-5%)');
    });

    test('lebih berat dari laporan', () {
      final info = hitungInfoSelisih(laporanKg: 8, diterimaKg: 8.5, toleransiKg: 2.5)!;
      expect(teksSelisih(info), 'Lebih berat 0,5 kg dari laporan sumber (+6,3%)');
    });

    test('selisih di atas toleransi ditandai', () {
      final info = hitungInfoSelisih(laporanKg: 10, diterimaKg: 6, toleransiKg: 2.5)!;
      expect(info.lewatToleransi, isTrue);
      expect(teksSelisih(info), 'Lebih ringan 4 kg dari laporan sumber (-40%)');
    });

    test('selisih yang sama persis dengan toleransi masih wajar (sama dengan web)', () {
      expect(hitungInfoSelisih(laporanKg: 10, diterimaKg: 7.5, toleransiKg: 2.5)!.lewatToleransi, isFalse);
      expect(hitungInfoSelisih(laporanKg: 10, diterimaKg: 12.5, toleransiKg: 2.5)!.lewatToleransi, isFalse);
    });

    test('selisih kurang dari 0,05 kg dianggap sama', () {
      final info = hitungInfoSelisih(laporanKg: 8, diterimaKg: 8.02, toleransiKg: 2.5)!;
      expect(teksSelisih(info), 'Sama dengan laporan sumber');
    });

    test('berat belum diisi atau tidak masuk akal → tidak ada info', () {
      expect(hitungInfoSelisih(laporanKg: 8, diterimaKg: null, toleransiKg: 2.5), isNull);
      expect(hitungInfoSelisih(laporanKg: 8, diterimaKg: 0, toleransiKg: 2.5), isNull);
      expect(hitungInfoSelisih(laporanKg: 0, diterimaKg: 5, toleransiKg: 2.5), isNull);
    });
  });

  group('tahap proses', () {
    test('tahap dari status batch', () {
      expect(tahapProsesDari(StatusBatch.diterima), TahapProses.antre);
      expect(tahapProsesDari(StatusBatch.diproses), TahapProses.diproses);
      expect(tahapProsesDari(StatusBatch.selesai), TahapProses.selesai);
      expect(tahapProsesDari(StatusBatch.dijadwalkan), isNull);
    });

    test('tahap tidak bisa mundur', () {
      expect(bolehPilihTahap(TahapProses.diproses, TahapProses.antre), isFalse);
      expect(bolehPilihTahap(TahapProses.diproses, TahapProses.diproses), isTrue);
      expect(bolehPilihTahap(TahapProses.antre, TahapProses.selesai), isTrue);
    });

    test('waktu setiap tahap diambil dari riwayat', () {
      final batch = ambil('BR-2611-004');
      expect(waktuTahapProses(batch, TahapProses.antre), DateTime.parse('2026-11-10T08:30:00+07:00'));
      expect(waktuTahapProses(batch, TahapProses.diproses), DateTime.parse('2026-11-10T10:00:00+07:00'));
      expect(waktuTahapProses(batch, TahapProses.selesai), isNull);
    });
  });

  group('cekBeratHasil', () {
    test('boleh kosong', () {
      expect(cekBeratHasil('', 19), isNull);
      expect(cekBeratHasil(null, 19), isNull);
    });

    test('harus angka lebih dari 0', () {
      expect(cekBeratHasil('dua', 19), 'Berat hasil harus berupa angka.');
      expect(cekBeratHasil('0', 19), 'Berat hasil harus lebih dari 0 kg.');
    });

    test('tidak boleh lebih dari berat diterima', () {
      expect(cekBeratHasil('19,5', 19), 'Berat hasil tidak boleh lebih dari berat diterima (19 kg).');
      expect(cekBeratHasil('19', 19), isNull);
      expect(cekBeratHasil('4,5', 19), isNull);
    });
  });
}
