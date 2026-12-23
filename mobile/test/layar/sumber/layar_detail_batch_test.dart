import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/sumber/layar_catat_batch.dart';
import 'package:bioroute/layar/sumber/layar_detail_batch.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/widget/deret_foto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<void> bukaDetail(WidgetTester tester, String kode, {BioRouteState? state}) async {
  tester.view.physicalSize = const Size(1290, 9000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = (state ?? BioRouteState())..masuk('rina@dapursehat.id', kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(
        theme: buatTema(),
        home: LayarDetailBatch(kode: kode),
      ),
    ),
  );
}

void main() {
  testWidgets('batch Dijadwalkan: info pengolah, cara serah, jadwal, dan tahap 3 dari 6', (tester) async {
    await bukaDetail(tester, 'BR-2611-006');
    expect(find.text('Dijadwalkan'), findsWidgets);
    expect(find.text('Kompos Tani Lestari'), findsOneWidget);
    expect(find.text('Diambil pengolah'), findsOneWidget);
    expect(find.text('15 Nov 2026, 09.00 WIB'), findsOneWidget);
    expect(find.text('Ditimbang saat serah terima'), findsOneWidget);
    expect(find.text('Tahap 3 dari 6: Dijadwalkan.'), findsOneWidget);
    expect(find.byType(DeretFoto), findsOneWidget);
    expect(find.text('Perbaiki batch'), findsNothing);
  });

  testWidgets('batch sudah ditimbang menampilkan berat diterima dan selisih', (tester) async {
    await bukaDetail(tester, 'BR-2611-005');
    expect(find.text('14,5 kg'), findsOneWidget);
    expect(find.text('+0,5 kg'), findsOneWidget);
  });

  testWidgets('selisih di atas toleransi diberi tanda', (tester) async {
    final batch = batchDummy.map((b) => b.kode == 'BR-2611-005' ? b.copyWith(beratDiterimaKg: 11.0) : b).toList();
    await bukaDetail(tester, 'BR-2611-005', state: BioRouteState(batch: batch));
    expect(find.text('+4 kg (di atas toleransi)'), findsOneWidget);
  });

  testWidgets('batch Perlu revisi: alasan tampil dan tombol Perbaiki membuka form mode perbaiki', (tester) async {
    await bukaDetail(tester, 'BR-2611-009');
    expect(find.text('Foto timbangan tidak terlihat jelas. Mohon unggah ulang.'), findsOneWidget);
    expect(find.text('Belum ditentukan admin'), findsOneWidget);

    await tester.tap(find.text('Perbaiki batch'));
    await tester.pumpAndSettle();
    expect(tester.widget<LayarCatatBatch>(find.byType(LayarCatatBatch)).kodeRevisi, 'BR-2611-009');
  });

  testWidgets('batch Ditolak: alasan dan tahap terakhir sebelum ditolak', (tester) async {
    await bukaDetail(tester, 'BR-2611-007');
    expect(find.text('Batch ditolak'), findsOneWidget);
    expect(find.text('Material tercampur plastik dan kuah berminyak.'), findsOneWidget);
    expect(find.text('Batch berhenti di tahap Tersedia karena ditolak.'), findsOneWidget);
  });

  testWidgets('riwayat ditampilkan dari yang terbaru', (tester) async {
    await bukaDetail(tester, 'BR-2611-001');
    final atas = tester.getTopLeft(find.text('Proses pengolahan selesai')).dy;
    final bawah = tester.getTopLeft(find.text('Diajukan oleh mitra sumber')).dy;
    expect(atas, lessThan(bawah));
    expect(find.text('4 kg'), findsOneWidget); // hasil olahan
  });

  testWidgets('kode yang tidak ada → pesan batch tidak ditemukan', (tester) async {
    await bukaDetail(tester, 'BR-0000-000');
    expect(find.text('Batch tidak ditemukan'), findsOneWidget);
  });
}
