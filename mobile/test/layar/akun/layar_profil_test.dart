import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/akun/layar_profil.dart';
import 'package:bioroute/logika/format.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<BioRouteState> bukaProfil(WidgetTester tester, String email) async {
  tester.view.physicalSize = const Size(1290, 5000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = BioRouteState()..masuk(email, kataSandiDemo);
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: state,
      child: MaterialApp(theme: buatTema(), home: const LayarProfil()),
    ),
  );
  return state;
}

void main() {
  testWidgets('profil Mitra Sumber menampilkan data akun dan kategori residu', (tester) async {
    await bukaProfil(tester, 'rina@dapursehat.id');
    expect(find.text('Dapur Sehat Purwokerto'), findsOneWidget);
    expect(find.text('Terverifikasi'), findsOneWidget);
    expect(find.text('Rina Marlina'), findsOneWidget);
    expect(find.text('Sisa sayur & buah, Sisa produksi, Campuran terpilah'), findsOneWidget);
    expect(find.text('15 kg'), findsOneWidget);
  });

  testWidgets('profil Mitra Pengolah menampilkan jalur dan kapasitas', (tester) async {
    final state = await bukaProfil(tester, 'budi@rumahmaggot.id');
    expect(find.text('Layanan pengolahan'), findsOneWidget);
    expect(find.text('BSF / Maggot'), findsOneWidget);
    expect(find.text(formatKg(state.pengguna!.kapasitasKgPerHari)), findsOneWidget);
  });

  testWidgets('keluar meminta konfirmasi; Batal tetap masuk, Keluar mengosongkan pengguna', (tester) async {
    final state = await bukaProfil(tester, 'rina@dapursehat.id');

    await tester.tap(find.widgetWithText(OutlinedButton, 'Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari akun?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(state.sudahMasuk, isTrue);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();
    expect(state.sudahMasuk, isFalse);
  });
}
