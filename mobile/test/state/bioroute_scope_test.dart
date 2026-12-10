import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/state/bioroute_scope.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Layar kecil untuk test: menampilkan nama pengguna dan tombol keluar.
class LayarUji extends StatelessWidget {
  const LayarUji({super.key});

  @override
  Widget build(BuildContext context) {
    final data = BioRouteScope.of(context);
    return Column(
      children: [
        Text(data.pengguna?.nama ?? 'Belum masuk'),
        TextButton(onPressed: () => BioRouteScope.baca(context).keluar(), child: const Text('Keluar')),
      ],
    );
  }
}

void main() {
  testWidgets('layar membaca state dan digambar ulang saat data berubah', (tester) async {
    final state = BioRouteState()..masuk('rina@dapursehat.id', kataSandiDemo);

    await tester.pumpWidget(
      MaterialApp(
        home: BioRouteScope(state: state, child: const LayarUji()),
      ),
    );
    expect(find.text('Dapur Sehat Purwokerto'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pump();

    expect(find.text('Belum masuk'), findsOneWidget);
  });
}
