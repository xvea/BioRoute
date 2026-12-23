import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/sumber/layar_batch_terkirim.dart';
import 'package:bioroute/layar/sumber/layar_catat_batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Membuka layar catat. Mode revisi dibuka dari halaman awal (seperti dari Detail Batch) supaya bisa diganti layar Terkirim.
Future<BioRouteState> bukaCatat(WidgetTester tester, {String? kodeRevisi}) async {
  tester.view.physicalSize = const Size(1290, 9000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);
  Future<String?> fotoUji() async => 'data:image/jpeg;base64,';
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: state,
      child: MaterialApp(
        theme: buatTema(),
        home: kodeRevisi == null
            ? LayarCatatBatch(ambilFoto: fotoUji)
            : Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LayarCatatBatch(kodeRevisi: kodeRevisi, ambilFoto: fotoUji),
                    ),
                  ),
                  child: const Text('Buka perbaikan'),
                ),
              ),
      ),
    ),
  );
  if (kodeRevisi != null) {
    await tester.tap(find.text('Buka perbaikan'));
    await tester.pumpAndSettle();
  }
  return state;
}

Future<void> lanjut(WidgetTester tester) async {
  await tester.tap(find.text('Lanjutkan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tanpa foto tidak bisa lanjut ke langkah 2', (tester) async {
    await bukaCatat(tester);
    await tester.tap(find.text('Sisa produksi'));
    await lanjut(tester);
    expect(find.text('Tambahkan minimal 1 foto material.'), findsOneWidget);
    expect(find.text('Waktu dihasilkan'), findsNothing);
  });

  testWidgets('alur lengkap 3 langkah mengajukan batch baru lalu membuka layar Terkirim', (tester) async {
    final state = await bukaCatat(tester);
    final jumlahAwal = state.batchSaya.length;

    // Langkah 1: foto dan jenis (nama material terisi otomatis dari kategori)
    await tester.tap(find.text('Tambah foto'));
    await tester.pump();
    await tester.tap(find.text('Sisa produksi'));
    await tester.pump();
    expect(find.widgetWithText(TextField, 'Sisa produksi'), findsOneWidget);
    await lanjut(tester);

    // Langkah 2: berat dan kondisi
    await tester.enterText(find.byKey(const Key('isian-berat')), '8,5');
    await tester.tap(find.text('Sudah terpilah'));
    await lanjut(tester);

    // Langkah 3: jalur dan kirim
    await tester.tap(find.text('BSF / Maggot'));
    await tester.pump();
    expect(find.text('8,5 kg'), findsOneWidget); // ringkasan
    await tester.tap(find.text('Kirim batch'));
    await tester.pumpAndSettle();

    expect(find.byType(LayarBatchTerkirim), findsOneWidget);
    expect(state.batchSaya.length, jumlahAwal + 1);
    final baru = state.batchSaya.first;
    expect(baru.status, StatusBatch.diajukan);
    expect(baru.kategoriId, 'KAT-02');
    expect(baru.jalurId, 'JLR-02');
    expect(baru.beratKg, 8.5);
    expect(baru.jumlahFoto, 1);
    expect(baru.kondisi, ['Sudah terpilah']);
    expect(baru.metode, MetodeSerah.diambilPengolah);
  });

  testWidgets('setelah terkirim, form kembali kosong di langkah 1', (tester) async {
    await bukaCatat(tester);
    await tester.tap(find.text('Tambah foto'));
    await tester.tap(find.text('Sisa sayur & buah'));
    await lanjut(tester);
    await tester.enterText(find.byKey(const Key('isian-berat')), '3');
    await tester.tap(find.text('Bebas plastik'));
    await lanjut(tester);
    await tester.tap(find.text('Kompos'));
    await tester.tap(find.text('Kirim batch'));
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.byType(LayarBatchTerkirim))).pop();
    await tester.pumpAndSettle();
    expect(find.text('Tambah foto'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('isian-nama-material'))).controller!.text, isEmpty);
  });

  testWidgets('langkah 2 tanpa kondisi ditolak, kondisi berisiko memunculkan peringatan', (tester) async {
    await bukaCatat(tester);
    await tester.tap(find.text('Tambah foto'));
    await tester.tap(find.text('Makanan olahan'));
    await lanjut(tester);
    await tester.enterText(find.byKey(const Key('isian-berat')), '4');
    await lanjut(tester);
    expect(find.text('Pilih minimal satu kondisi material.'), findsOneWidget);

    await tester.tap(find.text('Tercampur minyak'));
    await tester.pump();
    expect(find.textContaining('berisiko ditolak'), findsOneWidget);
  });

  testWidgets('tombol − dan + mengubah berat 0,5 kg, tombol Kembali ke langkah sebelumnya', (tester) async {
    await bukaCatat(tester);
    await tester.tap(find.text('Tambah foto'));
    await tester.tap(find.text('Sisa sayur & buah'));
    await lanjut(tester);

    await tester.tap(find.byTooltip('Tambah 0,5 kg'));
    await tester.tap(find.byTooltip('Tambah 0,5 kg'));
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('isian-berat'))).controller!.text, '1');

    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Foto material'), findsOneWidget);
  });

  testWidgets('foto bisa dihapus lagi', (tester) async {
    await bukaCatat(tester);
    await tester.tap(find.text('Tambah foto'));
    await tester.pump();
    await tester.tap(find.text('Tambah foto'));
    await tester.pump();
    expect(find.byTooltip('Hapus foto 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus foto 2'));
    await tester.pump();
    expect(find.byTooltip('Hapus foto 2'), findsNothing);
    expect(find.byTooltip('Hapus foto 1'), findsOneWidget);
  });

  testWidgets('mode perbaiki: isian terisi dari batch, alasan tampil, lalu batch diajukan ulang', (tester) async {
    final state = await bukaCatat(tester, kodeRevisi: 'BR-2611-009');
    expect(find.text('Perbaiki Batch BR-2611-009'), findsOneWidget);
    expect(find.text('Foto timbangan tidak terlihat jelas. Mohon unggah ulang.'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Campuran sisa dapur'), findsOneWidget);

    await tester.tap(find.text('Tambah foto'));
    await lanjut(tester);
    await lanjut(tester);
    await tester.tap(find.text('Ajukan ulang'));
    await tester.pumpAndSettle();

    final batch = state.batchByKode('BR-2611-009')!;
    expect(batch.status, StatusBatch.diajukan);
    expect(batch.alasan, isNull);
    expect(batch.jumlahFoto, 2);
    expect(find.text('Batch berhasil diajukan ulang'), findsOneWidget);
  });
}
