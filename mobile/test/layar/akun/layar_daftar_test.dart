import 'package:bioroute/layar/akun/layar_daftar.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<BioRouteState> bukaDaftar(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1290, 5000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = BioRouteState();
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: state,
      child: MaterialApp(
        theme: buatTema(),
        // Layar daftar dibuka dari halaman awal, supaya bisa dicek bahwa layar tertutup setelah berhasil
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LayarDaftar())),
            child: const Text('Buka daftar'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Buka daftar'));
  await tester.pumpAndSettle();
  return state;
}

Future<void> isiDataUsaha(WidgetTester tester, {String email = 'tono@warungtono.id'}) async {
  await tester.enterText(find.byKey(const Key('isian-nama')), 'Warung Tono');
  await tester.enterText(find.byKey(const Key('isian-penanggung-jawab')), 'Tono Wijaya');
  await tester.enterText(find.byKey(const Key('isian-telepon')), '0812-3456-7890');
  await tester.enterText(find.byKey(const Key('isian-email-daftar')), email);
  await tester.enterText(find.byKey(const Key('isian-alamat')), 'Jl. Contoh No. 1');
  await tester.tap(find.byKey(const Key('pilihan-kecamatan')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sokaraja').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('form kosong → semua pesan error tampil dan tidak ada mitra baru', (tester) async {
    final state = await bukaDaftar(tester);
    final jumlahAwal = state.semuaMitra.length;

    await tester.tap(find.text('Kirim pendaftaran'));
    await tester.pump();

    expect(find.text('Nama usaha wajib diisi.'), findsOneWidget);
    expect(find.text('Nomor telepon wajib diisi.'), findsOneWidget);
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Pilih kecamatan.'), findsOneWidget);
    expect(find.text('Pilih minimal satu kategori material.'), findsOneWidget);
    expect(state.semuaMitra.length, jumlahAwal);
  });

  testWidgets('mitra sumber yang lengkap terdaftar dengan status Menunggu, lalu layar tertutup', (tester) async {
    final state = await bukaDaftar(tester);
    await isiDataUsaha(tester);
    await tester.tap(find.text('Sisa sayur & buah'));
    await tester.enterText(find.byKey(const Key('isian-kapasitas')), '7,5');
    await tester.tap(find.text('Kirim pendaftaran'));
    await tester.pumpAndSettle();

    expect(find.text('Pendaftaran terkirim'), findsOneWidget);
    final baru = state.semuaMitra.last;
    expect(baru.nama, 'Warung Tono');
    expect(baru.peran, PeranMitra.sumber);
    expect(baru.statusVerifikasi, StatusVerifikasi.menunggu);
    expect(baru.kecamatan, 'Sokaraja');
    expect(baru.kategoriIds, ['KAT-01']);
    expect(baru.estimasiKgPerHari, 7.5);

    await tester.tap(find.text('Kembali ke halaman masuk'));
    await tester.pumpAndSettle();
    expect(find.byType(LayarDaftar), findsNothing);
  });

  testWidgets('mitra pengolah memilih jalur, bukan kategori', (tester) async {
    final state = await bukaDaftar(tester);
    await tester.tap(find.text('Mitra Pengolah'));
    await tester.pump();
    expect(find.text('Sisa sayur & buah'), findsNothing);

    await isiDataUsaha(tester, email: 'sari@maggotjaya.id');
    await tester.tap(find.text('Kirim pendaftaran'));
    await tester.pump();
    expect(find.text('Pilih jalur pemanfaatan yang dilayani.'), findsOneWidget);

    await tester.tap(find.text('BSF / Maggot'));
    await tester.tap(find.text('Kirim pendaftaran'));
    await tester.pumpAndSettle();
    expect(state.semuaMitra.last.jalurId, 'JLR-02');
    expect(state.semuaMitra.last.peran, PeranMitra.pengolah);
  });

  testWidgets('format telepon dan email yang salah ditandai', (tester) async {
    await bukaDaftar(tester);
    await tester.enterText(find.byKey(const Key('isian-telepon')), '12345');
    await tester.enterText(find.byKey(const Key('isian-email-daftar')), 'tono');
    await tester.tap(find.text('Kirim pendaftaran'));
    await tester.pump();
    expect(find.textContaining('Nomor telepon tidak valid'), findsOneWidget);
    expect(find.text('Format email tidak valid.'), findsOneWidget);
  });

  testWidgets('email yang sudah terdaftar ditolak dengan pesan dari state', (tester) async {
    final state = await bukaDaftar(tester);
    final jumlahAwal = state.semuaMitra.length;
    await isiDataUsaha(tester, email: 'rina@dapursehat.id');
    await tester.tap(find.text('Sisa sayur & buah'));
    await tester.tap(find.text('Kirim pendaftaran'));
    await tester.pump();
    expect(find.textContaining('Email sudah terdaftar'), findsOneWidget);
    expect(state.semuaMitra.length, jumlahAwal);
  });
}
