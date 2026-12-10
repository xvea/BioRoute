import 'package:bioroute/logika/validasi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cekAlasan', () {
    test('kosong atau hanya spasi → wajib diisi', () {
      expect(cekAlasan(''), 'Alasan wajib diisi.');
      expect(cekAlasan('   '), 'Alasan wajib diisi.');
      expect(cekAlasan(null), 'Alasan wajib diisi.');
    });

    test('kurang dari 10 karakter (setelah spasi tepi dibuang) → terlalu pendek', () {
      expect(cekAlasan('Kotor'), 'Alasan minimal 10 karakter.');
      expect(cekAlasan('   123456789   '), 'Alasan minimal 10 karakter.');
    });

    test('10 karakter atau lebih → benar', () {
      expect(cekAlasan('1234567890'), isNull);
      expect(cekAlasan('Material tercampur plastik.'), isNull);
    });
  });

  group('ubahKeAngka', () {
    test('menerima titik dan koma desimal', () {
      expect(ubahKeAngka('2.5'), 2.5);
      expect(ubahKeAngka('2,5'), 2.5);
      expect(ubahKeAngka(' 12 '), 12);
    });

    test('kosong atau bukan angka → null', () {
      expect(ubahKeAngka(''), isNull);
      expect(ubahKeAngka(null), isNull);
      expect(ubahKeAngka('dua'), isNull);
      expect(ubahKeAngka('2,5,1'), isNull);
    });
  });

  group('cekBerat', () {
    test('wajib diisi kecuali opsional', () {
      expect(cekBerat(''), 'Berat wajib diisi.');
      expect(cekBerat('', wajib: false), isNull);
    });

    test('harus angka lebih dari 0 dan tidak melebihi batas', () {
      expect(cekBerat('abc'), 'Berat harus berupa angka.');
      expect(cekBerat('0'), 'Berat harus lebih dari 0 kg.');
      expect(cekBerat('-3'), 'Berat harus lebih dari 0 kg.');
      expect(cekBerat('1001'), 'Berat paling besar 1000 kg.');
      expect(cekBerat('12', maksimal: 10), 'Berat paling besar 10 kg.');
    });

    test('angka yang benar → null', () {
      expect(cekBerat('12,5'), isNull);
      expect(cekBerat('1000'), isNull);
    });
  });
}
