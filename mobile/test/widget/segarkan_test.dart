import 'package:bioroute/layar/sumber/layar_detail_batch.dart';
import 'package:bioroute/main.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'server_palsu.dart';

Finder labelNavigasi(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  late ServerPalsu server;
  setUp(() => server = ServerPalsu());

  Future<void> buka(WidgetTester tester, String email) async {
    await tester.runAsync(() => server.masuk(email));
    await tester.pumpWidget(BioRouteApp(state: server.state));
    await tester.pumpAndSettle();
  }

  Future<void> tarik(WidgetTester tester, Finder teks) async {
    await tester.fling(teks, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
  }

  void tawarkanKeBudi() => server.batch.add(jsonBatch('BR-2612-001', status: 'Tersedia', pengolahId: 'MTR-102'));

  testWidgets('tarik layar Tersedia: batch baru dari admin muncul', (tester) async {
    await buka(tester, 'budi@rumahmaggot.id');
    await tester.tap(labelNavigasi('Tersedia'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada batch tersedia'), findsOneWidget);

    tawarkanKeBudi();
    await tarik(tester, find.text('Batch Tersedia'));
    expect(find.text('Ampas tahu'), findsOneWidget);
    expect(find.text('Belum ada batch tersedia'), findsNothing);
  });

  testWidgets('pindah tab setelah jeda: data diperbarui sendiri', (tester) async {
    await buka(tester, 'budi@rumahmaggot.id');
    tawarkanKeBudi();
    server.jam = server.jam.add(jedaMuatOtomatis);
    await tester.tap(labelNavigasi('Tersedia'));
    await tester.pumpAndSettle();
    expect(find.text('Ampas tahu'), findsOneWidget);
  });

  testWidgets('kembali membuka aplikasi: data diperbarui sendiri', (tester) async {
    await buka(tester, 'budi@rumahmaggot.id');
    expect(server.jumlahAmbilBatch, 1);
    server.jam = server.jam.add(jedaMuatOtomatis);
    for (final keadaan in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(keadaan);
    }
    await tester.pumpAndSettle();
    expect(server.jumlahAmbilBatch, 2);
  });

  testWidgets('gagal memuat: pita muncul, tombol Coba lagi menghilangkannya', (tester) async {
    await buka(tester, 'rina@dapursehat.id');
    expect(find.text('Coba lagi'), findsNothing);

    server.statusGet = 500;
    await tarik(tester, find.text('Dapur Sehat Purwokerto').first);
    expect(find.text('Data belum diperbarui. Server sedang bermasalah.'), findsOneWidget);

    server.statusGet = 200;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Coba lagi'), findsNothing);
  });

  testWidgets('tarik Detail Batch: status terbaru muncul, gagal memberi pesan', (tester) async {
    server.batch.add(jsonBatch('BR-2612-001'));
    await buka(tester, 'rina@dapursehat.id');
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const LayarDetailBatch(kode: 'BR-2612-001')));
    await tester.pumpAndSettle();
    expect(find.text('Tahap 1 dari 6: Diajukan.'), findsOneWidget);

    server.batch[0] = jsonBatch('BR-2612-001', status: 'Tersedia', pengolahId: 'MTR-102');
    await tarik(tester, find.text('Pelacakan status'));
    expect(find.text('Tahap 2 dari 6: Tersedia.'), findsOneWidget);

    server.statusGet = 500;
    await tarik(tester, find.text('Pelacakan status'));
    expect(find.text('Server sedang bermasalah.'), findsOneWidget);
    expect(find.text('Tahap 2 dari 6: Tersedia.'), findsOneWidget);
  });
}
