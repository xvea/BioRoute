import 'dart:async';
import 'dart:convert';

import 'package:bioroute/data/api_client.dart';
import 'package:bioroute/data/mitra_dummy.dart';
import 'package:bioroute/model/mitra.dart';
import 'package:bioroute/state/bioroute_state.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Server palsu untuk test: menjawab seperti backend tanpa internet, isinya bisa diubah di tengah test.
class ServerPalsu {
  /// Isi `GET /batch`. Ubah untuk meniru perubahan dari HP lain atau web admin.
  final batch = <Map<String, Object?>>[];

  /// Berapa kali daftar batch diminta.
  int jumlahAmbilBatch = 0;

  /// Kode status untuk semua GET. Selain 200 berarti gagal.
  int statusGet = 200;

  /// Kalau diisi, jawaban `GET /batch` ditahan sampai penahan ini selesai.
  Completer<void>? tahanBatch;

  /// Kalau diisi, jawaban login dan semua kiriman ditahan. Datanya sendiri sudah tersimpan di server.
  Completer<void>? tahanKirim;

  /// Semua kiriman yang mengubah data, contoh "POST /batch/BR-2612-001/terima".
  final kiriman = <String>[];

  /// Jam yang dipakai state, bisa dimajukan.
  DateTime jam = DateTime.parse('2026-12-23T17:00:00+07:00');

  late final api = BioRouteApiClient(baseUrl: 'http://server-palsu/api/v1', client: MockClient(_jawab));
  late final state = BioRouteState(api: api, jam: () => jam);

  /// State yang sudah masuk dan sudah mengambil data pertama.
  Future<BioRouteState> masuk(String email) async {
    await state.masuk(email, kataSandiDemo);
    return state;
  }

  Future<http.Response> _jawab(http.Request permintaan) async {
    final jalur = permintaan.url.path.replaceFirst('/api/v1', '');
    if (jalur == '/auth/login') {
      await tahanKirim?.future;
      final email = (jsonDecode(permintaan.body) as Map<String, dynamic>)['email'];
      final mitra = mitraDummy.firstWhere((m) => m.email == email);
      return _json({'token': 'token-${mitra.id}', 'mitra': _jsonMitra(mitra)});
    }
    if (permintaan.method != 'GET') return _simpan(permintaan, jalur);
    if (statusGet != 200) return _json({'message': 'Server sedang bermasalah.'}, statusGet);
    switch (jalur) {
      case '/mitra':
        return _json({'data': mitraDummy.map(_jsonMitra).toList()});
      case '/batch':
        jumlahAmbilBatch++;
        final isi = {'data': List.of(batch)}; // isi saat diminta, bukan saat dijawab
        await tahanBatch?.future;
        return _json(isi);
      default:
        return _json({
          'kategori': [
            {'id': 'KAT-01', 'nama': 'Sisa sayur'},
          ],
          'jalur': [
            {'id': 'JLR-01', 'nama': 'Kompos'},
            {'id': 'JLR-02', 'nama': 'BSF / Maggot'},
          ],
        });
    }
  }

  Future<http.Response> _simpan(http.Request permintaan, String jalur) async {
    kiriman.add('${permintaan.method} $jalur');
    final isi = permintaan.body.isEmpty ? <String, dynamic>{} : jsonDecode(permintaan.body) as Map<String, dynamic>;
    final bagian = jalur.split('/'); // ['', 'batch', kode, aksi]
    final Map<String, Object?> jawaban;
    if (jalur == '/batch') {
      final baru = jsonBatch('BR-2612-${(batch.length + 1).toString().padLeft(3, '0')}', nama: isi['namaMaterial']);
      batch.add(baru);
      jawaban = {'data': baru};
    } else if (bagian[1] == 'batch') {
      final diubah = batch.firstWhere((b) => b['kode'] == bagian[2]);
      diubah['status'] = switch (bagian.last) {
        'terima' => 'Dijadwalkan',
        'tolak' => 'Ditolak',
        'revisi' => 'Perlu revisi',
        'penerimaan' => 'Diterima di tujuan',
        _ => isi['status'],
      };
      jawaban = {'data': diubah};
    } else {
      jawaban = {'ok': true, 'mitra': _jsonMitra(mitraDummy.first)};
    }
    await tahanKirim?.future;
    return _json(jawaban);
  }

  static http.Response _json(Object isi, [int status = 200]) =>
      http.Response(jsonEncode(isi), status, headers: {'content-type': 'application/json; charset=utf-8'});

  static Map<String, Object?> _jsonMitra(Mitra m) => {
    'id': m.id,
    'nama': m.nama,
    'peran': m.peran.kodeApi,
    'penanggungJawab': m.penanggungJawab,
    'telepon': m.telepon,
    'email': m.email,
    'alamat': m.alamat,
    'kecamatan': m.kecamatan,
    'statusVerifikasi': m.statusVerifikasi.label,
    'diajukanPada': m.diajukanPada.toUtc().toIso8601String(),
    'jalurId': m.jalurId,
  };
}

/// Batch milik Rina (MTR-001) dalam bentuk JSON seperti jawaban backend.
Map<String, Object?> jsonBatch(
  String kode, {
  Object? nama = 'Ampas tahu',
  String status = 'Diajukan',
  String? pengolahId,
}) => {
  'kode': kode,
  'sumberId': 'MTR-001',
  'kategoriId': 'KAT-01',
  'jalurId': 'JLR-02',
  'pengolahId': pengolahId,
  'namaMaterial': nama,
  'beratKg': 8,
  'metode': 'Diambil pengolah',
  'status': status,
  'diajukanPada': '2026-12-23T09:00:00.000Z',
  'riwayat': [
    {'waktu': '2026-12-23T09:00:00.000Z', 'keterangan': 'Diajukan oleh mitra sumber'},
  ],
};
