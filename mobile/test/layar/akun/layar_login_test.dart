import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/layar/akun/layar_daftar.dart';
import 'package:bioroute/layar/akun/layar_login.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Future<BioRouteState> bukaLogin(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1290, 2796);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final state = BioRouteState();
  await tester.pumpWidget(
    ChangeNotifierProvider<BioRouteState>.value(
      value: state,
      child: MaterialApp(theme: buatTema(), home: const LayarLogin()),
    ),
  );
  return state;
}

Future<void> isiDanMasuk(WidgetTester tester, String email, String sandi) async {
  await tester.enterText(find.byKey(const Key('isian-email')), email);
  await tester.enterText(find.byKey(const Key('isian-sandi')), sandi);
  await tester.tap(find.text('Masuk'));
  await tester.pump();
}

void main() {
  testWidgets('email dan kata sandi benar → pengguna masuk', (tester) async {
    final state = await bukaLogin(tester);
    await isiDanMasuk(tester, 'rina@dapursehat.id', kataSandiDemo);
    expect(state.pengguna?.id, 'MTR-001');
  });

  testWidgets('kata sandi salah → pesan error tampil dan pengguna tidak masuk', (tester) async {
    final state = await bukaLogin(tester);
    await isiDanMasuk(tester, 'rina@dapursehat.id', 'salah');
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    expect(state.sudahMasuk, isFalse);
  });

  testWidgets('akun yang belum diverifikasi mendapat pesan menunggu verifikasi', (tester) async {
    await bukaLogin(tester);
    await isiDanMasuk(tester, 'hendra@dapurorganik.id', kataSandiDemo);
    expect(find.textContaining('menunggu verifikasi'), findsOneWidget);
  });

  testWidgets('ikon mata menampilkan dan menyembunyikan kata sandi', (tester) async {
    await bukaLogin(tester);
    bool tersembunyi() => tester.widget<EditableText>(find.byType(EditableText).last).obscureText;
    expect(tersembunyi(), isTrue);
    await tester.tap(find.byTooltip('Tampilkan kata sandi'));
    await tester.pump();
    expect(tersembunyi(), isFalse);
  });

  testWidgets('lembar akun demo mengisi email dan kata sandi', (tester) async {
    final state = await bukaLogin(tester);
    await tester.tap(find.text('Lihat akun demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rumah Maggot Banyumas'));
    await tester.pumpAndSettle();

    expect(find.text('budi@rumahmaggot.id'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(state.pengguna?.id, 'MTR-102');
  });

  testWidgets('tautan daftar membuka layar Daftar Mitra', (tester) async {
    await bukaLogin(tester);
    await tester.tap(find.text('Daftar sebagai mitra'));
    await tester.pumpAndSettle();
    expect(find.byType(LayarDaftar), findsOneWidget);
  });
}
