import 'package:bioroute/model/master_data.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/tema/warna.dart';
import 'package:bioroute/widget/ikon_kategori.dart';
import 'package:bioroute/widget/kartu.dart';
import 'package:bioroute/widget/route_badge.dart';
import 'package:bioroute/widget/status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantuan_uji.dart';

const kompos = JalurPemanfaatan(id: 'JLR-01', nama: 'Kompos', deskripsi: '-', materialDiterima: '-');
const maggot = JalurPemanfaatan(id: 'JLR-02', nama: 'BSF / Maggot', deskripsi: '-', materialDiterima: '-');

void main() {
  group('warna lencana status', () {
    test('sama dengan web: Selesai hijau tua bertulisan putih, Ditolak merah, Dijadwalkan biru', () {
      expect(gayaStatusBatch(StatusBatch.selesai).latar, Warna.brandTua);
      expect(gayaStatusBatch(StatusBatch.selesai).teks, Warna.latar);
      expect(gayaStatusBatch(StatusBatch.ditolak).teks, Warna.bahaya);
      expect(gayaStatusBatch(StatusBatch.dijadwalkan).teks, Warna.info);
      expect(gayaStatusBatch(StatusBatch.perluRevisi).latar, Warna.peringatanMuda);
      expect(gayaStatusBatch(StatusBatch.diproses).teks, Warna.aksenTua);
    });

    test('status verifikasi: Menunggu kuning, Terverifikasi hijau, Ditolak merah', () {
      expect(gayaStatusVerifikasi(StatusVerifikasi.menunggu).teks, Warna.peringatan);
      expect(gayaStatusVerifikasi(StatusVerifikasi.terverifikasi).teks, Warna.sukses);
      expect(gayaStatusVerifikasi(StatusVerifikasi.ditolak).teks, Warna.bahaya);
    });
  });

  testWidgets('StatusBadge dan VerifikasiBadge menampilkan label status', (tester) async {
    await tester.pumpWidget(
      bungkus(
        const Column(
          children: [
            StatusBadge(status: StatusBatch.diterima),
            VerifikasiBadge(status: StatusVerifikasi.terverifikasi),
          ],
        ),
      ),
    );
    expect(find.text('Diterima di tujuan'), findsOneWidget);
    expect(find.text('Terverifikasi'), findsOneWidget);
  });

  group('RouteBadge', () {
    test('jalurKompos mengenali nama Kompos tanpa peduli huruf besar', () {
      expect(jalurKompos(kompos), isTrue);
      expect(jalurKompos(maggot), isFalse);
      expect(jalurKompos(null), isFalse);
    });

    testWidgets('Kompos hijau, BSF / Maggot biru, jalur kosong tetap tampil', (tester) async {
      await tester.pumpWidget(
        bungkus(
          const Column(
            children: [
              RouteBadge(jalur: kompos),
              RouteBadge(jalur: maggot),
              RouteBadge(jalur: null),
            ],
          ),
        ),
      );
      Color warnaTeks(String label) => tester.widget<Text>(find.text(label)).style!.color!;
      expect(warnaTeks('Kompos'), Warna.sukses);
      expect(warnaTeks('BSF / Maggot'), Warna.info);
      expect(find.text('Jalur tidak dikenal'), findsOneWidget);
    });
  });

  group('IkonKategori', () {
    test('setiap kategori bawaan punya ikon sendiri, kategori baru memakai ikon umum', () {
      final ikon = ['KAT-01', 'KAT-02', 'KAT-03', 'KAT-04'].map(ikonUntukKategori).toSet();
      expect(ikon, hasLength(4));
      expect(ikonUntukKategori('KAT-05'), Icons.category_outlined);
      expect(ikonUntukKategori(null), Icons.category_outlined);
    });

    testWidgets('kotak berubah hijau saat terpilih', (tester) async {
      await tester.pumpWidget(bungkus(const IkonKategori(kategoriId: 'KAT-01', terpilih: true)));
      final kotak = tester.widget<Container>(find.byType(Container).first);
      expect((kotak.decoration! as BoxDecoration).color, Warna.brand);
    });
  });

  testWidgets('Kartu bisa diketuk kalau onTap diisi', (tester) async {
    var diketuk = 0;
    await tester.pumpWidget(bungkus(Kartu(onTap: () => diketuk++, child: const Text('Isi kartu'))));
    await tester.tap(find.text('Isi kartu'));
    expect(diketuk, 1);
  });
}
