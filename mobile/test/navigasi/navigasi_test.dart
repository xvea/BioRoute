import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/akun/layar_login.dart';
import 'package:bioroute/main.dart';
import 'package:bioroute/navigasi/kerangka_peran.dart';
import 'package:bioroute/navigasi/kerangka_tab.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Test ini hanya memakai bagian Paket 1 (gerbang, kerangka, navigasi bawah),
// jadi tetap berlaku walaupun isi layar diganti oleh Paket 2–4.

Finder labelNavigasi(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

int tabAktif(WidgetTester tester) => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

Future<BioRouteState> bukaAplikasi(WidgetTester tester, {String? email}) async {
  final state = BioRouteState();
  if (email != null) state.masuk(email, kataSandiDemo);
  await tester.pumpWidget(BioRouteApp(state: state));
  await tester.pump();
  return state;
}

void main() {
  testWidgets('belum masuk → layar masuk', (tester) async {
    await bukaAplikasi(tester);
    expect(find.byType(LayarLogin), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Mitra Sumber mendapat tab Beranda, Catat, Batch, Profil', (tester) async {
    await bukaAplikasi(tester, email: 'rina@dapursehat.id');
    expect(find.byType(KerangkaSumber), findsOneWidget);
    for (final label in ['Beranda', 'Catat', 'Batch', 'Profil']) {
      expect(labelNavigasi(label), findsOneWidget, reason: label);
    }
    expect(tabAktif(tester), TabSumber.beranda);

    await tester.tap(labelNavigasi('Batch'));
    await tester.pump();
    expect(tabAktif(tester), TabSumber.batch);
  });

  testWidgets('tab Batch Mitra Sumber menampilkan jumlah batch Perlu revisi', (tester) async {
    await bukaAplikasi(tester, email: 'rina@dapursehat.id');
    final ikonBatch = find.ancestor(of: labelNavigasi('Batch'), matching: find.byType(NavigationDestination));
    expect(find.descendant(of: ikonBatch, matching: find.text('1')), findsWidgets);
  });

  testWidgets('Mitra Pengolah mendapat tab Beranda, Tersedia, Penerimaan, Profil dengan jumlah batch tersedia', (
    tester,
  ) async {
    await bukaAplikasi(tester, email: 'budi@rumahmaggot.id');
    expect(find.byType(KerangkaPengolah), findsOneWidget);
    for (final label in ['Beranda', 'Tersedia', 'Penerimaan', 'Profil']) {
      expect(labelNavigasi(label), findsOneWidget, reason: label);
    }
    final ikonTersedia = find.ancestor(of: labelNavigasi('Tersedia'), matching: find.byType(NavigationDestination));
    expect(find.descendant(of: ikonTersedia, matching: find.text('1')), findsWidgets);
  });

  testWidgets('jumlah di tab ikut berubah saat data berubah', (tester) async {
    final state = await bukaAplikasi(tester, email: 'budi@rumahmaggot.id');
    state.tolakBatch('BR-2611-008', 'Material terlalu basah.');
    await tester.pump();
    final ikonTersedia = find.ancestor(of: labelNavigasi('Tersedia'), matching: find.byType(NavigationDestination));
    expect(find.descendant(of: ikonTersedia, matching: find.text('1')), findsNothing);
  });

  testWidgets('keluar → kembali ke layar masuk', (tester) async {
    final state = await bukaAplikasi(tester, email: 'rina@dapursehat.id');
    state.keluar();
    await tester.pump();
    expect(find.byType(LayarLogin), findsOneWidget);
    expect(find.byType(KerangkaSumber), findsNothing);
  });

  testWidgets('KerangkaTab.pindah menutup layar yang terbuka lalu pindah tab', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buatTema(),
        home: KerangkaTab(
          tab: [
            ItemTab(
              label: 'Satu',
              ikon: Icons.looks_one_outlined,
              ikonAktif: Icons.looks_one,
              layar: Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => Scaffold(
                        body: TextButton(
                          onPressed: () => KerangkaTab.pindah(context, 1),
                          child: const Text('Ke tab dua'),
                        ),
                      ),
                    ),
                  ),
                  child: const Text('Buka layar'),
                ),
              ),
            ),
            const ItemTab(
              label: 'Dua',
              ikon: Icons.looks_two_outlined,
              ikonAktif: Icons.looks_two,
              layar: Text('Isi tab dua'),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Buka layar'));
    await tester.pumpAndSettle();
    expect(find.text('Ke tab dua'), findsOneWidget);

    await tester.tap(find.text('Ke tab dua'));
    await tester.pumpAndSettle();
    expect(find.text('Ke tab dua'), findsNothing);
    expect(tabAktif(tester), 1);
  });

  testWidgets('KerangkaTab.pindah mengabaikan nomor tab yang tidak ada', (tester) async {
    await bukaAplikasi(tester, email: 'rina@dapursehat.id');
    KerangkaTab.pindah(tester.element(find.byType(NavigationBar)), 9);
    await tester.pump();
    expect(tabAktif(tester), TabSumber.beranda);
  });
}
