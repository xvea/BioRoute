import 'package:bioroute/model/mitra.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

Mitra mitraBernama(String nama, {StatusVerifikasi status = StatusVerifikasi.terverifikasi}) {
  return Mitra(
    id: 'MTR-999',
    nama: nama,
    peran: PeranMitra.sumber,
    penanggungJawab: 'Uji',
    telepon: '0800',
    email: 'uji@contoh.id',
    alamat: 'Jl. Uji',
    kecamatan: 'Purwokerto Utara',
    statusVerifikasi: status,
    diajukanPada: DateTime.parse('2026-11-01T08:00:00+07:00'),
  );
}

void main() {
  group('Mitra.inisial', () {
    test('mengambil huruf pertama dari dua kata pertama', () {
      expect(mitraBernama('Dapur Sehat Purwokerto').inisial, 'DS');
    });

    test('nama satu kata menjadi satu huruf kapital', () {
      expect(mitraBernama('warung').inisial, 'W');
    });

    test('spasi berlebih diabaikan', () {
      expect(mitraBernama('  Rumah   Maggot ').inisial, 'RM');
    });

    test('nama kosong menjadi tanda tanya', () {
      expect(mitraBernama('   ').inisial, '?');
    });
  });

  test('terverifikasi hanya benar untuk status Terverifikasi', () {
    expect(mitraBernama('A').terverifikasi, isTrue);
    expect(mitraBernama('A', status: StatusVerifikasi.menunggu).terverifikasi, isFalse);
    expect(mitraBernama('A', status: StatusVerifikasi.ditolak).terverifikasi, isFalse);
  });
}
