import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/pengolah/layar_tinjau_batch.dart';
import 'package:bioroute/logika/keputusan_pengolah.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/widget/deret_foto.dart';
import 'package:bioroute/widget/tata_letak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const emailBudi = 'budi@rumahmaggot.id'; // Rumah Maggot Banyumas (MTR-102), ditawari BR-2611-008

/// Membuka layar Tinjau Batch di atas layar awal, supaya keputusan bisa menutup layar.
Future<BioRouteState> buka(WidgetTester tester, String kode) async {
  tester.view.physicalSize = const Size(1290, 7200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = BioRouteState()..masuk(emailBudi, kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(
        theme: buatTema(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LayarTinjauBatch(kode: kode))),
              child: const Text('Buka layar'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Buka layar'));
  await tester.pumpAndSettle();
  return data;
}

void main() {
  testWidgets('menampilkan rincian batch, sumber, foto, dan batas tinjau', (tester) async {
    await buka(tester, 'BR-2611-008');
    expect(find.text('Ampas kelapa'), findsOneWidget);
    expect(find.text('9 kg'), findsOneWidget);
    expect(find.text('Katering Berkah Ibu'), findsOneWidget);
    expect(find.text('Telepon 0812-1111-2202'), findsOneWidget);
    expect(find.text('3 foto dari sumber'), findsOneWidget);
    expect(find.byType(DeretFoto), findsOneWidget);
    expect(find.text('Ampas kelapa sisa produksi santan pagi ini.'), findsOneWidget);
    expect(find.text('Beri keputusan sebelum 16 Nov 2026, 20.10 WIB'), findsOneWidget);
    expect(find.text(teksKeamananMaterial), findsOneWidget);
  });

  testWidgets('terima dengan usulan sumber dan jadwal awal (besok 09.00)', (tester) async {
    final data = await buka(tester, 'BR-2611-008');
    await tester.tap(find.text('Terima batch'));
    await tester.pumpAndSettle();

    final batch = data.batchByKode('BR-2611-008')!;
    expect(batch.status, StatusBatch.dijadwalkan);
    expect(batch.metode, MetodeSerah.diambilPengolah);
    expect(batch.jadwalSerah, jadwalAwal(DateTime.now()));
    expect(batch.riwayat.last.keterangan, 'Diterima pengolah, dijadwalkan diambil');
    expect(find.byType(LayarTinjauBatch), findsNothing);
    expect(find.textContaining('Batch BR-2611-008 diterima.'), findsOneWidget);
  });

  testWidgets('cara serah bisa diganti, dengan pengingat kalau berbeda dari usulan', (tester) async {
    final data = await buka(tester, 'BR-2611-008');
    expect(find.textContaining('Berbeda dari usulan sumber'), findsNothing);
    await tester.tap(find.text('Diantar sumber'));
    await tester.pump();
    expect(find.textContaining('Berbeda dari usulan sumber'), findsOneWidget);

    await tester.tap(find.text('Terima batch'));
    await tester.pumpAndSettle();
    expect(data.batchByKode('BR-2611-008')!.metode, MetodeSerah.diantarSumber);
  });

  testWidgets('minta revisi: alasan wajib, contoh alasan bisa dipakai', (tester) async {
    final data = await buka(tester, 'BR-2611-008');
    await tester.tap(find.text('Tolak / revisi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kirim permintaan revisi'));
    await tester.pump();
    expect(find.text('Alasan wajib diisi.'), findsOneWidget);
    expect(data.batchByKode('BR-2611-008')!.status, StatusBatch.tersedia);

    await tester.tap(find.text('Foto material kurang jelas, mohon unggah ulang.'));
    await tester.pump();
    expect(find.text('Alasan wajib diisi.'), findsNothing);
    await tester.tap(find.text('Kirim permintaan revisi'));
    await tester.pumpAndSettle();

    final batch = data.batchByKode('BR-2611-008')!;
    expect(batch.status, StatusBatch.perluRevisi);
    expect(batch.pengolahId, isNull);
    expect(batch.alasan, 'Foto material kurang jelas, mohon unggah ulang.');
    expect(find.byType(LayarTinjauBatch), findsNothing);
    expect(find.text('Permintaan revisi BR-2611-008 dikirim ke mitra sumber.'), findsOneWidget);
  });

  testWidgets('tolak batch dengan alasan sendiri; alasan terlalu pendek ditolak dulu', (tester) async {
    final data = await buka(tester, 'BR-2611-008');
    await tester.tap(find.text('Tolak / revisi'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(SegmentedButton<TindakLanjut>), matching: find.text('Tolak batch')),
    );
    await tester.pump();
    expect(find.text(TindakLanjut.tolak.keterangan), findsOneWidget);

    final tombolTolak = find.widgetWithText(FilledButton, 'Tolak batch');
    await tester.enterText(find.byKey(const Key('isian-alasan')), 'Basi');
    await tester.tap(tombolTolak);
    await tester.pump();
    expect(find.text('Alasan minimal 10 karakter.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('isian-alasan')), 'Material sudah berbau busuk.');
    await tester.tap(tombolTolak);
    await tester.pumpAndSettle();

    final batch = data.batchByKode('BR-2611-008')!;
    expect(batch.status, StatusBatch.ditolak);
    expect(batch.alasan, 'Material sudah berbau busuk.');
    expect(find.text('Batch BR-2611-008 ditolak.'), findsOneWidget);
  });

  testWidgets('batch yang sudah diputuskan hanya ditampilkan, tanpa tombol keputusan', (tester) async {
    await buka(tester, 'BR-2611-004');
    expect(find.text('Batch sudah diputuskan'), findsOneWidget);
    expect(find.text('Terima batch'), findsNothing);
    expect(find.text('Tolak / revisi'), findsNothing);
  });

  testWidgets('kode yang tidak ada → pesan batch tidak ditemukan', (tester) async {
    await buka(tester, 'BR-0000-000');
    expect(find.text('Batch tidak ditemukan'), findsOneWidget);
  });
}
