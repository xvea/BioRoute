import 'package:bioroute/model/batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';

Batch contohBatch() {
  return Batch(
    kode: 'BR-2611-099',
    sumberId: 'MTR-001',
    kategoriId: 'KAT-01',
    jalurId: 'JLR-01',
    namaMaterial: 'Sisa sayur',
    beratKg: 10,
    metode: MetodeSerah.diambilPengolah,
    status: StatusBatch.perluRevisi,
    alasan: 'Foto timbangan tidak jelas.',
    diajukanPada: DateTime.parse('2026-11-20T08:00:00+07:00'),
    riwayat: [
      RiwayatBatch(waktu: DateTime.parse('2026-11-20T08:00:00+07:00'), keterangan: 'Diajukan oleh mitra sumber'),
    ],
  );
}

void main() {
  group('Batch.copyWith', () {
    test('mengganti kolom yang diminta tanpa mengubah kolom lain', () {
      final lama = contohBatch();
      final baru = lama.copyWith(status: StatusBatch.diajukan, beratKg: 12);

      expect(baru.status, StatusBatch.diajukan);
      expect(baru.beratKg, 12);
      expect(baru.kode, lama.kode);
      expect(baru.namaMaterial, lama.namaMaterial);
      expect(baru.alasan, lama.alasan);
    });

    test('tidak mengubah batch lama', () {
      final lama = contohBatch();
      lama.copyWith(status: StatusBatch.ditolak);

      expect(lama.status, StatusBatch.perluRevisi);
    });

    test('kolom yang boleh kosong bisa sengaja dikosongkan dengan null', () {
      final baru = contohBatch().copyWith(alasan: null);

      expect(baru.alasan, isNull);
    });

    test('kolom yang boleh kosong tetap sama kalau tidak disebut', () {
      final baru = contohBatch().copyWith(status: StatusBatch.diajukan);

      expect(baru.alasan, 'Foto timbangan tidak jelas.');
      expect(baru.beratDiterimaKg, isNull);
    });

    test('berat boleh diisi angka bulat (int) dan disimpan sebagai double', () {
      final baru = contohBatch().copyWith(beratDiterimaKg: 11, beratHasilKg: 4);

      expect(baru.beratDiterimaKg, 11.0);
      expect(baru.beratHasilKg, 4.0);
    });
  });

  group('Batch.tambahRiwayat', () {
    test('menambah satu baris di akhir dan tidak mengubah riwayat lama', () {
      final lama = contohBatch();
      final waktu = DateTime.parse('2026-11-20T09:00:00+07:00');
      final baru = lama.tambahRiwayat(waktu, 'Diperbaiki mitra sumber');

      expect(baru.riwayat, hasLength(2));
      expect(baru.riwayat.last.keterangan, 'Diperbaiki mitra sumber');
      expect(baru.riwayat.last.waktu, waktu);
      expect(lama.riwayat, hasLength(1));
    });
  });

  group('label status', () {
    test('sama dengan istilah di web admin', () {
      expect(StatusBatch.values.map((s) => s.label), [
        'Diajukan',
        'Perlu revisi',
        'Tersedia',
        'Dijadwalkan',
        'Diterima di tujuan',
        'Diproses',
        'Selesai',
        'Ditolak',
      ]);
      expect(StatusVerifikasi.values.map((s) => s.label), ['Menunggu', 'Terverifikasi', 'Ditolak']);
      expect(MetodeSerah.values.map((m) => m.label), ['Diambil pengolah', 'Diantar sumber']);
    });
  });
}
