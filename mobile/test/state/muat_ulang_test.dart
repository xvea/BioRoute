import 'dart:async';

import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../widget/server_palsu.dart';

const emailRina = 'rina@dapursehat.id';
const emailBudi = 'budi@rumahmaggot.id';

Future<HasilAksi> ajukan(BioRouteState state) => state.ajukanBatch(
  kategoriId: 'KAT-01',
  jalurId: 'JLR-02',
  namaMaterial: 'Batch dari HP',
  beratKg: 5,
  metode: MetodeSerah.diambilPengolah,
);

void main() {
  late ServerPalsu server;
  setUp(() => server = ServerPalsu()..batch.add(jsonBatch('BR-2612-001')));

  test('perubahan dari admin muncul setelah muat ulang, tanpa login ulang', () async {
    final state = await server.masuk(emailRina);
    expect(state.batchByKode('BR-2612-001')!.status, StatusBatch.diajukan);

    server.batch[0] = jsonBatch('BR-2612-001', status: 'Tersedia', pengolahId: 'MTR-102');
    await state.muatUlangData();
    expect(state.batchByKode('BR-2612-001')!.status, StatusBatch.tersedia);
  });

  test('muat otomatis dilewati kalau data baru saja diambil, jalan lagi setelah jeda', () async {
    final state = await server.masuk(emailRina);
    expect(server.jumlahAmbilBatch, 1);

    server.jam = server.jam.add(jedaMuatOtomatis - const Duration(seconds: 1));
    await state.muatOtomatis();
    expect(server.jumlahAmbilBatch, 1);

    server.jam = server.jam.add(const Duration(seconds: 1));
    await state.muatOtomatis();
    expect(server.jumlahAmbilBatch, 2);
  });

  test('muat otomatis tidak jalan sebelum masuk', () async {
    await server.state.muatOtomatis();
    expect(server.jumlahAmbilBatch, 0);
  });

  test('dua permintaan bersamaan cukup sekali ke server', () async {
    final state = await server.masuk(emailRina);
    await Future.wait([state.muatUlangData(), state.muatUlangData()]);
    expect(server.jumlahAmbilBatch, 2); // 1 saat masuk + 1
  });

  test('gagal: data lama tetap ada dan pesannya tersimpan, berhasil lagi: pesan hilang', () async {
    final state = await server.masuk(emailRina);
    server.statusGet = 500;
    await state.muatUlangData();
    expect(state.errorMuat, 'Server sedang bermasalah.');
    expect(state.semuaBatch, hasLength(1));
    expect(state.sedangMemuat, isFalse);

    server.statusGet = 200;
    await state.muatUlangData();
    expect(state.errorMuat, isNull);
  });

  test('sesi habis (401) memberi tahu pengguna untuk masuk lagi', () async {
    final state = await server.masuk(emailRina);
    server.statusGet = 401;
    await state.muatUlangData();
    expect(state.errorMuat, 'Sesi sudah berakhir. Keluar lalu masuk lagi.');
  });

  test('batch yang diajukan selagi memuat tidak hilang dan tidak dobel', () async {
    final state = await server.masuk(emailRina);
    final penahan = server.tahanBatch = Completer<void>();
    final muat = state.muatUlangData();
    await pumpEventQueue();

    expect((await ajukan(state)).berhasil, isTrue);
    penahan.complete();
    await muat;
    expect(state.semuaBatch.map((b) => b.namaMaterial), unorderedEquals(['Ampas tahu', 'Batch dari HP']));
  });

  test('batch yang sudah ikut terambil sebelum jawaban ajukan datang tidak dobel', () async {
    final state = await server.masuk(emailRina);
    final penahan = server.tahanAjukan = Completer<void>();
    final kirim = ajukan(state);
    await pumpEventQueue();
    await state.muatUlangData();
    expect(state.semuaBatch, hasLength(2));

    penahan.complete();
    expect((await kirim).berhasil, isTrue);
    expect(state.semuaBatch, hasLength(2));
  });

  test('keluar lalu masuk akun lain: jawaban untuk akun lama diabaikan', () async {
    final state = await server.masuk(emailRina);
    final penahan = server.tahanBatch = Completer<void>();
    final muatLama = state.muatUlangData();
    await pumpEventQueue();
    state.keluar();
    expect(state.sedangMemuat, isFalse);

    server
      ..tahanBatch = null
      ..batch.add(jsonBatch('BR-2612-002'));
    await server.masuk(emailBudi);
    expect(state.semuaBatch, hasLength(2));

    penahan.complete();
    await muatLama;
    expect(state.semuaBatch, hasLength(2));
    expect(server.api.token, 'token-MTR-102');
  });

  test('token akun baru tidak ikut terhapus oleh logout akun lama yang lambat', () async {
    await server.masuk(emailRina);
    final logout = server.api.logout();
    expect(server.api.token, isNull);
    await server.api.login(emailBudi, 'x');
    await logout;
    expect(server.api.token, 'token-MTR-102');
  });
}
