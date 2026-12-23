import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../model/batch.dart';
import '../model/master_data.dart';
import '../model/mitra.dart';
import '../model/status.dart';

/// Error yang dikembalikan dari backend REST API BioRoute.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Hasil login mitra dari `POST /api/v1/auth/login`.
class HasilLoginApi {
  const HasilLoginApi({required this.token, required this.mitra});

  final String token;
  final Mitra mitra;
}

/// Hasil master data dari `GET /api/v1/master-data`.
class HasilMasterDataApi {
  const HasilMasterDataApi({
    required this.kategori,
    required this.jalur,
    required this.parameter,
  });

  final List<KategoriMaterial> kategori;
  final List<JalurPemanfaatan> jalur;
  final ParameterVerifikasi parameter;
}

/// Mengubah waktu ke teks UTC (berakhiran `Z`) sebelum dikirim ke backend.
///
/// Tanpa penanda zona, server yang berjalan di UTC akan membaca jam 13.00 WIB sebagai 13.00 UTC (= 20.00 WIB).
String waktuUntukApi(DateTime waktu) => waktu.toUtc().toIso8601String();

/// HTTP client untuk seluruh endpoint BioRoute Backend (`/api/v1`).
///
/// Secara default mengarah ke `http://10.0.2.2:4000/api/v1` (Android Emulator) atau
/// `http://localhost:4000/api/v1` (Web/Desktop), dan bisa dioverride lewat
/// `--dart-define=API_BASE_URL=https://...`.
class BioRouteApiClient {
  BioRouteApiClient({
    String? baseUrl,
    http.Client? client,
    this.batasWaktu = const Duration(seconds: 60),
    this.jedaUlang = const Duration(seconds: 5),
  })
      : baseUrl = (baseUrl ?? _defaultBaseUrl()).replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client();

  static const _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String _defaultBaseUrl() {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kIsWeb) return 'http://localhost:4000/api/v1';
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:4000/api/v1';
    return 'http://localhost:4000/api/v1';
  }

  final String baseUrl;

  /// Lama menunggu satu jawaban. Server Render tidur kalau lama tidak dipakai dan butuh sekitar 35 detik untuk bangun.
  final Duration batasWaktu;

  /// Jeda sebelum mencoba lagi saat server menjawab 502/503/504 (masih bangun).
  final Duration jedaUlang;

  static const _maksPercobaan = 6;
  static const _kodeBelumBangun = {502, 503, 504};

  final http.Client _client;
  String? _token;

  String? get token => _token;

  set token(String? value) {
    _token = value;
  }

  Map<String, String> _headers() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Future<http.Response> _kirim(String method, Uri uri, String? isi) => switch (method) {
    'GET' => _client.get(uri, headers: _headers()),
    'POST' => _client.post(uri, headers: _headers(), body: isi),
    'PUT' => _client.put(uri, headers: _headers(), body: isi),
    'PATCH' => _client.patch(uri, headers: _headers(), body: isi),
    _ => throw ArgumentError('HTTP method tidak didukung: $method'),
  };

  /// [bolehDiulang] hanya untuk permintaan yang aman dikirim dua kali (membaca data dan login).
  /// Kiriman yang mengubah data tidak diulang otomatis, supaya tidak tersimpan dobel.
  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool? bolehDiulang,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final isi = body != null ? jsonEncode(body) : null;
    final amanDiulang = bolehDiulang ?? method == 'GET';
    late http.Response response;
    for (var percobaan = 1; percobaan <= _maksPercobaan; percobaan++) {
      try {
        response = await _kirim(method, uri, isi).timeout(batasWaktu);
      } on TimeoutException {
        throw ApiException(
          amanDiulang
              ? 'Server belum menjawab. Coba lagi sebentar lagi.'
              : 'Server belum menjawab, jadi datamu mungkin sudah tersimpan. Cek dulu sebelum mengirim lagi.',
        );
      } on Exception {
        throw const ApiException('Tidak bisa terhubung ke server. Cek koneksi internetmu, lalu coba lagi.');
      }
      if (!amanDiulang || !_kodeBelumBangun.contains(response.statusCode)) break;
      if (percobaan < _maksPercobaan) await Future<void>.delayed(jedaUlang);
    }
    if (_kodeBelumBangun.contains(response.statusCode)) {
      throw ApiException('Server sedang bangun. Coba lagi sekitar 1 menit lagi.', statusCode: response.statusCode);
    }

    Map<String, dynamic> data = const {};
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          data = decoded;
        }
      } catch (_) {
        // Abaikan jika bukan JSON
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final rawMsg = data['message'];
      final message = rawMsg is List
          ? rawMsg.map((e) => e.toString()).join(', ')
          : (rawMsg?.toString() ?? 'Permintaan gagal (${response.statusCode}).');
      throw ApiException(message, statusCode: response.statusCode);
    }

    return data;
  }

  // ---------- Auth ----------

  Future<HasilLoginApi> login(String email, String kataSandi) async {
    final data = await _request('POST', '/auth/login', bolehDiulang: true, body: {
      'email': email.trim(),
      'password': kataSandi,
    });
    final token = data['token'] as String?;
    final mitraJson = data['mitra'] as Map<String, dynamic>?;
    if (token == null || mitraJson == null) {
      throw const ApiException('Akun ini bukan akun mitra. Gunakan akun Mitra Sumber atau Mitra Pengolah.');
    }
    _token = token;
    return HasilLoginApi(token: token, mitra: Mitra.fromJson(mitraJson));
  }

  Future<Mitra> registerMitra({
    required PeranMitra peran,
    required String nama,
    required String penanggungJawab,
    required String telepon,
    required String email,
    required String alamat,
    required String kecamatan,
    String? kataSandi,
    List<String> kategoriIds = const [],
    double? estimasiKgPerHari,
    String? jalurId,
    double? kapasitasKgPerHari,
  }) async {
    final data = await _request('POST', '/auth/register', body: {
      'peran': peran.kodeApi,
      'nama': nama.trim(),
      'penanggungJawab': penanggungJawab.trim(),
      'telepon': telepon.trim(),
      'email': email.trim(),
      if (kataSandi != null && kataSandi.isNotEmpty) 'kataSandi': kataSandi,
      'alamat': alamat.trim(),
      'kecamatan': kecamatan.trim(),
      if (peran == PeranMitra.sumber) 'kategoriIds': kategoriIds,
      if (peran == PeranMitra.sumber && estimasiKgPerHari != null) 'estimasiKgPerHari': estimasiKgPerHari,
      if (peran == PeranMitra.pengolah && jalurId != null) 'jalurId': jalurId,
      if (peran == PeranMitra.pengolah && kapasitasKgPerHari != null) 'kapasitasKgPerHari': kapasitasKgPerHari,
    });
    return Mitra.fromJson(data['mitra'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    final permintaan = _request('POST', '/auth/logout');
    // Token langsung dibuang, tidak menunggu jawaban server. Kalau menunggu, token akun berikutnya bisa ikut terhapus.
    _token = null;
    try {
      await permintaan;
    } catch (_) {
      // Tidak apa-apa kalau server tidak terjangkau, token di HP sudah dibuang
    }
  }

  // ---------- Master Data & Mitra ----------

  Future<HasilMasterDataApi> ambilMasterData() async {
    final data = await _request('GET', '/master-data');
    final kategori = (data['kategori'] as List<dynamic>? ?? const [])
        .map((e) => KategoriMaterial.fromJson(e as Map<String, dynamic>))
        .toList();
    final jalur = (data['jalur'] as List<dynamic>? ?? const [])
        .map((e) => JalurPemanfaatan.fromJson(e as Map<String, dynamic>))
        .toList();
    final parameter = ParameterVerifikasi.fromJson(
      (data['parameter'] as Map<String, dynamic>?) ?? const {},
    );
    return HasilMasterDataApi(kategori: kategori, jalur: jalur, parameter: parameter);
  }

  Future<List<Mitra>> ambilDaftarMitra() async {
    final data = await _request('GET', '/mitra');
    return (data['data'] as List<dynamic>? ?? const [])
        .map((e) => Mitra.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---------- Batch ----------

  Future<List<Batch>> ambilDaftarBatch() async {
    final data = await _request('GET', '/batch');
    return (data['data'] as List<dynamic>? ?? const [])
        .map((e) => Batch.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Batch> ajukanBatch({
    required String kategoriId,
    required String jalurId,
    required String namaMaterial,
    required double beratKg,
    required MetodeSerah metode,
    int jumlahFoto = 0,
    List<String> fotoUrls = const [],
    List<String> kondisi = const [],
    String? catatan,
    DateTime? waktuDihasilkan,
  }) async {
    final data = await _request('POST', '/batch', body: {
      'kategoriId': kategoriId,
      'jalurId': jalurId,
      'namaMaterial': namaMaterial.trim(),
      'beratKg': beratKg,
      'metode': metode.label,
      'jumlahFoto': fotoUrls.isNotEmpty ? fotoUrls.length : jumlahFoto,
      if (fotoUrls.isNotEmpty) 'fotoUrls': fotoUrls,
      'kondisi': kondisi,
      if (catatan != null && catatan.trim().isNotEmpty) 'catatan': catatan.trim(),
      if (waktuDihasilkan != null) 'waktuDihasilkan': waktuUntukApi(waktuDihasilkan),
    });
    return Batch.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Batch> perbaikiBatch(
    String kode, {
    required String kategoriId,
    required String jalurId,
    required String namaMaterial,
    required double beratKg,
    required MetodeSerah metode,
    int jumlahFoto = 0,
    List<String> fotoUrls = const [],
    List<String> kondisi = const [],
    String? catatan,
    DateTime? waktuDihasilkan,
  }) async {
    final data = await _request('PUT', '/batch/${Uri.encodeComponent(kode)}', body: {
      'kategoriId': kategoriId,
      'jalurId': jalurId,
      'namaMaterial': namaMaterial.trim(),
      'beratKg': beratKg,
      'metode': metode.label,
      'jumlahFoto': fotoUrls.isNotEmpty ? fotoUrls.length : jumlahFoto,
      if (fotoUrls.isNotEmpty) 'fotoUrls': fotoUrls,
      'kondisi': kondisi,
      if (catatan != null && catatan.trim().isNotEmpty) 'catatan': catatan.trim(),
      if (waktuDihasilkan != null) 'waktuDihasilkan': waktuUntukApi(waktuDihasilkan),
    });
    return Batch.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Batch> terimaBatch(String kode, {required MetodeSerah metode, required DateTime jadwal}) async {
    final data = await _request('POST', '/batch/${Uri.encodeComponent(kode)}/terima', body: {
      'metode': metode.label,
      'jadwalSerah': waktuUntukApi(jadwal),
    });
    return Batch.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Batch> tolakBatch(String kode, String alasan) async {
    final data = await _request('POST', '/batch/${Uri.encodeComponent(kode)}/tolak', body: {
      'alasan': alasan.trim(),
    });
    return Batch.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Batch> mintaRevisi(String kode, String alasan) async {
    final data = await _request('POST', '/batch/${Uri.encodeComponent(kode)}/revisi', body: {
      'alasan': alasan.trim(),
    });
    return Batch.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Batch> konfirmasiPenerimaan(
    String kode, {
    required double beratDiterimaKg,
    List<String> kondisiTiba = const [],
  }) async {
    final data = await _request('POST', '/batch/${Uri.encodeComponent(kode)}/penerimaan', body: {
      'beratDiterimaKg': beratDiterimaKg,
      'kondisiTiba': kondisiTiba,
    });
    return Batch.fromJson(data['data'] as Map<String, dynamic>);
  }

  Future<Batch> updateProses(
    String kode, {
    required StatusBatch tujuan,
    double? beratHasilKg,
    String? catatan,
  }) async {
    final data = await _request('PATCH', '/batch/${Uri.encodeComponent(kode)}/proses', body: {
      'status': tujuan.label,
      if (beratHasilKg != null) 'beratHasilKg': beratHasilKg,
      if (catatan != null && catatan.trim().isNotEmpty) 'catatanProses': catatan.trim(),
    });
    return Batch.fromJson(data['data'] as Map<String, dynamic>);
  }
}
