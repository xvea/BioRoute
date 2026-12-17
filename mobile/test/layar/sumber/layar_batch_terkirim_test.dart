import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/sumber/layar_batch_terkirim.dart';
import 'package:bioroute/layar/sumber/layar_detail_batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<void> bukaTerkirim(WidgetTester tester, BioRouteState state, String kode) async {
  tester.view.physicalSize = const Size(1290, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: state,
      child: MaterialApp(
        theme: buatTema(),
        home: LayarBatchTerkirim(kode: kode),
      ),
    ),
  );
}

BioRouteState stateDenganBatchBaru() {
  final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);
  state.ajukanBatch(
    kategoriId: 'KAT-01',
    jalurId: 'JLR-01',
    namaMaterial: 'Kulit semangka',
    beratKg: 6.5,
    metode: MetodeSerah.diantarSumber,
    jumlahFoto: 1,
    kondisi: ['Bebas plastik'],
  );
  return state;
}

void main() {
  testWidgets('menampilkan kode, berat, status, dan tahap berikutnya', (tester) async {
    final state = stateDenganBatchBaru();
    final kode = state.batchSaya.first.kode;
    await bukaTerkirim(tester, state, kode);

    expect(find.text('Batch berhasil diajukan'), findsOneWidget);
    expect(find.text(kode), findsOneWidget);
    expect(find.text('6,5 kg', findRichText: true), findsOneWidget);
    expect(find.text('Diajukan'), findsOneWidget);
    expect(find.text('Kulit semangka'), findsOneWidget);
    expect(find.text('Ditinjau admin'), findsOneWidget);
    expect(find.text('Sedang berjalan'), findsOneWidget);
  });

  testWidgets('batch yang diperbaiki ditandai diajukan ulang', (tester) async {
    final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);
    final lama = state.batchByKode('BR-2611-009')!;
    state.perbaikiBatch(
      lama.kode,
      kategoriId: lama.kategoriId,
      jalurId: lama.jalurId,
      namaMaterial: lama.namaMaterial,
      beratKg: lama.beratKg,
      metode: lama.metode,
      jumlahFoto: 2,
    );
    await bukaTerkirim(tester, state, lama.kode);
    expect(find.text('Batch berhasil diajukan ulang'), findsOneWidget);
  });

  testWidgets('tombol Lihat detail batch membuka Detail Batch dengan kode yang sama', (tester) async {
    final state = stateDenganBatchBaru();
    final kode = state.batchSaya.first.kode;
    await bukaTerkirim(tester, state, kode);

    await tester.tap(find.text('Lihat detail batch'));
    await tester.pumpAndSettle();
    expect(tester.widget<LayarDetailBatch>(find.byType(LayarDetailBatch)).kode, kode);
  });

  testWidgets('kode yang tidak ada → pesan batch tidak ditemukan', (tester) async {
    await bukaTerkirim(tester, BioRouteState(), 'BR-0000-000');
    expect(find.text('Batch tidak ditemukan'), findsOneWidget);
  });
}
