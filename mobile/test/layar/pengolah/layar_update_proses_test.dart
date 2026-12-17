import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/pengolah/layar_update_proses.dart';
import 'package:bioroute/logika/penerimaan.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const emailBudi = 'budi@rumahmaggot.id'; // Rumah Maggot Banyumas (MTR-102)
const emailAgus = 'agus@kompostani.id'; // Kompos Tani Lestari (MTR-101)

/// Membuka layar Update Proses di atas layar awal, supaya tombol simpan bisa menutup layar.
Future<BioRouteState> buka(WidgetTester tester, String kode, {String email = emailBudi}) async {
  tester.view.physicalSize = const Size(1290, 7200);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final data = BioRouteState()..masuk(email, kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: data,
      child: MaterialApp(
        theme: buatTema(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LayarUpdateProses(kode: kode))),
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

Set<TahapProses> tahapTerpilih(WidgetTester tester) =>
    tester.widget<SegmentedButton<TahapProses>>(find.byType(SegmentedButton<TahapProses>)).selected;

void main() {
  testWidgets('menampilkan batch, garis waktu dari riwayat, dan catatan proses yang sudah ada', (tester) async {
    await buka(tester, 'BR-2611-004');
    expect(find.text('BR-2611-004'), findsOneWidget);
    expect(find.text('Ampas tahu'), findsOneWidget);
    expect(find.text('19 kg diterima'), findsOneWidget);
    expect(find.text('10 Nov 2026, 08.30 WIB · Bobot 19 kg'), findsOneWidget);
    expect(find.text('Saat ini'), findsOneWidget);
    expect(find.text('Belum dimulai'), findsOneWidget);
    expect(find.text('Mulai diberikan ke larva umur 7 hari.'), findsOneWidget);
    expect(tahapTerpilih(tester), {TahapProses.diproses});
  });

  testWidgets('tahap sebelumnya (Antre) tidak bisa dipilih lagi', (tester) async {
    await buka(tester, 'BR-2611-004');
    await tester.tap(find.text('Antre'));
    await tester.pump();
    expect(tahapTerpilih(tester), {TahapProses.diproses});
  });

  testWidgets('pilih Selesai + berat hasil → batch selesai dan layar ditutup', (tester) async {
    final data = await buka(tester, 'BR-2611-004');
    await tester.tap(find.text('Selesai'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('isian-berat-hasil')), '6,5');
    await tester.tap(find.text('Simpan update'));
    await tester.pumpAndSettle();

    final batch = data.batchByKode('BR-2611-004')!;
    expect(batch.status, StatusBatch.selesai);
    expect(batch.beratHasilKg, 6.5);
    expect(batch.riwayat.last.keterangan, 'Proses pengolahan selesai');
    expect(find.byType(LayarUpdateProses), findsNothing);
    expect(find.text('Update proses BR-2611-004 disimpan: Selesai.'), findsOneWidget);
  });

  testWidgets('berat hasil lebih dari berat diterima ditolak', (tester) async {
    final data = await buka(tester, 'BR-2611-004');
    await tester.enterText(find.byKey(const Key('isian-berat-hasil')), '25');
    await tester.tap(find.text('Simpan update'));
    await tester.pump();
    expect(find.text('Berat hasil tidak boleh lebih dari berat diterima (19 kg).'), findsOneWidget);
    expect(data.batchByKode('BR-2611-004')!.status, StatusBatch.diproses);
    expect(find.byType(LayarUpdateProses), findsOneWidget);
  });

  testWidgets('simpan tanpa perubahan → pesan dari aturan state', (tester) async {
    await buka(tester, 'BR-2611-004');
    await tester.tap(find.text('Simpan update'));
    await tester.pump();
    expect(find.text('Tidak ada perubahan untuk disimpan.'), findsOneWidget);
  });

  testWidgets('batch Diterima di tujuan (Antre) → mulai diproses', (tester) async {
    final data = await buka(tester, 'BR-2611-005', email: emailAgus);
    expect(tahapTerpilih(tester), {TahapProses.antre});
    await tester.tap(find.text('Diproses'));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('isian-catatan-proses')), 'Ditumpuk di bedeng kompos 2.');
    await tester.tap(find.text('Simpan update'));
    await tester.pumpAndSettle();

    final batch = data.batchByKode('BR-2611-005')!;
    expect(batch.status, StatusBatch.diproses);
    expect(batch.catatanProses, 'Ditumpuk di bedeng kompos 2.');
    expect(batch.riwayat.last.keterangan, 'Mulai diproses');
  });

  testWidgets('batch Selesai hanya ditampilkan, tanpa tombol simpan', (tester) async {
    await buka(tester, 'BR-2611-002');
    expect(find.text('Hasil pengolahan'), findsOneWidget);
    expect(find.text('2,5 kg'), findsOneWidget);
    expect(find.text('Proses batch ini sudah selesai dan tidak bisa diubah lagi.'), findsOneWidget);
    expect(find.text('Simpan update'), findsNothing);
    expect(find.byType(SegmentedButton<TahapProses>), findsNothing);
  });

  testWidgets('kode yang tidak ada → pesan batch tidak ditemukan', (tester) async {
    await buka(tester, 'BR-0000-000');
    expect(find.text('Batch tidak ditemukan'), findsOneWidget);
  });
}
