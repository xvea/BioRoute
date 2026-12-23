import 'dart:async';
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

  // Nama isian harus sama persis dengan DTO di backend/src/batch/dto/batch.dto.ts.
  // Nama yang tidak dikenal dibuang oleh backend, jadi salah nama berarti datanya tidak pernah sampai.
  group('nama isian sesuai DTO backend', () {
    test('updateProses mengirim status, beratHasilKg, dan catatanProses', () async {
      final server = ServerPalsu();
      await server.api.updateProses(
        'BR-2612-001',
        tujuan: StatusBatch.selesai,
        beratHasilKg: 2,
        catatan: ' Larva aktif makan. ',
      );
      expect(server.isiTerakhir, {'status': 'Selesai', 'beratHasilKg': 2, 'catatanProses': 'Larva aktif makan.'});
    });

    test('updateProses tanpa berat hasil dan catatan hanya mengirim status', () async {
      final server = ServerPalsu();
      await server.api.updateProses('BR-2612-001', tujuan: StatusBatch.diproses, catatan: '  ');
      expect(server.isiTerakhir, {'status': 'Diproses'});
    });

    test('konfirmasiPenerimaan mengirim beratDiterimaKg dan kondisiTiba', () async {
      final server = ServerPalsu();
      await server.api.konfirmasiPenerimaan('BR-2612-001', beratDiterimaKg: 7.6, kondisiTiba: ['Sesuai kriteria']);
      expect(server.isiTerakhir, {
        'beratDiterimaKg': 7.6,
        'kondisiTiba': ['Sesuai kriteria'],
      });
    });

    test('tolakBatch dan mintaRevisi mengirim alasan', () async {
      final server = ServerPalsu();
      await server.api.tolakBatch('BR-2612-001', ' Material sudah busuk. ');
      expect(server.isiTerakhir, {'alasan': 'Material sudah busuk.'});
      await server.api.mintaRevisi('BR-2612-001', 'Foto kurang jelas.');
      expect(server.isiTerakhir, {'alasan': 'Foto kurang jelas.'});
    });
  });

  // Server Render tidur kalau lama tidak dipakai: awalnya menjawab 502, lalu butuh sekitar 35 detik untuk bangun.
  group('server sedang bangun', () {
    late int jumlahPanggilan;

    /// API yang menjawab dengan [kode] secara berurutan. Kode terakhir dipakai seterusnya, null = tidak pernah menjawab.
    BioRouteApiClient apiMenjawab(List<int?> kode) {
      jumlahPanggilan = 0;
      return BioRouteApiClient(
        baseUrl: 'http://server-palsu/api/v1',
        batasWaktu: const Duration(milliseconds: 20),
        jedaUlang: Duration.zero,
        client: MockClient((_) async {
          final jawaban = kode[jumlahPanggilan < kode.length ? jumlahPanggilan : kode.length - 1];
          jumlahPanggilan++;
          if (jawaban == null) return Completer<http.Response>().future;
          return http.Response(jawaban == 200 ? '{"data": [], "token": "t", "mitra": {}}' : '<html>', jawaban);
        }),
      );
    }

    Matcher gagalDengan(String pesan) =>
        throwsA(isA<ApiException>().having((e) => e.message, 'pesan', contains(pesan)));

    Future<void> tolak(BioRouteApiClient api) => api.tolakBatch('BR-2612-001', 'Material sudah busuk.');

    test('batas waktu bawaan cukup untuk server yang baru bangun', () {
      expect(BioRouteApiClient().batasWaktu, greaterThanOrEqualTo(const Duration(seconds: 45)));
    });

    test('membaca data dan login dicoba lagi sampai server siap', () async {
      expect(await apiMenjawab([502, 503, 200]).ambilDaftarBatch(), isEmpty);
      expect(jumlahPanggilan, 3);
      expect((await apiMenjawab([502, 200]).login('rina@dapursehat.id', 'x')).token, 't');
      expect(jumlahPanggilan, 2);
    });

    test('percobaan ulang ada batasnya', () async {
      await expectLater(apiMenjawab([502]).ambilDaftarBatch(), gagalDengan('Server sedang bangun.'));
      expect(jumlahPanggilan, 6);
    });

    test('kiriman yang mengubah data tidak pernah diulang otomatis', () async {
      await expectLater(tolak(apiMenjawab([502, 200])), gagalDengan('Server sedang bangun.'));
      expect(jumlahPanggilan, 1);
    });

    test('tanpa jawaban: kiriman diingatkan mungkin sudah tersimpan, membaca data cukup coba lagi', () async {
      await expectLater(tolak(apiMenjawab([null])), gagalDengan('mungkin sudah tersimpan'));
      expect(jumlahPanggilan, 1);
      await expectLater(apiMenjawab([null]).ambilDaftarBatch(), gagalDengan('Coba lagi sebentar lagi.'));
    });

    test('tidak ada internet memberi pesan cek koneksi', () async {
      final api = BioRouteApiClient(client: MockClient((_) async => throw http.ClientException('putus')));
      await expectLater(api.ambilDaftarBatch(), gagalDengan('Cek koneksi internetmu'));
    });
  });
}
