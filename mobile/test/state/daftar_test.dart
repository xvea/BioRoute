import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:flutter_test/flutter_test.dart';

final sekarang = DateTime.parse('2026-12-10T09:00:00+07:00');

HasilAksi daftarSumber(
  BioRouteState state, {
  String email = 'tono@warungtono.id',
  List<String> kategoriIds = const ['KAT-01'],
  String nama = 'Warung Tono',
}) {
  return state.daftar(
    peran: PeranMitra.sumber,
    nama: nama,
    penanggungJawab: 'Tono',
    telepon: '0812-0000-0000',
    email: email,
    alamat: 'Jl. Contoh No. 1',
    kecamatan: 'Purwokerto Timur',
    kategoriIds: kategoriIds,
    estimasiKgPerHari: 5,
  );
}

HasilAksi daftarPengolah(BioRouteState state, {String? jalurId = 'JLR-02'}) {
  return state.daftar(
    peran: PeranMitra.pengolah,
    nama: 'Maggot Jaya',
    penanggungJawab: 'Sari',
    telepon: '0813-0000-0000',
    email: 'sari@maggotjaya.id',
    alamat: 'Jl. Contoh No. 2',
    kecamatan: 'Sokaraja',
    jalurId: jalurId,
    kapasitasKgPerHari: 50,
    kategoriIds: const ['KAT-01'],
  );
}

void main() {
  group('daftar akun mitra', () {
    test('akun sumber baru berstatus Menunggu dengan id lanjutan MTR-00x', () {
      final state = BioRouteState(jam: () => sekarang);
      final jumlahAwal = state.semuaMitra.length;

      final hasil = daftarSumber(state, email: '  TONO@WarungTono.id ');

      expect(hasil.berhasil, isTrue);
      expect(state.semuaMitra.length, jumlahAwal + 1);
      final baru = state.semuaMitra.last;
      expect(baru.id, 'MTR-007');
      expect(baru.email, 'tono@warungtono.id');
      expect(baru.statusVerifikasi, StatusVerifikasi.menunggu);
      expect(baru.diajukanPada, sekarang);
      expect(baru.kategoriIds, ['KAT-01']);
      expect(state.sudahMasuk, isFalse);
    });

    test('akun pengolah baru memakai id MTR-1xx dan tidak menyimpan kategori', () {
      final state = BioRouteState(jam: () => sekarang);
      expect(daftarPengolah(state).berhasil, isTrue);
      final baru = state.semuaMitra.last;
      expect(baru.id, 'MTR-105');
      expect(baru.jalurId, 'JLR-02');
      expect(baru.kategoriIds, isEmpty);
    });

    test('kalau belum ada mitra sama sekali, id pertama MTR-001 (sumber) dan MTR-101 (pengolah)', () {
      final state = BioRouteState(mitra: [], jam: () => sekarang);
      daftarSumber(state);
      daftarPengolah(state);
      expect(state.semuaMitra.map((m) => m.id), ['MTR-001', 'MTR-101']);
    });

    test('akun yang baru daftar belum bisa masuk sampai diverifikasi admin', () {
      final state = BioRouteState(jam: () => sekarang);
      daftarSumber(state);
      expect(state.masuk('tono@warungtono.id', kataSandiDemo).pesanError, contains('menunggu verifikasi'));
    });

    test('email yang sudah dipakai ditolak', () {
      final state = BioRouteState(jam: () => sekarang);
      expect(daftarSumber(state, email: 'rina@dapursehat.id').pesanError, startsWith('Email sudah terdaftar'));
    });

    test('isian kosong, email tanpa @, kategori atau jalur kosong ditolak', () {
      final state = BioRouteState(jam: () => sekarang);
      final jumlahAwal = state.semuaMitra.length;
      expect(daftarSumber(state, nama: '   ').pesanError, 'Semua isian wajib diisi.');
      expect(daftarSumber(state, email: 'tono.id').pesanError, 'Format email tidak valid.');
      expect(daftarSumber(state, kategoriIds: []).pesanError, 'Pilih minimal satu kategori material.');
      expect(daftarSumber(state, kategoriIds: ['KAT-99']).pesanError, 'Pilih minimal satu kategori material.');
      expect(daftarPengolah(state, jalurId: null).pesanError, 'Pilih jalur pemanfaatan yang dilayani.');
      expect(state.semuaMitra.length, jumlahAwal);
    });
  });
}
