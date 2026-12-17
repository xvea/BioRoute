import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/pengolah/layar_konfirmasi_penerimaan.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const emailAgus = 'agus@kompostani.id'; // Kompos Tani Lestari (MTR-101), punya BR-2611-006 Dijadwalkan

/// Membuka layar Konfirmasi Penerimaan di atas layar awal, supaya tombol simpan bisa menutup layar.
Future<BioRouteState> buka(WidgetTester tester, String kode) async {
  tester.view.physicalSize = const Size(1290, 7200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = BioRouteState()..masuk(emailAgus, kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(
        theme: buatTema(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => LayarKonfirmasiPenerimaan(kode: kode))),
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

bool chipTerpilih(WidgetTester tester, String label) =>
    tester.widget<FilterChip>(find.widgetWithText(FilterChip, label)).selected;

void main() {
  testWidgets('menampilkan batch, laporan sumber, jadwal, dan petugas penerima', (tester) async {
    await buka(tester, 'BR-2611-006');
    expect(find.text('Sisa sayur'), findsOneWidget);
    expect(find.text('Dapur Sehat Purwokerto'), findsOneWidget);
    expect(find.text('10 kg dilaporkan'), findsOneWidget);
    expect(find.text('15 Nov, 09.00 WIB'), findsOneWidget);
    expect(find.text('Diambil pengolah'), findsOneWidget);
    expect(find.text('Agus Santoso'), findsOneWidget);
    expect(find.text('Kompos Tani Lestari'), findsOneWidget);
  });

  testWidgets('selisih dihitung langsung saat berat diketik: masih dalam toleransi', (tester) async {
    await buka(tester, 'BR-2611-006');
    await tester.enterText(find.byKey(const Key('isian-berat-diterima')), '9,6');
    await tester.pump();
    expect(find.text('Lebih ringan 0,4 kg dari laporan sumber (-4%)'), findsOneWidget);
    expect(find.text('Masih dalam toleransi 2,5 kg yang ditetapkan admin.'), findsOneWidget);
  });

  testWidgets('selisih di atas toleransi diberi peringatan', (tester) async {
    await buka(tester, 'BR-2611-006');
    await tester.enterText(find.byKey(const Key('isian-berat-diterima')), '6');
    await tester.pump();
    expect(find.text('Lebih ringan 4 kg dari laporan sumber (-40%)'), findsOneWidget);
    expect(find.textContaining('Di atas toleransi 2,5 kg'), findsOneWidget);
  });

  testWidgets('berat dan kondisi wajib diisi sebelum disimpan', (tester) async {
    final data = await buka(tester, 'BR-2611-006');
    await tester.tap(find.text('Simpan penerimaan'));
    await tester.pump();
    expect(find.text('Berat wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('isian-berat-diterima')), '9,6');
    await tester.tap(find.text('Simpan penerimaan'));
    await tester.pump();
    expect(find.text('Pilih minimal satu kondisi material saat tiba.'), findsOneWidget);
    expect(data.batchByKode('BR-2611-006')!.status, StatusBatch.dijadwalkan);
  });

  testWidgets('kondisi bermasalah melepas "Sesuai kriteria" dan memunculkan peringatan', (tester) async {
    await buka(tester, 'BR-2611-006');
    await tester.tap(find.text('Sesuai kriteria'));
    await tester.pump();
    expect(chipTerpilih(tester, 'Sesuai kriteria'), isTrue);

    await tester.tap(find.text('Terlalu basah'));
    await tester.pump();
    expect(chipTerpilih(tester, 'Sesuai kriteria'), isFalse);
    expect(chipTerpilih(tester, 'Terlalu basah'), isTrue);
    expect(find.textContaining('Kondisi ini akan tercatat di riwayat batch'), findsOneWidget);
  });

  testWidgets('simpan penerimaan → batch Diterima di tujuan, riwayat bertambah, layar ditutup', (tester) async {
    final data = await buka(tester, 'BR-2611-006');
    await tester.enterText(find.byKey(const Key('isian-berat-diterima')), '9,6');
    await tester.tap(find.text('Wadah rusak'));
    await tester.tap(find.text('Ada kontaminasi'));
    await tester.tap(find.text('Simpan penerimaan'));
    await tester.pumpAndSettle();

    final batch = data.batchByKode('BR-2611-006')!;
    expect(batch.status, StatusBatch.diterima);
    expect(batch.beratDiterimaKg, 9.6);
    expect(batch.kondisiTiba, ['Ada kontaminasi', 'Wadah rusak']);
    expect(batch.riwayat.last.keterangan, 'Tiba dan ditimbang 9,6 kg');
    expect(find.byType(LayarKonfirmasiPenerimaan), findsNothing);
    expect(find.text('Penerimaan BR-2611-006 disimpan: 9,6 kg.'), findsOneWidget);
  });

  testWidgets('batch yang sudah ditimbang tidak bisa dikonfirmasi lagi', (tester) async {
    await buka(tester, 'BR-2611-005');
    expect(find.text('Penerimaan sudah dicatat'), findsOneWidget);
    expect(find.textContaining('Berat diterima: 14,5 kg'), findsOneWidget);
    expect(find.text('Simpan penerimaan'), findsNothing);
    expect(find.byKey(const Key('isian-berat-diterima')), findsNothing);
  });

  testWidgets('kode yang tidak ada → pesan batch tidak ditemukan', (tester) async {
    await buka(tester, 'BR-0000-000');
    expect(find.text('Batch tidak ditemukan'), findsOneWidget);
  });
}
