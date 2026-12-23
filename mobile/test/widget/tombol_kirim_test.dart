import 'dart:async';

import 'package:bioroute/layar/akun/layar_daftar.dart';
import 'package:bioroute/layar/akun/layar_login.dart';
import 'package:bioroute/layar/pengolah/layar_konfirmasi_penerimaan.dart';
import 'package:bioroute/layar/pengolah/layar_tinjau_batch.dart';
import 'package:bioroute/layar/pengolah/layar_update_proses.dart';
import 'package:bioroute/layar/sumber/layar_batch_terkirim.dart';
import 'package:bioroute/layar/sumber/layar_catat_batch.dart';
import 'package:bioroute/logika/penerimaan.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/widget/tombol_kirim.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'server_palsu.dart';

const kode = 'BR-2612-001';

void main() {
  late ServerPalsu server;
  setUp(() => server = ServerPalsu());

  /// Membuka [layar] di atas halaman awal. [email] = akun yang masuk, [status] = status batch BR-2612-001.
  Future<void> buka(WidgetTester tester, Widget layar, {String? email, String? status}) async {
    tester.view.physicalSize = const Size(1290, 9000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    if (status != null) server.batch.add(jsonBatch(kode, status: status, pengolahId: 'MTR-102'));
    await tester.runAsync(() => email == null ? server.state.muatMasterData() : server.masuk(email));
    await tester.pumpWidget(
      ChangeNotifierProvider<BioRouteState>.value(
        value: server.state,
        child: MaterialApp(
          theme: buatTema(),
          home: const Scaffold(body: Text('Halaman awal')),
        ),
      ),
    );
    tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute<void>(builder: (_) => layar));
    await tester.pumpAndSettle();
  }

  /// Mengetuk tombol dua kali sebelum server menjawab, lalu memastikan hanya satu kiriman yang sampai.
  Future<void> ketukDuaKali(WidgetTester tester, String label, String kiriman, {String proses = 'Mengirim…'}) async {
    final penahan = server.tahanKirim = Completer<void>();
    final tombol = find.byType(TombolKirim).last;
    expect(find.descendant(of: tombol, matching: find.text(label)), findsOneWidget);
    await tester.tap(tombol);
    await tester.tap(tombol); // sebelum layar sempat digambar ulang
    await tester.pump();
    expect(find.text(proses), findsWidgets);
    expect(
      tester.widget<FilledButton>(find.descendant(of: tombol, matching: find.bySubtype<FilledButton>())).onPressed,
      isNull,
    );
    await tester.tap(tombol, warnIfMissed: false);
    await tester.pump();
    expect(server.kiriman, [kiriman]);

    await tester.pump(jedaPesanTunggu);
    expect(find.text('Menunggu…'), findsWidgets);
    penahan.complete();
    await tester.pumpAndSettle();
    expect(server.kiriman, [kiriman]);
  }

  testWidgets('Terima batch hanya terkirim sekali, tombol Tolak ikut terkunci', (tester) async {
    await buka(
      tester,
      const LayarTinjauBatch(kode: kode),
      email: 'budi@rumahmaggot.id',
      status: 'Tersedia',
    );
    final penahan = server.tahanKirim = Completer<void>();
    await tester.tap(find.text('Terima batch'));
    await tester.pump();
    expect(tester.widget<OutlinedButton>(find.widgetWithText(OutlinedButton, 'Tolak / revisi')).onPressed, isNull);
    await tester.tap(find.byType(TombolKirim), warnIfMissed: false);
    penahan.complete();
    await tester.pumpAndSettle();
    expect(server.kiriman, ['POST /batch/$kode/terima']);
    expect(find.text('Halaman awal'), findsOneWidget);
  });

  testWidgets('Permintaan revisi hanya terkirim sekali', (tester) async {
    await buka(
      tester,
      const LayarTinjauBatch(kode: kode),
      email: 'budi@rumahmaggot.id',
      status: 'Tersedia',
    );
    await tester.tap(find.text('Tolak / revisi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('isian-alasan')), 'Foto kurang jelas.');
    await ketukDuaKali(tester, 'Kirim permintaan revisi', 'POST /batch/$kode/revisi');
    expect(find.text('Halaman awal'), findsOneWidget);
  });

  testWidgets('Simpan penerimaan hanya terkirim sekali', (tester) async {
    const layar = LayarKonfirmasiPenerimaan(kode: kode);
    await buka(tester, layar, email: 'budi@rumahmaggot.id', status: 'Dijadwalkan');
    await tester.enterText(find.byKey(const Key('isian-berat-diterima')), '7,6');
    await tester.tap(find.byType(FilterChip).first);
    await tester.pump();
    await ketukDuaKali(tester, 'Simpan penerimaan', 'POST /batch/$kode/penerimaan', proses: 'Menyimpan…');
    expect(find.text('Halaman awal'), findsOneWidget);
  });

  testWidgets('Simpan update hanya terkirim sekali', (tester) async {
    const layar = LayarUpdateProses(kode: kode);
    await buka(tester, layar, email: 'budi@rumahmaggot.id', status: 'Diterima di tujuan');
    await tester.tap(find.descendant(of: find.byType(SegmentedButton<TahapProses>), matching: find.text('Diproses')));
    await tester.pump();
    await ketukDuaKali(tester, 'Simpan update', 'PATCH /batch/$kode/proses', proses: 'Menyimpan…');
    expect(find.text('Halaman awal'), findsOneWidget);
  });

  testWidgets('Kirim batch hanya terkirim sekali, tombol Kembali ikut terkunci', (tester) async {
    await buka(tester, LayarCatatBatch(ambilFoto: () async => 'data:image/jpeg;base64,'), email: 'rina@dapursehat.id');
    await tester.tap(find.text('Tambah foto'));
    await tester.tap(find.text('Sisa sayur'));
    await tester.pump();
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('isian-berat')), '6');
    await tester.tap(find.text('Sudah terpilah'));
    await tester.tap(find.text('Lanjutkan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BSF / Maggot'));
    await tester.pump();

    await ketukDuaKali(tester, 'Kirim batch', 'POST /batch');
    expect(find.byType(LayarBatchTerkirim), findsOneWidget);
    expect(server.state.batchSaya, hasLength(1));
  });

  testWidgets('Pendaftaran hanya terkirim sekali', (tester) async {
    await buka(tester, const LayarDaftar());
    const isian = {
      'isian-nama': 'Warung Tono',
      'isian-penanggung-jawab': 'Tono Wijaya',
      'isian-telepon': '0812-3456-7890',
      'isian-email-daftar': 'tono@warungtono.id',
      'isian-alamat': 'Jl. Contoh No. 1',
    };
    for (final MapEntry(:key, :value) in isian.entries) {
      await tester.enterText(find.byKey(Key(key)), value);
    }
    await tester.tap(find.byKey(const Key('pilihan-kecamatan')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sokaraja').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sisa sayur'));
    await tester.pump();
    await ketukDuaKali(tester, 'Kirim pendaftaran', 'POST /auth/register');
    expect(find.text('Pendaftaran terkirim'), findsOneWidget);
  });

  testWidgets('Login yang lama memberi tahu bahwa server sedang bangun', (tester) async {
    await buka(tester, const LayarLogin());
    await tester.enterText(find.byKey(const Key('isian-email')), 'rina@dapursehat.id');
    await tester.enterText(find.byKey(const Key('isian-sandi')), 'x');
    final penahan = server.tahanKirim = Completer<void>();
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Memeriksa…'), findsOneWidget);
    expect(find.textContaining('Server sedang bangun'), findsNothing);

    await tester.pump(jedaPesanTunggu);
    expect(find.textContaining('Server sedang bangun'), findsOneWidget);
    penahan.complete();
    await tester.pumpAndSettle();
    expect(server.state.pengguna?.id, 'MTR-001');
    expect(find.textContaining('Server sedang bangun'), findsNothing);
  });

  testWidgets('kiriman gagal: tombol bisa dipakai lagi', (tester) async {
    await buka(
      tester,
      const LayarUpdateProses(kode: kode),
      email: 'budi@rumahmaggot.id',
      status: 'Diproses',
    );
    await tester.tap(find.text('Simpan update'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada perubahan untuk disimpan.'), findsOneWidget);
    expect(tester.widget<TombolKirim>(find.byType(TombolKirim)).mengirim, isFalse);
    expect(server.kiriman, isEmpty);
  });
}
