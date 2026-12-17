import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/pengolah/layar_beranda_pengolah.dart';
import 'package:bioroute/layar/pengolah/layar_konfirmasi_penerimaan.dart';
import 'package:bioroute/logika/format.dart';
import 'package:bioroute/main.dart';
import 'package:bioroute/navigasi/kerangka_peran.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void ukuranLayar(WidgetTester tester) {
  tester.view.physicalSize = const Size(1290, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<BioRouteState> bukaBeranda(WidgetTester tester, String email) async {
  ukuranLayar(tester);
  final state = BioRouteState()..masuk(email, kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: state,
      child: MaterialApp(theme: buatTema(), home: const LayarBerandaPengolah()),
    ),
  );
  return state;
}

void main() {
  testWidgets('Rumah Maggot: sapaan, total diterima, sedang diolah, dan kapasitas', (tester) async {
    final state = await bukaBeranda(tester, 'budi@rumahmaggot.id');
    expect(find.textContaining(', Budi'), findsOneWidget);
    expect(find.text('Rumah Maggot Banyumas'), findsOneWidget);
    expect(find.text('27 kg', findRichText: true), findsOneWidget);
    expect(find.text('19 kg'), findsOneWidget);
    expect(find.text(formatKg(state.pengguna!.kapasitasKgPerHari)), findsOneWidget);
  });

  testWidgets('ada batch tersedia → kalimat jumlah dan tombol Lihat batch tersedia', (tester) async {
    await bukaBeranda(tester, 'budi@rumahmaggot.id');
    expect(find.text('1 batch baru menunggu keputusan'), findsOneWidget);
    expect(find.text('Lihat batch tersedia'), findsOneWidget);
    expect(find.text('Tidak ada jadwal'), findsOneWidget);
    expect(find.text('1 batch dalam proses'), findsOneWidget);
  });

  testWidgets('Kompos Tani: tidak ada batch tersedia, jadwal serah terima membuka konfirmasi', (tester) async {
    await bukaBeranda(tester, 'agus@kompostani.id');
    expect(find.text('Belum ada batch baru'), findsOneWidget);
    expect(find.text('Lihat batch tersedia'), findsNothing);
    expect(find.text('Jadwal serah terima (1)'), findsOneWidget);
    expect(find.text('Dapur Sehat Purwokerto'), findsOneWidget);
    expect(find.text('15 Nov, 09.00'), findsOneWidget);

    await tester.tap(find.text('Dapur Sehat Purwokerto'));
    await tester.pumpAndSettle();
    expect(tester.widget<LayarKonfirmasiPenerimaan>(find.byType(LayarKonfirmasiPenerimaan)).kode, 'BR-2611-006');
  });

  testWidgets('tombol Lihat batch tersedia memindahkan ke tab Tersedia', (tester) async {
    ukuranLayar(tester);
    final state = BioRouteState()..masuk('budi@rumahmaggot.id', kataSandiDemo);
    await tester.pumpWidget(BioRouteApp(state: state));
    await tester.pump();

    await tester.tap(find.text('Lihat batch tersedia'));
    await tester.pump();
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, TabPengolah.tersedia);
  });
}
