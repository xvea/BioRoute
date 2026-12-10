import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/data/master_data_dummy.dart';
import 'package:bioroute/model/batch.dart';
import 'package:bioroute/model/status.dart';
import 'package:bioroute/widget/kartu_batch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bantuan_uji.dart';

Batch batchDengan(String kode) => batchDummy.firstWhere((b) => b.kode == kode);

void main() {
  group('ringkasanStatus', () {
    test('setiap status punya kalimat penjelas', () {
      expect(ringkasanStatus(batchDengan('BR-2611-011')), 'Menunggu persetujuan admin');
      expect(ringkasanStatus(batchDengan('BR-2611-009')), 'Foto timbangan tidak terlihat jelas. Mohon unggah ulang.');
      expect(ringkasanStatus(batchDengan('BR-2611-008')), 'Menunggu keputusan pengolah');
      expect(ringkasanStatus(batchDengan('BR-2611-006')), '15 Nov, 09.00 · Diambil pengolah');
      expect(ringkasanStatus(batchDengan('BR-2611-005')), 'Ditimbang 14,5 kg');
      expect(ringkasanStatus(batchDengan('BR-2611-004')), 'Sedang diolah');
      expect(ringkasanStatus(batchDengan('BR-2611-001')), 'Hasil 4 kg');
      expect(ringkasanStatus(batchDengan('BR-2611-007')), 'Material tercampur plastik dan kuah berminyak.');
    });

    test('batch selesai tanpa berat hasil menampilkan Selesai diolah', () {
      final batch = batchDengan('BR-2611-001').copyWith(beratHasilKg: null);
      expect(ringkasanStatus(batch), 'Selesai diolah');
    });

    test('semua status tercakup', () {
      for (final status in StatusBatch.values) {
        final batch = batchDengan('BR-2611-001').copyWith(status: status);
        expect(ringkasanStatus(batch), isNotEmpty, reason: status.name);
      }
    });
  });

  testWidgets('KartuBatch menampilkan kode, material, kategori, jalur, berat diterima, dan status', (tester) async {
    var diketuk = 0;
    await tester.pumpWidget(
      bungkus(
        KartuBatch(
          batch: batchDengan('BR-2611-005'),
          kategori: kategoriDummy.first,
          jalur: jalurDummy.first,
          onTap: () => diketuk++,
        ),
      ),
    );

    expect(find.textContaining('BR-2611-005'), findsOneWidget);
    expect(find.text('Sisa sayur & buah · Kompos'), findsOneWidget);
    // Berat yang tampil adalah hasil timbang (14,5), bukan laporan (15)
    expect(find.textContaining('14,5'), findsWidgets);
    expect(find.text('Diterima di tujuan'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);

    await tester.tap(find.byType(KartuBatch));
    expect(diketuk, 1);
  });

  testWidgets('tanpa onTap, panah kanan tidak ditampilkan', (tester) async {
    await tester.pumpWidget(bungkus(KartuBatch(batch: batchDengan('BR-2611-011'))));
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.text('Kategori · Jalur'), findsOneWidget);
  });
}
