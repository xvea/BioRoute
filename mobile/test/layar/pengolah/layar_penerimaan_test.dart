import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/pengolah/layar_konfirmasi_penerimaan.dart';
import 'package:bioroute/layar/pengolah/layar_penerimaan.dart';
import 'package:bioroute/layar/pengolah/layar_update_proses.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const emailAgus = 'agus@kompostani.id'; // MTR-101: BR-2611-006 Dijadwalkan, 005 Diterima, 001 Selesai

Future<BioRouteState> buka(WidgetTester tester, {BioRouteState? state}) async {
  tester.view.physicalSize = const Size(1290, 7200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = (state ?? BioRouteState())..masuk(emailAgus, kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(theme: buatTema(), home: const LayarPenerimaan()),
    ),
  );
  return data;
}

bool chipTerpilih(WidgetTester tester, String label) =>
    tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  testWidgets('chip menampilkan jumlah per tahap, tab awal Terjadwal', (tester) async {
    await buka(tester);
    expect(find.text('Terjadwal (1)'), findsOneWidget);
    expect(find.text('Di tujuan (1)'), findsOneWidget);
    expect(find.text('Diproses (0)'), findsOneWidget);
    expect(find.text('Selesai (1)'), findsOneWidget);
    expect(chipTerpilih(tester, 'Terjadwal (1)'), isTrue);
    expect(find.text('Sisa sayur'), findsOneWidget);
    expect(find.text('15 Nov, 09.00'), findsOneWidget);
    expect(find.text('Dilaporkan sumber'), findsOneWidget);
  });

  testWidgets('Konfirmasi tiba membuka layar timbang untuk batch itu', (tester) async {
    await buka(tester);
    await tester.tap(find.text('Konfirmasi tiba'));
    await tester.pumpAndSettle();
    expect(tester.widget<LayarKonfirmasiPenerimaan>(find.byType(LayarKonfirmasiPenerimaan)).kode, 'BR-2611-006');
  });

  testWidgets('tab Di tujuan: berat timbang dan tombol Update proses', (tester) async {
    await buka(tester);
    await tester.ensureVisible(find.text('Di tujuan (1)'));
    await tester.tap(find.text('Di tujuan (1)'));
    await tester.pump();
    expect(find.text('Kulit pisang dan pepaya'), findsOneWidget);
    expect(find.text('14,5 kg'), findsOneWidget);

    await tester.tap(find.text('Update proses'));
    await tester.pumpAndSettle();
    expect(tester.widget<LayarUpdateProses>(find.byType(LayarUpdateProses)).kode, 'BR-2611-005');
  });

  testWidgets('tab Selesai: hasil olahan dan tombol Lihat proses', (tester) async {
    await buka(tester);
    await tester.ensureVisible(find.text('Selesai (1)'));
    await tester.tap(find.text('Selesai (1)'));
    await tester.pump();
    expect(find.text('Sisa sayur dan kulit buah'), findsOneWidget);
    expect(find.text('Hasil olahan'), findsOneWidget);
    expect(find.text('4 kg'), findsOneWidget);
    expect(find.text('Lihat proses'), findsOneWidget);
  });

  testWidgets('tab kosong menampilkan pesan', (tester) async {
    await buka(tester);
    await tester.ensureVisible(find.text('Diproses (0)'));
    await tester.tap(find.text('Diproses (0)'));
    await tester.pump();
    expect(find.text('Tidak ada yang diolah'), findsOneWidget);
  });

  testWidgets('kalau tidak ada jadwal, tab awal pindah ke tab berjalan yang ada isinya', (tester) async {
    final tanpaJadwal = batchDummy.where((b) => b.kode != 'BR-2611-006').toList();
    await buka(tester, state: BioRouteState(batch: tanpaJadwal));
    expect(find.text('Terjadwal (0)'), findsOneWidget);
    expect(chipTerpilih(tester, 'Di tujuan (1)'), isTrue);
    expect(find.text('Kulit pisang dan pepaya'), findsOneWidget);
  });

  testWidgets('daftar ikut berubah setelah penerimaan dicatat', (tester) async {
    final data = await buka(tester);
    data.konfirmasiPenerimaan('BR-2611-006', beratDiterimaKg: 9.6, kondisiTiba: ['Sesuai kriteria']);
    await tester.pump();
    expect(find.text('Terjadwal (0)'), findsOneWidget);
    expect(find.text('Di tujuan (2)'), findsOneWidget);
  });
}
