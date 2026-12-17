import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/sumber/layar_batch_saya.dart';
import 'package:bioroute/layar/sumber/layar_detail_batch.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/widget/kartu_batch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<BioRouteState> bukaBatchSaya(WidgetTester tester, {BioRouteState? state}) async {
  tester.view.physicalSize = const Size(1290, 9000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = (state ?? BioRouteState())..masuk('rina@dapursehat.id', kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(theme: buatTema(), home: const LayarBatchSaya()),
    ),
  );
  return data;
}

void main() {
  testWidgets('menampilkan jumlah batch, total diterima, dan kelompok per bulan', (tester) async {
    await bukaBatchSaya(tester);
    expect(find.text('5 batch · 30,5 kg diterima pengolah'), findsOneWidget);
    expect(find.text('NOVEMBER 2026'), findsOneWidget);
    expect(find.byType(KartuBatch), findsNWidgets(5));
  });

  testWidgets('chip saringan menampilkan jumlah dan menyaring daftar', (tester) async {
    await bukaBatchSaya(tester);
    expect(find.text('Perlu revisi (1)'), findsOneWidget);
    await tester.tap(find.text('Perlu revisi (1)'));
    await tester.pump();
    expect(find.byType(KartuBatch), findsOneWidget);
    expect(find.textContaining('BR-2611-009'), findsOneWidget);
  });

  testWidgets('pencarian menyaring kode atau nama material, dan bisa dikosongkan lagi', (tester) async {
    await bukaBatchSaya(tester);
    await tester.enterText(find.byKey(const Key('isian-cari-batch')), '2611-004');
    await tester.pump();
    expect(find.byType(KartuBatch), findsOneWidget);

    await tester.enterText(find.byKey(const Key('isian-cari-batch')), 'tidak ada');
    await tester.pump();
    expect(find.text('Tidak ada batch yang cocok'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump();
    expect(find.byType(KartuBatch), findsNWidgets(5));
  });

  testWidgets('mengetuk kartu membuka Detail Batch', (tester) async {
    await bukaBatchSaya(tester);
    await tester.tap(find.textContaining('BR-2611-006'));
    await tester.pumpAndSettle();
    expect(tester.widget<LayarDetailBatch>(find.byType(LayarDetailBatch)).kode, 'BR-2611-006');
  });

  testWidgets('belum punya batch → tampilan kosong dengan tombol Catat batch', (tester) async {
    await bukaBatchSaya(tester, state: BioRouteState(batch: []));
    expect(find.text('Belum ada batch'), findsOneWidget);
    expect(find.text('Catat batch'), findsOneWidget);
  });
}
