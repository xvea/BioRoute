import 'package:bioroute/logika/validasi_akun.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('cekWajib', () {
    test('kosong atau spasi → pesan memakai label', () {
      expect(cekWajib('', 'Alamat'), 'Alamat wajib diisi.');
      expect(cekWajib('   ', 'Alamat'), 'Alamat wajib diisi.');
      expect(cekWajib(null, 'Alamat'), 'Alamat wajib diisi.');
      expect(cekWajib('Jl. Contoh', 'Alamat'), isNull);
    });
  });

  group('cekNamaUsaha', () {
    test('wajib dan minimal 3 karakter', () {
      expect(cekNamaUsaha(''), 'Nama usaha wajib diisi.');
      expect(cekNamaUsaha(' AB '), 'Nama usaha minimal 3 karakter.');
      expect(cekNamaUsaha('Warung Tono'), isNull);
    });
  });

  group('cekEmail', () {
    test('wajib dan berformat nama@domain.xx', () {
      expect(cekEmail(''), 'Email wajib diisi.');
      expect(cekEmail('tono'), 'Format email tidak valid.');
      expect(cekEmail('tono@warung'), 'Format email tidak valid.');
      expect(cekEmail('to no@warung.id'), 'Format email tidak valid.');
      expect(cekEmail(' tono@warung.id '), isNull);
    });
  });

  group('cekTelepon', () {
    test('wajib diisi dan hanya angka, spasi, tanda hubung, atau + di depan', () {
      expect(cekTelepon(''), 'Nomor telepon wajib diisi.');
      expect(cekTelepon('0812-abc'), 'Nomor telepon hanya boleh berisi angka.');
    });

    test('nomor HP Indonesia 10–14 digit yang diawali 08 atau 62', () {
      expect(cekTelepon('0812-3456-7890'), isNull);
      expect(cekTelepon('+62 812 3456 7890'), isNull);
      expect(cekTelepon('6281234567890'), isNull);
      expect(cekTelepon('0281-123456'), startsWith('Nomor telepon tidak valid'));
      expect(cekTelepon('0812345'), startsWith('Nomor telepon tidak valid'));
      expect(cekTelepon('081234567890123'), startsWith('Nomor telepon tidak valid'));
    });
  });
}
