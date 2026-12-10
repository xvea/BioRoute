import 'package:bioroute/logika/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatAngka', () {
    test('bilangan bulat tanpa koma', () {
      expect(formatAngka(12), '12');
      expect(formatAngka(12.0), '12');
      expect(formatAngka(0), '0');
    });

    test('koma desimal dan dibulatkan ke 1 angka di belakang koma', () {
      expect(formatAngka(7.6), '7,6');
      expect(formatAngka(7.56), '7,6');
      expect(formatAngka(7.54), '7,5');
      expect(formatAngka(2.95), '3');
    });

    test('titik pemisah ribuan', () {
      expect(formatAngka(1234.5), '1.234,5');
      expect(formatAngka(1000000), '1.000.000');
      expect(formatAngka(999), '999');
    });

    test('bilangan negatif', () {
      expect(formatAngka(-2.5), '-2,5');
      expect(formatAngka(-1500), '-1.500');
      expect(formatAngka(-0.04), '0');
    });
  });

  group('formatKg dan formatSelisihKg', () {
    test('menambahkan satuan kg dan strip untuk null', () {
      expect(formatKg(11.5), '11,5 kg');
      expect(formatKg(null), tandaKosong);
    });

    test('selisih positif diberi tanda plus, nol tanpa tanda', () {
      expect(formatSelisihKg(0.5), '+0,5 kg');
      expect(formatSelisihKg(-2), '-2 kg');
      expect(formatSelisihKg(0), '0 kg');
      expect(formatSelisihKg(0.01), '0 kg');
    });
  });

  group('tanggal dan jam (selalu WIB)', () {
    // 01.30 UTC = 08.30 WIB
    final waktu = DateTime.utc(2026, 11, 2, 1, 30);

    test('formatTanggal memakai nama bulan Indonesia', () {
      expect(formatTanggal(waktu), '02 Nov 2026');
      expect(formatTanggal(DateTime.utc(2026, 8, 17, 3)), '17 Agu 2026');
      expect(formatTanggal(null), tandaKosong);
    });

    test('formatJam memakai titik dan WIB', () {
      expect(formatJam(waktu), '08.30');
      expect(formatJam(null), tandaKosong);
    });

    test('formatTanggalJam dan formatTanggalSingkat', () {
      expect(formatTanggalJam(waktu), '02 Nov 2026, 08.30 WIB');
      expect(formatTanggalSingkat(waktu), '2 Nov, 08.30');
      expect(formatTanggalJam(null), tandaKosong);
    });

    test('pergantian hari mengikuti WIB, bukan UTC', () {
      // 20.00 UTC tanggal 30 = 03.00 WIB tanggal 1 bulan berikutnya
      final malam = DateTime.utc(2026, 11, 30, 20);
      expect(formatTanggal(malam), '01 Des 2026');
    });

    test('waktu dengan zona +07:00 dari data dummy tetap benar', () {
      expect(formatTanggalJam(DateTime.parse('2026-11-02T08:30:00+07:00')), '02 Nov 2026, 08.30 WIB');
    });
  });
}
