import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/widget/kepala_aplikasi.dart';
import 'package:bioroute/widget/tata_letak.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantuan_uji.dart';

void main() {
  testWidgets('KepalaAplikasi menampilkan peran dan inisial, avatar bisa diketuk', (tester) async {
    var diketuk = 0;
    final rina = mitraDummy.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: buatTema(),
        home: Scaffold(
          appBar: KepalaAplikasi(pengguna: rina, onAvatar: () => diketuk++),
        ),
      ),
    );
    expect(find.text('BioRoute'), findsOneWidget);
    expect(find.text('MITRA SUMBER'), findsOneWidget);
    await tester.tap(find.text('DS'));
    expect(diketuk, 1);
  });

  testWidgets('KepalaBagian menampilkan jumlah dan tautan aksi', (tester) async {
    var diketuk = 0;
    await tester.pumpWidget(
      bungkus(KepalaBagian(judul: 'Batch terbaru', jumlah: 3, teksAksi: 'Lihat semua', onAksi: () => diketuk++)),
    );
    expect(find.text('3 batch'), findsOneWidget);
    await tester.tap(find.text('Lihat semua'));
    expect(diketuk, 1);
  });

  testWidgets('TampilanKosong menampilkan judul, pesan, dan tombol opsional', (tester) async {
    await tester.pumpWidget(
      bungkus(
        TampilanKosong(
          ikon: Icons.inbox_outlined,
          judul: 'Belum ada batch',
          pesan: 'Batch yang kamu catat akan muncul di sini.',
          aksi: FilledButton(onPressed: () {}, child: const Text('Catat batch')),
        ),
      ),
    );
    expect(find.text('Belum ada batch'), findsOneWidget);
    expect(find.text('Batch yang kamu catat akan muncul di sini.'), findsOneWidget);
    expect(find.text('Catat batch'), findsOneWidget);
  });

  testWidgets('BarisInfo dan KotakInfo menampilkan teksnya', (tester) async {
    await tester.pumpWidget(
      bungkus(
        const Column(
          children: [
            BarisInfo(label: 'Berat dilaporkan', nilai: '12 kg'),
            KotakInfo(judul: 'Catatan', teks: teksKeamananMaterial, jenis: JenisInfo.peringatan),
          ],
        ),
      ),
    );
    expect(find.text('Berat dilaporkan'), findsOneWidget);
    expect(find.text('12 kg'), findsOneWidget);
    expect(find.text(teksKeamananMaterial), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('BilahAksiBawah membagi lebar sama rata untuk dua tombol', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buatTema(),
        home: Scaffold(
          bottomNavigationBar: BilahAksiBawah(
            children: [
              OutlinedButton(onPressed: () {}, child: const Text('Tolak')),
              FilledButton(onPressed: () {}, child: const Text('Terima')),
            ],
          ),
        ),
      ),
    );
    final lebarTolak = tester.getSize(find.byType(OutlinedButton)).width;
    final lebarTerima = tester.getSize(find.byType(FilledButton)).width;
    expect(lebarTolak, lebarTerima);
  });

  testWidgets('FotoPlaceholder menampilkan ikon gambar dan label', (tester) async {
    await tester.pumpWidget(bungkus(const FotoPlaceholder(label: 'Foto 1')));
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.text('Foto 1'), findsOneWidget);
  });

  testWidgets('tampilkanPesan memunculkan snackbar dan pesan baru menggantikan yang lama', (tester) async {
    await tester.pumpWidget(
      bungkus(
        Builder(
          builder: (context) => Column(
            children: [
              TextButton(onPressed: () => tampilkanPesan(context, 'Pesan pertama'), child: const Text('A')),
              TextButton(onPressed: () => tampilkanPesan(context, 'Gagal', error: true), child: const Text('B')),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('A'));
    await tester.pump();
    expect(find.text('Pesan pertama'), findsOneWidget);

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('Pesan pertama'), findsNothing);
    expect(find.text('Gagal'), findsOneWidget);
  });
}
