import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/widget/deret_foto.dart';
import 'package:bioroute/widget/tata_letak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gambar PNG 1x1 piksel.
const fotoUji =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

Future<void> buka(WidgetTester tester, {required int jumlahFoto, List<String> fotoUrls = const []}) {
  final batch = batchDummy.first.copyWith(jumlahFoto: jumlahFoto, fotoUrls: fotoUrls);
  return tester.pumpWidget(
    MaterialApp(
      theme: buatTema(),
      home: Scaffold(body: DeretFoto(batch: batch)),
    ),
  );
}

void main() {
  testWidgets('foto asli dari sumber ditampilkan, bukan kotak pengganti', (tester) async {
    await buka(tester, jumlahFoto: 2, fotoUrls: [fotoUji, fotoUji]);
    expect(find.byType(Image), findsNWidgets(2));
    expect(find.byType(FotoPlaceholder), findsNothing);
  });

  testWidgets('batch lama tanpa foto asli memakai kotak pengganti sesuai jumlahnya', (tester) async {
    await buka(tester, jumlahFoto: 3);
    expect(find.byType(FotoPlaceholder), findsNWidgets(3));
    expect(find.text('Foto 3'), findsOneWidget);
  });

  testWidgets('foto yang rusak memakai kotak pengganti, foto lain tetap tampil', (tester) async {
    await buka(tester, jumlahFoto: 2, fotoUrls: [fotoUji, 'data:image/jpeg;base64,@@@']);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Foto 2'), findsOneWidget);
  });

  testWidgets('tidak ada foto', (tester) async {
    await buka(tester, jumlahFoto: 0);
    expect(find.text('Tidak ada foto'), findsOneWidget);
  });

  testWidgets('ketuk foto membuka foto satu layar penuh', (tester) async {
    await buka(tester, jumlahFoto: 1, fotoUrls: [fotoUji]);
    await tester.tap(find.byTooltip('Perbesar Foto 1'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('Foto 1'), findsOneWidget);
  });
}
