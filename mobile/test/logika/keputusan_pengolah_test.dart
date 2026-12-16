import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/logika/keputusan_pengolah.dart';
import 'package:bioroute/logika/validasi.dart';
import 'package:bioroute/model/batch.dart';
import 'package:flutter_test/flutter_test.dart';

Batch ambil(String kode) => batchDummy.firstWhere((b) => b.kode == kode);

void main() {
  group('waktu ditawarkan dan batas tinjau', () {
    test('waktu ditawarkan diambil dari riwayat persetujuan admin', () {
      expect(waktuDitawarkan(ambil('BR-2611-008')), DateTime.parse('2026-11-16T08:10:00+07:00'));
    });

    test('tanpa riwayat persetujuan admin, dipakai waktu pengajuan', () {
      expect(waktuDitawarkan(ambil('BR-2611-010')), DateTime.parse('2026-11-17T07:20:00+07:00'));
    });

    test('batas tinjau = waktu ditawarkan + batas jam dari parameter admin', () {
      expect(batasTinjau(ambil('BR-2611-008'), 12), DateTime.parse('2026-11-16T20:10:00+07:00'));
    });
  });

  group('saringTersedia', () {
    final daftar = [ambil('BR-2611-012'), ambil('BR-2611-008'), ambil('BR-2611-010')];
    String sumber(Batch b) => switch (b.sumberId) {
      'MTR-002' => 'Katering Berkah Ibu Purwokerto Utara',
      'MTR-003' => 'Warung Bu Slamet Purwokerto Timur',
      _ => '',
    };

    test('tanpa saringan: semua batch, yang paling lama ditawarkan di atas', () {
      final hasil = saringTersedia(daftar);
      expect(hasil.map((b) => b.kode), ['BR-2611-008', 'BR-2611-010', 'BR-2611-012']);
    });

    test('saringan kategori', () {
      final hasil = saringTersedia(daftar, kategoriId: 'KAT-02');
      expect(hasil.map((b) => b.kode), ['BR-2611-008', 'BR-2611-012']);
    });

    test('kata kunci cocok ke nama material tanpa membedakan huruf besar', () {
      expect(saringTersedia(daftar, kueri: 'AMPAS').map((b) => b.kode), ['BR-2611-008', 'BR-2611-012']);
    });

    test('kata kunci cocok ke kode batch', () {
      expect(saringTersedia(daftar, kueri: '2611-010').map((b) => b.kode), ['BR-2611-010']);
    });

    test('kata kunci cocok ke nama sumber dan kecamatan', () {
      expect(saringTersedia(daftar, kueri: 'slamet', teksSumber: sumber).map((b) => b.kode), ['BR-2611-010']);
      expect(saringTersedia(daftar, kueri: 'timur', teksSumber: sumber).map((b) => b.kode), ['BR-2611-010']);
    });

    test('kategori dan kata kunci dipakai bersamaan', () {
      expect(saringTersedia(daftar, kategoriId: 'KAT-01', kueri: 'ampas'), isEmpty);
    });

    test('kata kunci berisi spasi saja dianggap kosong', () {
      expect(saringTersedia(daftar, kueri: '   '), hasLength(3));
    });
  });

  test('hitungPerKategori menghitung batch per id kategori', () {
    final hasil = hitungPerKategori([ambil('BR-2611-012'), ambil('BR-2611-008'), ambil('BR-2611-010')]);
    expect(hasil, {'KAT-02': 2, 'KAT-01': 1});
    expect(hitungPerKategori([]), isEmpty);
  });

  group('jadwal serah terima', () {
    test('jadwal awal = besok jam 09.00', () {
      expect(jadwalAwal(DateTime(2026, 12, 10, 15, 30)), DateTime(2026, 12, 11, 9));
    });

    test('jadwal awal di akhir tahun pindah ke 1 Januari', () {
      expect(jadwalAwal(DateTime(2026, 12, 31, 20)), DateTime(2027, 1, 1, 9));
    });

    test('gabungWaktu memakai tanggal dari satu waktu dan jam dari pilihan jam', () {
      expect(gabungWaktu(DateTime(2026, 12, 12, 9, 15), jam: 14, menit: 30), DateTime(2026, 12, 12, 14, 30));
    });

    test('cekJadwal: waktu yang sudah lewat ditolak', () {
      final sekarang = DateTime(2026, 12, 10, 10);
      expect(cekJadwal(DateTime(2026, 12, 10, 9, 59), sekarang), 'Jadwal tidak boleh di waktu yang sudah lewat.');
    });

    test('cekJadwal: tepat sekarang dan sampai 7 hari ke depan boleh', () {
      final sekarang = DateTime(2026, 12, 10, 10);
      expect(cekJadwal(sekarang, sekarang), isNull);
      expect(cekJadwal(DateTime(2026, 12, 17, 10), sekarang), isNull);
    });

    test('cekJadwal: lebih dari 7 hari ditolak', () {
      final sekarang = DateTime(2026, 12, 10, 10);
      expect(cekJadwal(DateTime(2026, 12, 17, 10, 1), sekarang), 'Jadwal paling lambat 7 hari dari sekarang.');
    });
  });

  test('semua contoh alasan tindak lanjut lolos aturan alasan (minimal 10 karakter)', () {
    for (final pilihan in TindakLanjut.values) {
      expect(pilihan.contohAlasan, isNotEmpty);
      for (final alasan in pilihan.contohAlasan) {
        expect(cekAlasan(alasan), isNull, reason: alasan);
      }
    }
  });
}
