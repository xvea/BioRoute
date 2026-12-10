import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/logika/ringkasan_beranda.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ringkasanSumber (Dapur Sehat Purwokerto, MTR-001)', () {
    final ringkasan = ringkasanSumber(batchDummy.where((b) => b.sumberId == 'MTR-001'));

    test('total diterima hanya menghitung batch yang sudah ditimbang', () {
      // BR-2611-001 Selesai 11,5 kg + BR-2611-004 Diproses 19 kg
      expect(ringkasan.totalDiterimaKg, 30.5);
      expect(ringkasan.diterimaPerJalurKg, {'JLR-01': 11.5, 'JLR-02': 19.0});
    });

    test('batch aktif = batch yang masih berjalan, terbaru di atas', () {
      expect(ringkasan.aktif.map((b) => b.kode), ['BR-2611-011', 'BR-2611-009', 'BR-2611-006', 'BR-2611-004']);
    });

    test('batch perlu revisi dipisahkan', () {
      expect(ringkasan.perluRevisi.map((b) => b.kode), ['BR-2611-009']);
    });

    test('tanpa batch semua angka nol', () {
      final kosong = ringkasanSumber([]);
      expect(kosong.totalDiterimaKg, 0);
      expect(kosong.diterimaPerJalurKg, isEmpty);
      expect(kosong.aktif, isEmpty);
    });
  });

  group('ringkasanPengolah', () {
    test('Rumah Maggot Banyumas (MTR-102): total diterima, dalam proses, dan tersedia', () {
      final ringkasan = ringkasanPengolah(batchDummy.where((b) => b.pengolahId == 'MTR-102'));
      // BR-2611-002 Selesai 8 kg + BR-2611-004 Diproses 19 kg
      expect(ringkasan.totalDiterimaKg, 27);
      expect(ringkasan.dalamProsesKg, 19);
      expect(ringkasan.dalamProses.map((b) => b.kode), ['BR-2611-004']);
      expect(ringkasan.jumlahTersedia, 1);
      expect(ringkasan.jadwal, isEmpty);
    });

    test('jadwal diurutkan dari jadwal serah terima paling dekat', () {
      final dasar = batchDummy.firstWhere((b) => b.kode == 'BR-2611-006');
      final nanti = dasar.copyWith(jadwalSerah: DateTime.utc(2026, 11, 20));
      final segera = dasar.copyWith(jadwalSerah: DateTime.utc(2026, 11, 16));
      final selesai = dasar.copyWith(status: StatusBatch.selesai);
      final ringkasan = ringkasanPengolah([nanti, selesai, segera]);
      expect(ringkasan.jadwal.map((b) => b.jadwalSerah), [DateTime.utc(2026, 11, 16), DateTime.utc(2026, 11, 20)]);
    });
  });

  group('salamWaktu (jam WIB)', () {
    // Jam UTC = jam WIB − 7
    test('pagi, siang, sore, malam', () {
      expect(salamWaktu(DateTime.utc(2026, 12, 10, 0)), 'Selamat pagi'); // 07.00 WIB
      expect(salamWaktu(DateTime.utc(2026, 12, 10, 4)), 'Selamat siang'); // 11.00 WIB
      expect(salamWaktu(DateTime.utc(2026, 12, 10, 8)), 'Selamat sore'); // 15.00 WIB
      expect(salamWaktu(DateTime.utc(2026, 12, 10, 11)), 'Selamat malam'); // 18.00 WIB
      expect(salamWaktu(DateTime.utc(2026, 12, 9, 20)), 'Selamat malam'); // 03.00 WIB
    });

    test('batas jam: 04.00 sudah pagi, 10.59 masih pagi', () {
      expect(salamWaktu(DateTime.utc(2026, 12, 9, 21)), 'Selamat pagi'); // 04.00 WIB
      expect(salamWaktu(DateTime.utc(2026, 12, 10, 3, 59)), 'Selamat pagi'); // 10.59 WIB
    });
  });

  test('namaDepan mengambil kata pertama', () {
    expect(namaDepan('Budi Santoso'), 'Budi');
    expect(namaDepan('  Rina  Marlina '), 'Rina');
  });
}
