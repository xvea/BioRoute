import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/sumber/layar_beranda_sumber.dart';
import 'package:bioroute/layar/sumber/layar_detail_batch.dart';
import 'package:bioroute/main.dart';
import 'package:bioroute/navigasi/kerangka_peran.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/widget/kartu_batch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void ukuranLayar(WidgetTester tester) {
  tester.view.physicalSize = const Size(1290, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<BioRouteState> bukaBeranda(WidgetTester tester, {BioRouteState? state}) async {
  ukuranLayar(tester);
  final data = (state ?? BioRouteState())..masuk('rina@dapursehat.id', kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(theme: buatTema(), home: const LayarBerandaSumber()),
    ),
  );
  return data;
}

void main() {
  testWidgets('menampilkan total diterima dan rincian per jalur', (tester) async {
    await bukaBeranda(tester);
    expect(find.text('Dapur Sehat Purwokerto'), findsOneWidget);
    expect(find.text('30,5 kg', findRichText: true), findsOneWidget);
    expect(find.text('11,5 kg'), findsOneWidget); // Kompos
    expect(find.text('19 kg'), findsOneWidget); // BSF / Maggot
  });

  testWidgets('kartu perlu revisi tampil dan membuka detail batch', (tester) async {
    await bukaBeranda(tester);
    expect(find.text('1 batch perlu revisi'), findsOneWidget);
    await tester.tap(find.text('1 batch perlu revisi'));
    await tester.pumpAndSettle();
    expect(find.byType(LayarDetailBatch), findsOneWidget);
    expect(tester.widget<LayarDetailBatch>(find.byType(LayarDetailBatch)).kode, 'BR-2611-009');
  });

  testWidgets('menampilkan jumlah batch aktif dan paling banyak 3 kartu batch', (tester) async {
    await bukaBeranda(tester);
    expect(find.text('Batch aktif (4)'), findsOneWidget);
    expect(find.byType(KartuBatch), findsNWidgets(maksBatchDiBeranda));
  });

  testWidgets('tanpa batch → tampilan kosong dan total 0', (tester) async {
    await bukaBeranda(tester, state: BioRouteState(batch: []));
    expect(find.text('Belum ada batch aktif'), findsOneWidget);
    expect(find.text('0 kg', findRichText: true), findsNWidgets(3)); // total + dua jalur
    expect(find.textContaining('perlu revisi'), findsNothing);
  });

  testWidgets('tombol Catat batch baru dan Lihat semua memindahkan tab', (tester) async {
    ukuranLayar(tester);
    final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);
    await tester.pumpWidget(BioRouteApp(state: state));
    await tester.pump();
    int tabAktif() => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

    await tester.tap(find.text('Catat batch baru'));
    await tester.pump();
    expect(tabAktif(), TabSumber.catat);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Beranda')));
    await tester.pump();
    await tester.tap(find.text('Lihat semua'));
    await tester.pump();
    expect(tabAktif(), TabSumber.batch);
  });
}
