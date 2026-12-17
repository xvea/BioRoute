import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/pengolah/layar_batch_tersedia.dart';
import 'package:bioroute/layar/pengolah/layar_tinjau_batch.dart';
import 'package:bioroute/model/batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const emailBudi = 'budi@rumahmaggot.id'; // Rumah Maggot Banyumas (MTR-102)
const emailAgus = 'agus@kompostani.id'; // Kompos Tani Lestari (MTR-101), tidak punya batch tersedia

/// Data dummy + 2 batch tambahan yang ditawarkan ke Rumah Maggot, jadi ada 3 batch tersedia:
/// BR-2611-008 Ampas kelapa (9 kg), BR-2611-010 Sayur layu pasar (11 kg), BR-2611-012 Ampas tahu (7 kg).
BioRouteState stateTigaBatch() {
  Batch tawarkan(Batch b, String waktu) => b
      .copyWith(status: StatusBatch.tersedia, pengolahId: 'MTR-102')
      .tambahRiwayat(DateTime.parse(waktu), 'Disetujui admin dan ditawarkan ke Rumah Maggot Banyumas');
  final daftar = [
    for (final b in batchDummy)
      switch (b.kode) {
        'BR-2611-010' => tawarkan(b, '2026-11-17T08:00:00+07:00'),
        'BR-2611-012' => tawarkan(b, '2026-11-17T10:00:00+07:00'),
        _ => b,
      },
  ];
  return BioRouteState(batch: daftar);
}

Future<BioRouteState> buka(WidgetTester tester, {String email = emailBudi, BioRouteState? state}) async {
  tester.view.physicalSize = const Size(1290, 7200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = (state ?? stateTigaBatch())..masuk(email, kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(theme: buatTema(), home: const LayarBatchTersedia()),
    ),
  );
  return data;
}

void main() {
  testWidgets('jumlah, total berat, dan urutan dari yang paling lama ditawarkan', (tester) async {
    await buka(tester);
    expect(find.text('3 batch menunggu keputusanmu'), findsOneWidget);
    expect(find.text('27 kg · 3 batch', findRichText: true), findsOneWidget);

    final kelapa = tester.getTopLeft(find.text('Ampas kelapa')).dy;
    final sayur = tester.getTopLeft(find.text('Sayur layu pasar')).dy;
    final tahu = tester.getTopLeft(find.text('Ampas tahu')).dy;
    expect(kelapa, lessThan(sayur));
    expect(sayur, lessThan(tahu));
    expect(find.text('Tinjau sebelum 16 Nov, 20.10 WIB'), findsOneWidget);
  });

  testWidgets('chip kategori hanya untuk kategori yang ada batch-nya, dan menyaring daftar', (tester) async {
    await buka(tester);
    expect(find.text('Semua (3)'), findsOneWidget);
    expect(find.text('Sisa produksi (2)'), findsOneWidget);
    expect(find.text('Sisa sayur & buah (1)'), findsOneWidget);
    expect(find.textContaining('Makanan olahan'), findsNothing);

    await tester.ensureVisible(find.text('Sisa produksi (2)'));
    await tester.tap(find.text('Sisa produksi (2)'));
    await tester.pump();
    expect(find.text('16 kg · 2 batch', findRichText: true), findsOneWidget);
    expect(find.text('Sayur layu pasar'), findsNothing);
  });

  testWidgets('pencarian berdasarkan nama sumber', (tester) async {
    await buka(tester);
    await tester.enterText(find.byKey(const Key('isian-cari-tersedia')), 'slamet');
    await tester.pump();
    expect(find.text('Sayur layu pasar'), findsOneWidget);
    expect(find.text('Ampas kelapa'), findsNothing);

    await tester.enterText(find.byKey(const Key('isian-cari-tersedia')), 'xyz');
    await tester.pump();
    expect(find.text('Tidak ada batch yang cocok'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump();
    expect(find.text('27 kg · 3 batch', findRichText: true), findsOneWidget);
  });

  testWidgets('tombol Tinjau membuka layar Tinjau Batch untuk batch itu', (tester) async {
    await buka(tester);
    await tester.tap(find.text('Tinjau').first);
    await tester.pumpAndSettle();
    expect(tester.widget<LayarTinjauBatch>(find.byType(LayarTinjauBatch)).kode, 'BR-2611-008');
  });

  testWidgets('batch yang sudah diputuskan hilang dari daftar', (tester) async {
    final data = await buka(tester);
    data.tolakBatch('BR-2611-010', 'Material sudah layu dan berlendir.');
    await tester.pump();
    expect(find.text('2 batch menunggu keputusanmu'), findsOneWidget);
    expect(find.text('Sayur layu pasar'), findsNothing);
  });

  testWidgets('pengolah tanpa batch tersedia melihat pesan kosong sesuai jalurnya', (tester) async {
    await buka(tester, email: emailAgus);
    expect(find.text('Belum ada batch tersedia'), findsOneWidget);
    expect(find.textContaining('sesuai jalur Kompos'), findsOneWidget);
    expect(find.byKey(const Key('isian-cari-tersedia')), findsNothing);
  });
}
