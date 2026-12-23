import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/main.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Layar kecil untuk test: menampilkan nama pengguna, berapa kali digambar, dan tombol keluar.
class LayarUji extends StatelessWidget {
  const LayarUji({super.key, required this.hitungGambar});

  final void Function() hitungGambar;

  @override
  Widget build(BuildContext context) {
    hitungGambar();
    final data = context.watch<BioRouteState>();
    return Column(
      children: [
        Text(data.pengguna?.nama ?? 'Belum masuk'),
        TextButton(onPressed: () => context.read<BioRouteState>().keluar(), child: const Text('Keluar')),
      ],
    );
  }
}

/// Layar kecil yang hanya memakai read (tidak berlangganan perubahan).
class LayarBacaSaja extends StatelessWidget {
  const LayarBacaSaja({super.key, required this.hitungGambar});

  final void Function() hitungGambar;

  @override
  Widget build(BuildContext context) {
    hitungGambar();
    return TextButton(onPressed: () => context.read<BioRouteState>().keluar(), child: const Text('Keluar saja'));
  }
}

void main() {
  testWidgets('context.watch membaca state dan layar digambar ulang saat data berubah', (tester) async {
    final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);
    var digambar = 0;

    await tester.pumpWidget(
      ChangeNotifierProvider<BioRouteState>.value(
        value: state,
        child: MaterialApp(home: LayarUji(hitungGambar: () => digambar++)),
      ),
    );
    expect(find.text('Dapur Sehat Purwokerto'), findsOneWidget);
    expect(digambar, 1);

    await tester.tap(find.text('Keluar'));
    await tester.pump();

    expect(state.pengguna, isNull);
    expect(find.text('Belum masuk'), findsOneWidget);
    expect(digambar, 2);
  });

  testWidgets('context.read hanya memanggil aksi tanpa membuat layar digambar ulang', (tester) async {
    final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);
    var digambar = 0;

    await tester.pumpWidget(
      ChangeNotifierProvider<BioRouteState>.value(
        value: state,
        child: MaterialApp(home: LayarBacaSaja(hitungGambar: () => digambar++)),
      ),
    );
    await tester.tap(find.text('Keluar saja'));
    await tester.pump();

    expect(state.pengguna, isNull);
    expect(digambar, 1);
  });

  testWidgets('BioRouteApp tanpa state membuat state sendiri terhubung ke API (tanpa data dummy)', (tester) async {
    await tester.pumpWidget(const BioRouteApp());
    final konteks = tester.element(find.byType(MaterialApp));
    final state = Provider.of<BioRouteState>(konteks, listen: false);
    expect(state.semuaBatch, isEmpty);
    expect(state.pengguna, isNull);
  });

  testWidgets('BioRouteApp memakai state dari luar kalau diberikan', (tester) async {
    final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);
    await tester.pumpWidget(BioRouteApp(state: state));
    final konteks = tester.element(find.byType(MaterialApp));
    expect(Provider.of<BioRouteState>(konteks, listen: false), same(state));
  });
}
