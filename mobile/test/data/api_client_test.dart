import 'dart:convert';

import 'package:bioroute/data/api_client.dart';
import 'package:bioroute/data/batch_dummy.dart';
import 'package:bioroute/model/status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Client palsu: menyimpan isi permintaan terakhir dan menjawab dengan satu batch, tanpa internet.
class ServerPalsu {
  Map<String, dynamic> isiTerakhir = {};

  late final api = BioRouteApiClient(
    baseUrl: 'http://server-palsu/api/v1',
    client: MockClient((permintaan) async {
      isiTerakhir = jsonDecode(permintaan.body) as Map<String, dynamic>;
      final batch = batchDummy.first;
      return http.Response(
        jsonEncode({
          'ok': true,
          'data': {
            'kode': batch.kode,
            'sumberId': batch.sumberId,
            'kategoriId': batch.kategoriId,
            'jalurId': batch.jalurId,
            'namaMaterial': batch.namaMaterial,
            'beratKg': batch.beratKg,
            'metode': batch.metode.label,
            'status': batch.status.label,
            'diajukanPada': '2026-12-23T09:00:00.000Z',
            'riwayat': <Object>[],
          },
        }),
        200,
      );
    }),
  );
}

void main() {
  // Waktu HP (lokal) seperti yang dihasilkan pemilih tanggal dan jam
  final waktuHp = DateTime(2026, 12, 23, 13);

  /// Teks waktu harus punya penanda UTC dan menunjuk saat yang sama dengan pilihan pengguna.
  void cekWaktu(Object? teks) {
    expect(teks, isA<String>().having((t) => t.endsWith('Z'), 'berakhiran Z', isTrue));
    expect(DateTime.parse(teks! as String).isAtSameMomentAs(waktuHp), isTrue);
  }

  test('waktuUntukApi mengubah 13.00 WIB menjadi 06.00 UTC', () {
    expect(waktuUntukApi(DateTime.parse('2026-12-23T13:00:00+07:00')), '2026-12-23T06:00:00.000Z');
    cekWaktu(waktuUntukApi(waktuHp));
  });

  test('ajukanBatch mengirim waktu dihasilkan dengan penanda UTC', () async {
    final server = ServerPalsu();
    await server.api.ajukanBatch(
      kategoriId: 'KAT-02',
      jalurId: 'JLR-02',
      namaMaterial: 'Ampas tahu',
      beratKg: 8,
      metode: MetodeSerah.diambilPengolah,
      waktuDihasilkan: waktuHp,
    );
    cekWaktu(server.isiTerakhir['waktuDihasilkan']);
  });

  test('perbaikiBatch mengirim waktu dihasilkan dengan penanda UTC', () async {
    final server = ServerPalsu();
    await server.api.perbaikiBatch(
      'BR-2612-001',
      kategoriId: 'KAT-02',
      jalurId: 'JLR-02',
      namaMaterial: 'Ampas tahu',
      beratKg: 8,
      metode: MetodeSerah.diambilPengolah,
      waktuDihasilkan: waktuHp,
    );
    cekWaktu(server.isiTerakhir['waktuDihasilkan']);
  });

  test('terimaBatch mengirim jadwal serah dengan penanda UTC', () async {
    final server = ServerPalsu();
    await server.api.terimaBatch('BR-2612-001', metode: MetodeSerah.diambilPengolah, jadwal: waktuHp);
    cekWaktu(server.isiTerakhir['jadwalSerah']);
  });
}
