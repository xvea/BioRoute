import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/model/master_data.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:flutter_test/flutter_test.dart';

// Jam palsu: 10 Des 2026 09.00 WIB, supaya kode batch dan riwayat selalu sama setiap test dijalankan.
final sekarang = DateTime.parse('2026-12-10T09:00:00+07:00');

BioRouteState stateBaru({List<KategoriMaterial>? kategori}) => BioRouteState(jam: () => sekarang, kategori: kategori);

// Akun demo dari data dummy
const emailRina = 'rina@dapursehat.id'; // Mitra Sumber MTR-001
const emailBudi = 'budi@rumahmaggot.id'; // Mitra Pengolah MTR-102 (BSF / Maggot)
const emailAgus = 'agus@kompostani.id'; // Mitra Pengolah MTR-101 (Kompos)

Future<BioRouteState> masukSebagai(String email) async {
  final state = stateBaru();
  expect((await state.masuk(email, kataSandiDemo)).berhasil, isTrue);
  return state;
}

Future<HasilAksi> ajukanContoh(BioRouteState state, {String kategoriId = 'KAT-01', double beratKg = 8}) {
  return state.ajukanBatch(
    kategoriId: kategoriId,
    jalurId: 'JLR-01',
    namaMaterial: '  Sisa sayur pasar pagi  ',
    beratKg: beratKg,
    metode: MetodeSerah.diambilPengolah,
    jumlahFoto: 2,
    kondisi: ['Sudah terpilah'],
    catatan: '   ',
  );
}

void main() {
  group('masuk dan keluar', () {
    test('akun terverifikasi bisa masuk, email tidak peka huruf besar dan spasi', () async {
      final state = stateBaru();
      var diberitahu = 0;
      state.addListener(() => diberitahu++);

      final hasil = await state.masuk('  RINA@dapursehat.id ', kataSandiDemo);

      expect(hasil.berhasil, isTrue);
      expect(state.pengguna?.id, 'MTR-001');
      expect(state.sudahMasuk, isTrue);
      expect(diberitahu, 1);
    });

    test('isian kosong, email tidak dikenal, atau sandi salah ditolak', () async {
      final state = stateBaru();
      expect((await state.masuk('', 'x')).pesanError, 'Email wajib diisi.');
      expect((await state.masuk(emailRina, '')).pesanError, 'Kata sandi wajib diisi.');
      expect((await state.masuk('siapa@contoh.id', kataSandiDemo)).pesanError, 'Email atau kata sandi salah.');
      expect((await state.masuk(emailRina, 'salah')).pesanError, 'Email atau kata sandi salah.');
      expect(state.sudahMasuk, isFalse);
    });

    test('akun menunggu verifikasi dan akun ditolak tidak bisa masuk', () async {
      final state = stateBaru();
      expect((await state.masuk('hendra@dapurorganik.id', kataSandiDemo)).pesanError, contains('menunggu verifikasi'));
      expect((await state.masuk('darmo@sederhanajaya.id', kataSandiDemo)).pesanError, startsWith('Pendaftaran akun ditolak'));
      expect(state.sudahMasuk, isFalse);
    });

    test('keluar mengosongkan pengguna', () async {
      final state = await masukSebagai(emailRina);
      state.keluar();
      expect(state.pengguna, isNull);
    });
  });

  group('daftar batch per peran', () {
    test('batchSaya hanya milik sumber yang masuk, terbaru di atas', () async {
      final state = await masukSebagai(emailRina);
      expect(state.batchSaya.map((b) => b.kode), [
        'BR-2611-011',
        'BR-2611-009',
        'BR-2611-006',
        'BR-2611-004',
        'BR-2611-001',
      ]);
    });

    test('batchTersedia dan batchPenerimaan milik pengolah yang masuk', () async {
      final budi = await masukSebagai(emailBudi);
      expect(budi.batchTersedia.map((b) => b.kode), ['BR-2611-008']);
      expect(budi.batchPenerimaan.map((b) => b.kode), ['BR-2611-004']);

      final agus = await masukSebagai(emailAgus);
      expect(agus.batchTersedia, isEmpty);
      expect(agus.batchPenerimaan.map((b) => b.kode), ['BR-2611-006', 'BR-2611-005']);
    });

    test('kategori nonaktif tidak muncul di kategoriAktif', () {
      final state = stateBaru(
        kategori: const [
          KategoriMaterial(id: 'KAT-01', nama: 'Aktif', contoh: '-'),
          KategoriMaterial(id: 'KAT-02', nama: 'Nonaktif', contoh: '-', aktif: false),
        ],
      );
      expect(state.kategoriAktif.map((k) => k.id), ['KAT-01']);
      expect(state.kategoriById('KAT-02')?.nama, 'Nonaktif');
    });
  });

  group('ajukanBatch', () {
    test('membuat batch Diajukan dengan kode bulan berjalan dan riwayat pertama', () async {
      final state = await masukSebagai(emailRina);
      final hasil = await ajukanContoh(state);

      expect(hasil.berhasil, isTrue);
      final batch = hasil.batch!;
      expect(batch.kode, 'BR-2612-001');
      expect(batch.status, StatusBatch.diajukan);
      expect(batch.sumberId, 'MTR-001');
      expect(batch.namaMaterial, 'Sisa sayur pasar pagi');
      expect(batch.catatan, isNull);
      expect(batch.diajukanPada, sekarang);
      expect(batch.riwayat.single.keterangan, 'Diajukan oleh mitra sumber');
      expect(state.batchSaya.first.kode, 'BR-2612-001');
    });

    test('nomor urut melanjutkan nomor terbesar di bulan yang sama', () async {
      final state = await masukSebagai(emailRina);
      await ajukanContoh(state);
      expect((await ajukanContoh(state)).batch!.kode, 'BR-2612-002');
    });

    test('hanya mitra sumber yang boleh mengajukan', () async {
      expect((await ajukanContoh(stateBaru())).berhasil, isFalse);
      expect((await ajukanContoh(await masukSebagai(emailBudi))).berhasil, isFalse);
    });

    test('kategori tidak ada atau berat tidak valid ditolak dan data tidak bertambah', () async {
      final state = await masukSebagai(emailRina);
      final jumlahAwal = state.semuaBatch.length;
      expect((await ajukanContoh(state, kategoriId: 'KAT-99')).pesanError, 'Kategori material tidak tersedia.');
      expect((await ajukanContoh(state, beratKg: 0)).pesanError, 'Berat harus lebih dari 0 kg.');
      expect(state.semuaBatch.length, jumlahAwal);
    });
  });

  group('perbaikiBatch', () {
    test('batch Perlu revisi diajukan ulang dan alasannya dihapus', () async {
      final state = await masukSebagai(emailRina);
      final hasil = await state.perbaikiBatch(
        'BR-2611-009',
        kategoriId: 'KAT-04',
        jalurId: 'JLR-01',
        namaMaterial: 'Campuran terpilah',
        beratKg: 5.5,
        metode: MetodeSerah.diantarSumber,
        jumlahFoto: 3,
      );

      expect(hasil.berhasil, isTrue);
      expect(hasil.batch!.status, StatusBatch.diajukan);
      expect(hasil.batch!.alasan, isNull);
      expect(hasil.batch!.beratKg, 5.5);
      expect(hasil.batch!.riwayat.last.keterangan, 'Diperbaiki dan diajukan ulang oleh mitra sumber');
    });

    test('batch milik orang lain atau bukan Perlu revisi tidak bisa diperbaiki', () async {
      final state = await masukSebagai(emailRina);
      Future<HasilAksi> perbaiki(String kode) => state.perbaikiBatch(
        kode,
        kategoriId: 'KAT-01',
        jalurId: 'JLR-01',
        namaMaterial: 'X',
        beratKg: 1,
        metode: MetodeSerah.diantarSumber,
      );
      expect((await perbaiki('BR-2611-010')).pesanError, 'Batch ini bukan milik akun kamu.');
      expect((await perbaiki('BR-2611-011')).pesanError, 'Hanya batch berstatus Perlu revisi yang bisa diperbaiki.');
    });
  });

  group('aksi pengolah di batch Tersedia', () {
    test('terima → Dijadwalkan dengan metode dan jadwal', () async {
      final state = await masukSebagai(emailBudi);
      final jadwal = sekarang.add(const Duration(days: 1));
      final hasil = await state.terimaBatch('BR-2611-008', metode: MetodeSerah.diantarSumber, jadwal: jadwal);

      expect(hasil.berhasil, isTrue);
      expect(hasil.batch!.status, StatusBatch.dijadwalkan);
      expect(hasil.batch!.jadwalSerah, jadwal);
      expect(hasil.batch!.riwayat.last.keterangan, 'Diterima pengolah, dijadwalkan diantar');
      expect(state.batchTersedia, isEmpty);
      expect(state.batchPenerimaan.map((b) => b.kode), contains('BR-2611-008'));
    });

    test('jadwal yang sudah lewat ditolak', () async {
      final state = await masukSebagai(emailBudi);
      final hasil = await state.terimaBatch(
        'BR-2611-008',
        metode: MetodeSerah.diambilPengolah,
        jadwal: sekarang.subtract(const Duration(minutes: 1)),
      );
      expect(hasil.pesanError, 'Jadwal tidak boleh di waktu yang sudah lewat.');
    });

    test('tolak → Ditolak dengan alasan yang wajib minimal 10 karakter', () async {
      final state = await masukSebagai(emailBudi);
      expect((await state.tolakBatch('BR-2611-008', 'Kotor')).pesanError, 'Alasan minimal 10 karakter.');

      final hasil = await state.tolakBatch('BR-2611-008', '  Material terlalu basah.  ');
      expect(hasil.batch!.status, StatusBatch.ditolak);
      expect(hasil.batch!.alasan, 'Material terlalu basah.');
      expect(hasil.batch!.riwayat.last.keterangan, 'Ditolak pengolah');
    });

    test('minta revisi → Perlu revisi dan pengolah dilepas', () async {
      final state = await masukSebagai(emailBudi);
      final hasil = await state.mintaRevisi('BR-2611-008', 'Foto timbangan kurang jelas.');
      expect(hasil.batch!.status, StatusBatch.perluRevisi);
      expect(hasil.batch!.pengolahId, isNull);
      expect(hasil.batch!.riwayat.last.keterangan, 'Diminta revisi oleh pengolah');
      expect(state.batchPengolah.map((b) => b.kode), isNot(contains('BR-2611-008')));
    });

    test('pengolah lain, mitra sumber, dan status yang salah tidak bisa', () async {
      final agus = await masukSebagai(emailAgus);
      expect(
        (await agus.tolakBatch('BR-2611-008', 'Alasan yang cukup panjang')).pesanError,
        'Batch ini tidak ditawarkan ke akun kamu.',
      );

      final rina = await masukSebagai(emailRina);
      expect(
        (await rina.tolakBatch('BR-2611-008', 'Alasan yang cukup panjang')).pesanError,
        startsWith('Hanya mitra pengolah'),
      );

      final budi = await masukSebagai(emailBudi);
      expect(
        (await budi.tolakBatch('BR-2611-004', 'Alasan yang cukup panjang')).pesanError,
        'Aksi ini tidak bisa dilakukan untuk batch berstatus Diproses.',
      );
      expect((await budi.tolakBatch('BR-0000-000', 'Alasan yang cukup panjang')).pesanError, 'Batch tidak ditemukan.');
    });
  });

  group('konfirmasiPenerimaan', () {
    test('batch Dijadwalkan menjadi Diterima di tujuan dengan berat timbang', () async {
      final state = await masukSebagai(emailAgus);
      final hasil = await state.konfirmasiPenerimaan('BR-2611-006', beratDiterimaKg: 9.5, kondisiTiba: ['Sesuai kriteria']);

      expect(hasil.batch!.status, StatusBatch.diterima);
      expect(hasil.batch!.beratDiterimaKg, 9.5);
      expect(hasil.batch!.kondisiTiba, ['Sesuai kriteria']);
      expect(hasil.batch!.riwayat.last.keterangan, 'Tiba dan ditimbang 9,5 kg');
    });

    test('berat 0 atau batch yang belum dijadwalkan ditolak', () async {
      final state = await masukSebagai(emailAgus);
      expect(
        (await state.konfirmasiPenerimaan('BR-2611-006', beratDiterimaKg: 0)).pesanError,
        'Berat diterima harus lebih dari 0 kg.',
      );
      expect((await state.konfirmasiPenerimaan('BR-2611-005', beratDiterimaKg: 5)).berhasil, isFalse);
    });
  });

  group('updateProses', () {
    test('Diterima → Diproses → Selesai dengan riwayat yang sesuai', () async {
      final state = await masukSebagai(emailAgus);
      final diproses = await state.updateProses('BR-2611-005', tujuan: StatusBatch.diproses, catatan: 'Masuk bak 2');
      expect(diproses.batch!.status, StatusBatch.diproses);
      expect(diproses.batch!.catatanProses, 'Masuk bak 2');
      expect(diproses.batch!.riwayat.last.keterangan, 'Mulai diproses');

      final selesai = await state.updateProses('BR-2611-005', tujuan: StatusBatch.selesai, beratHasilKg: 5);
      expect(selesai.batch!.status, StatusBatch.selesai);
      expect(selesai.batch!.beratHasilKg, 5);
      expect(selesai.batch!.riwayat.last.keterangan, 'Proses pengolahan selesai');
    });

    test('tetap di tahap yang sama hanya boleh kalau ada perubahan catatan atau berat', () async {
      final state = await masukSebagai(emailAgus);
      expect(
        (await state.updateProses('BR-2611-005', tujuan: StatusBatch.diterima)).pesanError,
        'Tidak ada perubahan untuk disimpan.',
      );
      final hasil = await state.updateProses('BR-2611-005', tujuan: StatusBatch.diterima, catatan: 'Menunggu bak kosong');
      expect(hasil.batch!.riwayat.last.keterangan, 'Catatan proses diperbarui');
    });

    test('tidak bisa mundur tahap dan tidak bisa ke status di luar tahap proses', () async {
      final state = await masukSebagai(emailBudi);
      expect(
        (await state.updateProses('BR-2611-004', tujuan: StatusBatch.diterima)).pesanError,
        'Tahap proses tidak bisa dikembalikan ke tahap sebelumnya.',
      );
      expect((await state.updateProses('BR-2611-004', tujuan: StatusBatch.ditolak)).pesanError, 'Tahap tujuan tidak valid.');
    });

    test('berat hasil harus lebih dari 0 dan tidak melebihi berat diterima, catatan paling banyak 200 karakter', () async {
      final state = await masukSebagai(emailBudi);
      expect(
        (await state.updateProses('BR-2611-004', tujuan: StatusBatch.selesai, beratHasilKg: 0)).pesanError,
        'Berat hasil harus lebih dari 0 kg.',
      );
      expect(
        (await state.updateProses('BR-2611-004', tujuan: StatusBatch.selesai, beratHasilKg: 19.5)).pesanError,
        'Berat hasil tidak boleh lebih dari berat yang diterima.',
      );
      expect(
        (await state.updateProses('BR-2611-004', tujuan: StatusBatch.selesai, catatan: 'a' * 201)).pesanError,
        'Catatan proses paling banyak 200 karakter.',
      );
      expect((await state.updateProses('BR-2611-004', tujuan: StatusBatch.selesai, beratHasilKg: 19)).berhasil, isTrue);
    });
  });

  test('aksi yang gagal tidak memberi tahu layar dan tidak mengubah data', () async {
    final state = await masukSebagai(emailBudi);
    var diberitahu = 0;
    state.addListener(() => diberitahu++);
    final sebelum = state.batchByKode('BR-2611-008');

    await state.tolakBatch('BR-2611-008', 'pendek');

    expect(diberitahu, 0);
    expect(identical(state.batchByKode('BR-2611-008'), sebelum), isTrue);
  });
}
