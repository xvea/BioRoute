import 'package:flutter/foundation.dart';

import '../data/api_client.dart';
import '../data/batch_dummy.dart';
import '../data/master_data_dummy.dart';
import '../data/mitra_dummy.dart';
import '../logika/format.dart';
import '../logika/hitung.dart';
import '../logika/validasi.dart';
import '../model/batch.dart';
import '../model/master_data.dart';
import '../model/mitra.dart';
import '../model/status.dart';

/// Hasil sebuah aksi: berhasil (boleh membawa batch yang diubah) atau gagal dengan pesan untuk pengguna.
class HasilAksi {
  const HasilAksi.berhasil([this.batch]) : pesanError = null;
  const HasilAksi.gagal(String pesan) : pesanError = pesan, batch = null;

  final String? pesanError;
  final Batch? batch;

  bool get berhasil => pesanError == null;
}

/// Panjang maksimal catatan proses (P6).
const maksPanjangCatatanProses = 200;

/// Jeda paling singkat antara dua pengambilan data otomatis, supaya server dan kuota internet tidak terbebani
/// saat pengguna sering berpindah tab. Tarik layar untuk memperbarui tidak kena jeda ini.
const jedaMuatOtomatis = Duration(seconds: 15);

/// Seluruh data aplikasi dan aksi yang mengubahnya, mirip BioRouteReducer di web.
///
/// Saat [api] diberikan (aplikasi sungguhan di `main.dart`), seluruh data diambil dari dan disimpan
/// ke backend NestJS (`/api/v1`) tanpa data dummy.
/// Saat [api] null (unit test), state berjalan in-memory untuk pengujian terisolasi.
class BioRouteState extends ChangeNotifier {
  BioRouteState({
    BioRouteApiClient? api,
    List<Mitra>? mitra,
    List<Batch>? batch,
    List<KategoriMaterial>? kategori,
    List<JalurPemanfaatan>? jalur,
    ParameterVerifikasi? parameter,
    DateTime Function()? jam,
  }) : _api = api,
       _mitra = api != null ? [] : [...(mitra ?? mitraDummy)],
       _batch = api != null ? [] : [...(batch ?? batchDummy)],
       _kategori = api != null ? [] : [...(kategori ?? kategoriDummy)],
       _jalur = api != null ? [] : [...(jalur ?? jalurDummy)],
       _parameter = parameter ?? parameterDummy,
       _jam = jam ?? DateTime.now;

  final BioRouteApiClient? _api;
  final List<Mitra> _mitra;
  final List<Batch> _batch;
  List<KategoriMaterial> _kategori;
  List<JalurPemanfaatan> _jalur;
  ParameterVerifikasi _parameter;

  // Sumber waktu "sekarang". Di unit test diganti jam palsu supaya hasilnya selalu sama.
  final DateTime Function() _jam;

  Mitra? _pengguna;
  bool _sedangMemuat = false;
  String? _errorMuat;
  DateTime? _terakhirMuat;

  // Pengambilan data yang sedang berjalan, supaya dua permintaan bersamaan cukup dilayani sekali
  Future<void>? _muatBerjalan;

  // Bertambah saat pengguna keluar: jawaban server untuk akun sebelumnya diabaikan
  int _sesi = 0;

  // Bertambah saat batch diubah dari HP ini: jawaban server yang diminta sebelum itu sudah ketinggalan
  int _versiBatch = 0;

  // ---------- Data untuk dibaca layar ----------

  /// Mitra yang sedang masuk (null = belum masuk).
  Mitra? get pengguna => _pengguna;

  bool get sudahMasuk => _pengguna != null;

  bool get sedangMemuat => _sedangMemuat;

  /// Pesan kalau pengambilan data terakhir gagal (null = berhasil). Data lama tetap ditampilkan.
  String? get errorMuat => _errorMuat;

  /// true kalau data dari server sudah pernah berhasil diambil sejak pengguna masuk.
  bool get pernahMuat => _terakhirMuat != null;

  List<KategoriMaterial> get kategori => List.unmodifiable(_kategori);

  List<JalurPemanfaatan> get jalur => List.unmodifiable(_jalur);

  ParameterVerifikasi get parameter => _parameter;

  List<Mitra> get semuaMitra => List.unmodifiable(_mitra);

  List<Batch> get semuaBatch => List.unmodifiable(_batch);

  /// Kategori yang boleh dipilih di form catat (kategori nonaktif disembunyikan).
  List<KategoriMaterial> get kategoriAktif => _kategori.where((k) => k.aktif).toList();

  List<JalurPemanfaatan> get jalurAktif => _jalur.where((j) => j.aktif).toList();

  Mitra? mitraById(String? id) => _cari(_mitra, (m) => m.id == id);

  KategoriMaterial? kategoriById(String? id) => _cari(_kategori, (k) => k.id == id);

  JalurPemanfaatan? jalurById(String? id) => _cari(_jalur, (j) => j.id == id);

  Batch? batchByKode(String? kode) => _cari(_batch, (b) => b.kode == kode);

  /// Semua batch milik Mitra Sumber yang sedang masuk, terbaru di atas.
  List<Batch> get batchSaya => urutTerbaru(_batch.where((b) => b.sumberId == _pengguna?.id));

  /// Semua batch yang pernah ditawarkan ke Mitra Pengolah yang sedang masuk.
  List<Batch> get batchPengolah =>
      urutTerbaru(_batch.where((b) => b.pengolahId != null && b.pengolahId == _pengguna?.id));

  /// Batch yang ditawarkan admin dan menunggu keputusan pengolah (P2).
  List<Batch> get batchTersedia => batchPengolah.where((b) => b.status == StatusBatch.tersedia).toList();

  /// Batch yang sudah diterima pengolah dan sedang dalam serah terima atau proses (P4).
  List<Batch> get batchPenerimaan => batchPengolah
      .where((b) => const {StatusBatch.dijadwalkan, StatusBatch.diterima, StatusBatch.diproses}.contains(b.status))
      .toList();

  // ---------- Sinkronisasi Backend ----------

  /// Mengambil master data (kategori, jalur, parameter) dari backend sebelum login (dipakai form Daftar).
  Future<void> muatMasterData() async {
    final api = _api;
    if (api == null) return;
    try {
      final master = await api.ambilMasterData();
      _kategori = master.kategori;
      _jalur = master.jalur;
      _parameter = master.parameter;
      if (!sudahMasuk) _errorMuat = null;
      notifyListeners();
    } on ApiException catch (e) {
      if (sudahMasuk) return; // setelah masuk, muatUlangData yang mengurus data dan pesannya
      _errorMuat = e.message;
      notifyListeners();
    }
  }

  /// Mengambil ulang master data, daftar mitra, dan daftar batch dari backend.
  /// Kalau gagal, data lama tetap dipakai dan alasannya ada di [errorMuat].
  Future<void> muatUlangData() {
    final api = _api;
    if (api == null) return Future.value();
    final berjalan = _muatBerjalan;
    if (berjalan != null) return berjalan;

    late final Future<void> baru;
    baru = _ambilSemuaData(api).whenComplete(() {
      if (identical(_muatBerjalan, baru)) _muatBerjalan = null;
    });
    return _muatBerjalan = baru;
  }

  /// Seperti [muatUlangData], tapi dilewati kalau data baru saja diambil (lihat [jedaMuatOtomatis]).
  /// Dipanggil saat pengguna berpindah tab atau kembali membuka aplikasi.
  Future<void> muatOtomatis() async {
    if (!sudahMasuk) return;
    final terakhir = _terakhirMuat;
    if (terakhir != null && _jam().difference(terakhir) < jedaMuatOtomatis) return;
    await muatUlangData();
  }

  Future<void> _ambilSemuaData(BioRouteApiClient api) async {
    final sesi = _sesi;
    _sedangMemuat = true;
    notifyListeners();
    try {
      List<Object> hasil;
      int versi;
      // Diulang kalau pengguna mengubah batch selagi menunggu, supaya perubahannya tidak tertimpa data lama
      do {
        versi = _versiBatch;
        hasil = await Future.wait<Object>([api.ambilMasterData(), api.ambilDaftarMitra(), api.ambilDaftarBatch()]);
        if (sesi != _sesi) return;
      } while (versi != _versiBatch);

      final master = hasil[0] as HasilMasterDataApi;
      _kategori = master.kategori;
      _jalur = master.jalur;
      _parameter = master.parameter;
      _mitra
        ..clear()
        ..addAll(hasil[1] as List<Mitra>);
      _batch
        ..clear()
        ..addAll(hasil[2] as List<Batch>);
      _errorMuat = null;
      _terakhirMuat = _jam();
    } on ApiException catch (e) {
      if (sesi != _sesi) return;
      _errorMuat = e.statusCode == 401 ? 'Sesi sudah berakhir. Keluar lalu masuk lagi.' : e.message;
    } finally {
      if (sesi == _sesi) {
        _sedangMemuat = false;
        notifyListeners();
      }
    }
  }

  // ---------- Akun ----------

  /// Masuk dengan akun mitra. Akun yang belum diverifikasi atau ditolak admin tidak bisa masuk.
  Future<HasilAksi> masuk(String email, String kataSandi) async {
    final emailBersih = email.trim().toLowerCase();
    if (emailBersih.isEmpty) return const HasilAksi.gagal('Email wajib diisi.');
    if (kataSandi.isEmpty) return const HasilAksi.gagal('Kata sandi wajib diisi.');

    final api = _api;
    if (api != null) {
      try {
        final loginRes = await api.login(emailBersih, kataSandi);
        _pengguna = loginRes.mitra;
        await muatUlangData();
        return const HasilAksi.berhasil();
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final mitra = _cari(_mitra, (m) => m.email.toLowerCase() == emailBersih);
    if (mitra == null || kataSandi != kataSandiDemo) return const HasilAksi.gagal('Email atau kata sandi salah.');

    switch (mitra.statusVerifikasi) {
      case StatusVerifikasi.menunggu:
        return const HasilAksi.gagal('Akun masih menunggu verifikasi admin. Coba lagi setelah akun diverifikasi.');
      case StatusVerifikasi.ditolak:
        return HasilAksi.gagal('Pendaftaran akun ditolak admin. Alasan: ${mitra.alasan ?? '-'}');
      case StatusVerifikasi.terverifikasi:
        _pengguna = mitra;
        notifyListeners();
        return const HasilAksi.berhasil();
    }
  }

  void keluar() {
    final api = _api;
    if (api != null) {
      api.logout();
      _mitra.clear();
      _batch.clear();
      _sesi++;
      _muatBerjalan = null;
      _sedangMemuat = false;
      _errorMuat = null;
      _terakhirMuat = null;
    }
    _pengguna = null;
    notifyListeners();
  }

  /// Mendaftarkan akun mitra baru. Akun baru berstatus Menunggu dan belum bisa masuk sebelum diverifikasi admin.
  Future<HasilAksi> daftar({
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
    final emailBersih = email.trim().toLowerCase();
    final isianWajib = [nama, penanggungJawab, telepon, emailBersih, alamat, kecamatan];
    if (isianWajib.any((isian) => isian.trim().isEmpty)) return const HasilAksi.gagal('Semua isian wajib diisi.');
    if (!emailBersih.contains('@')) return const HasilAksi.gagal('Format email tidak valid.');

    final api = _api;
    if (api != null) {
      try {
        await api.registerMitra(
          peran: peran,
          nama: nama,
          penanggungJawab: penanggungJawab,
          telepon: telepon,
          email: emailBersih,
          alamat: alamat,
          kecamatan: kecamatan,
          kataSandi: kataSandi,
          kategoriIds: kategoriIds,
          estimasiKgPerHari: estimasiKgPerHari,
          jalurId: jalurId,
          kapasitasKgPerHari: kapasitasKgPerHari,
        );
        return const HasilAksi.berhasil();
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    if (_mitra.any((m) => m.email.toLowerCase() == emailBersih)) {
      return const HasilAksi.gagal('Email sudah terdaftar. Gunakan email lain atau masuk.');
    }
    if (peran == PeranMitra.sumber && !kategoriIds.any((id) => kategoriById(id)?.aktif == true)) {
      return const HasilAksi.gagal('Pilih minimal satu kategori material.');
    }
    if (peran == PeranMitra.pengolah && jalurById(jalurId)?.aktif != true) {
      return const HasilAksi.gagal('Pilih jalur pemanfaatan yang dilayani.');
    }

    _mitra.add(
      Mitra(
        id: _idMitraBaru(peran),
        nama: nama.trim(),
        peran: peran,
        penanggungJawab: penanggungJawab.trim(),
        telepon: telepon.trim(),
        email: emailBersih,
        alamat: alamat.trim(),
        kecamatan: kecamatan.trim(),
        statusVerifikasi: StatusVerifikasi.menunggu,
        diajukanPada: _jam(),
        kategoriIds: peran == PeranMitra.sumber ? List.unmodifiable(kategoriIds) : const [],
        estimasiKgPerHari: peran == PeranMitra.sumber ? estimasiKgPerHari : null,
        jalurId: peran == PeranMitra.pengolah ? jalurId : null,
        kapasitasKgPerHari: peran == PeranMitra.pengolah ? kapasitasKgPerHari : null,
      ),
    );
    notifyListeners();
    return const HasilAksi.berhasil();
  }

  // ---------- Aksi Mitra Sumber ----------

  /// Mengajukan batch baru (S2–S4). Batch baru berstatus Diajukan dan menunggu persetujuan admin.
  Future<HasilAksi> ajukanBatch({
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
    final pengguna = _pengguna;
    if (pengguna == null || pengguna.peran != PeranMitra.sumber || !pengguna.terverifikasi) {
      return const HasilAksi.gagal('Hanya mitra sumber terverifikasi yang bisa mengajukan batch.');
    }
    final error = _cekIsianBatch(kategoriId, jalurId, namaMaterial, beratKg);
    if (error != null) return HasilAksi.gagal(error);

    final api = _api;
    if (api != null) {
      try {
        final created = await api.ajukanBatch(
          kategoriId: kategoriId,
          jalurId: jalurId,
          namaMaterial: namaMaterial,
          beratKg: beratKg,
          metode: metode,
          jumlahFoto: jumlahFoto > fotoUrls.length ? jumlahFoto : fotoUrls.length,
          fotoUrls: fotoUrls,
          kondisi: kondisi,
          catatan: catatan,
          waktuDihasilkan: waktuDihasilkan,
        );
        // Batch baru bisa saja sudah ikut terambil lebih dulu oleh muatUlangData
        _batch.removeWhere((b) => b.kode == created.kode);
        _batch.insert(0, created);
        _versiBatch++;
        notifyListeners();
        return HasilAksi.berhasil(created);
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final sekarang = _jam();
    final batch = Batch(
      kode: _kodeBaru(sekarang),
      sumberId: pengguna.id,
      kategoriId: kategoriId,
      jalurId: jalurId,
      namaMaterial: namaMaterial.trim(),
      beratKg: beratKg,
      metode: metode,
      status: StatusBatch.diajukan,
      diajukanPada: sekarang,
      jumlahFoto: fotoUrls.isNotEmpty ? fotoUrls.length : jumlahFoto,
      fotoUrls: List.unmodifiable(fotoUrls),
      kondisi: List.unmodifiable(kondisi),
      catatan: _kosongkan(catatan),
      waktuDihasilkan: waktuDihasilkan,
      riwayat: [RiwayatBatch(waktu: sekarang, keterangan: 'Diajukan oleh mitra sumber')],
    );
    _batch.add(batch);
    notifyListeners();
    return HasilAksi.berhasil(batch);
  }

  /// Memperbaiki batch berstatus Perlu revisi, lalu mengajukannya ulang ke admin.
  Future<HasilAksi> perbaikiBatch(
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
    final batch = batchByKode(kode);
    if (batch == null) return const HasilAksi.gagal('Batch tidak ditemukan.');
    if (_pengguna == null || batch.sumberId != _pengguna!.id) {
      return const HasilAksi.gagal('Batch ini bukan milik akun kamu.');
    }
    if (batch.status != StatusBatch.perluRevisi) {
      return const HasilAksi.gagal('Hanya batch berstatus Perlu revisi yang bisa diperbaiki.');
    }
    final error = _cekIsianBatch(kategoriId, jalurId, namaMaterial, beratKg);
    if (error != null) return HasilAksi.gagal(error);

    final api = _api;
    if (api != null) {
      try {
        final updated = await api.perbaikiBatch(
          kode,
          kategoriId: kategoriId,
          jalurId: jalurId,
          namaMaterial: namaMaterial,
          beratKg: beratKg,
          metode: metode,
          jumlahFoto: jumlahFoto > fotoUrls.length ? jumlahFoto : fotoUrls.length,
          fotoUrls: fotoUrls,
          kondisi: kondisi,
          catatan: catatan,
          waktuDihasilkan: waktuDihasilkan,
        );
        return _simpan(updated);
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final baru = batch
        .copyWith(
          kategoriId: kategoriId,
          jalurId: jalurId,
          namaMaterial: namaMaterial.trim(),
          beratKg: beratKg,
          metode: metode,
          jumlahFoto: jumlahFoto > fotoUrls.length ? jumlahFoto : fotoUrls.length,
          fotoUrls: List.unmodifiable(fotoUrls),
          kondisi: List.unmodifiable(kondisi),
          catatan: _kosongkan(catatan),
          waktuDihasilkan: waktuDihasilkan,
          status: StatusBatch.diajukan,
          alasan: null,
          pengolahId: null,
        )
        .tambahRiwayat(_jam(), 'Diperbaiki dan diajukan ulang oleh mitra sumber');
    return _simpan(baru);
  }

  // ---------- Aksi Mitra Pengolah ----------

  /// Menerima batch yang ditawarkan (P3), lalu menjadwalkan serah terima.
  Future<HasilAksi> terimaBatch(String kode, {required MetodeSerah metode, required DateTime jadwal}) async {
    final (batch, error) = _batchPengolah(kode, {StatusBatch.tersedia});
    if (error != null) return HasilAksi.gagal(error);
    if (jadwal.isBefore(_jam())) return const HasilAksi.gagal('Jadwal tidak boleh di waktu yang sudah lewat.');

    final api = _api;
    if (api != null) {
      try {
        final updated = await api.terimaBatch(kode, metode: metode, jadwal: jadwal);
        return _simpan(updated);
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final cara = metode == MetodeSerah.diambilPengolah ? 'diambil' : 'diantar';
    final baru = batch!
        .copyWith(status: StatusBatch.dijadwalkan, metode: metode, jadwalSerah: jadwal)
        .tambahRiwayat(_jam(), 'Diterima pengolah, dijadwalkan $cara');
    return _simpan(baru);
  }

  /// Menolak batch yang ditawarkan (P3). Alasan wajib diisi.
  Future<HasilAksi> tolakBatch(String kode, String alasan) async {
    final (batch, error) = _batchPengolah(kode, {StatusBatch.tersedia});
    if (error != null) return HasilAksi.gagal(error);
    final errorAlasan = cekAlasan(alasan);
    if (errorAlasan != null) return HasilAksi.gagal(errorAlasan);

    final api = _api;
    if (api != null) {
      try {
        final updated = await api.tolakBatch(kode, alasan);
        return _simpan(updated);
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final baru = batch!
        .copyWith(status: StatusBatch.ditolak, alasan: alasan.trim())
        .tambahRiwayat(_jam(), 'Ditolak pengolah');
    return _simpan(baru);
  }

  /// Meminta mitra sumber memperbaiki batch (P3). Batch kembali ke sumber, jadi pengolahnya dilepas.
  Future<HasilAksi> mintaRevisi(String kode, String alasan) async {
    final (batch, error) = _batchPengolah(kode, {StatusBatch.tersedia});
    if (error != null) return HasilAksi.gagal(error);
    final errorAlasan = cekAlasan(alasan);
    if (errorAlasan != null) return HasilAksi.gagal(errorAlasan);

    final api = _api;
    if (api != null) {
      try {
        final updated = await api.mintaRevisi(kode, alasan);
        return _simpan(updated);
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final baru = batch!
        .copyWith(status: StatusBatch.perluRevisi, alasan: alasan.trim(), pengolahId: null)
        .tambahRiwayat(_jam(), 'Diminta revisi oleh pengolah');
    return _simpan(baru);
  }

  /// Mencatat hasil timbang saat material tiba (P5).
  Future<HasilAksi> konfirmasiPenerimaan(
    String kode, {
    required double beratDiterimaKg,
    List<String> kondisiTiba = const [],
  }) async {
    final (batch, error) = _batchPengolah(kode, {StatusBatch.dijadwalkan});
    if (error != null) return HasilAksi.gagal(error);
    if (beratDiterimaKg <= 0) return const HasilAksi.gagal('Berat diterima harus lebih dari 0 kg.');

    final api = _api;
    if (api != null) {
      try {
        final updated = await api.konfirmasiPenerimaan(
          kode,
          beratDiterimaKg: beratDiterimaKg,
          kondisiTiba: kondisiTiba,
        );
        return _simpan(updated);
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final baru = batch!
        .copyWith(
          status: StatusBatch.diterima,
          beratDiterimaKg: beratDiterimaKg,
          kondisiTiba: List.unmodifiable(kondisiTiba),
        )
        .tambahRiwayat(_jam(), 'Tiba dan ditimbang ${formatKg(beratDiterimaKg)}');
    return _simpan(baru);
  }

  /// Memperbarui tahap proses (P6): Antre (= Diterima di tujuan), Diproses, atau Selesai. Tidak bisa mundur.
  Future<HasilAksi> updateProses(
    String kode, {
    required StatusBatch tujuan,
    double? beratHasilKg,
    String? catatan,
  }) async {
    const urutan = [StatusBatch.diterima, StatusBatch.diproses, StatusBatch.selesai];
    final (ditemukan, error) = _batchPengolah(kode, {StatusBatch.diterima, StatusBatch.diproses});
    if (error != null) return HasilAksi.gagal(error);
    final batch = ditemukan!;

    if (!urutan.contains(tujuan)) return const HasilAksi.gagal('Tahap tujuan tidak valid.');
    if (urutan.indexOf(tujuan) < urutan.indexOf(batch.status)) {
      return const HasilAksi.gagal('Tahap proses tidak bisa dikembalikan ke tahap sebelumnya.');
    }
    if (beratHasilKg != null) {
      if (beratHasilKg <= 0) return const HasilAksi.gagal('Berat hasil harus lebih dari 0 kg.');
      if (beratHasilKg > (batch.beratDiterimaKg ?? batch.beratKg)) {
        return const HasilAksi.gagal('Berat hasil tidak boleh lebih dari berat yang diterima.');
      }
    }
    final catatanBersih = _kosongkan(catatan);
    if (catatanBersih != null && catatanBersih.length > maksPanjangCatatanProses) {
      return const HasilAksi.gagal('Catatan proses paling banyak $maksPanjangCatatanProses karakter.');
    }
    final adaPerubahan =
        tujuan != batch.status || beratHasilKg != batch.beratHasilKg || catatanBersih != batch.catatanProses;
    if (!adaPerubahan) return const HasilAksi.gagal('Tidak ada perubahan untuk disimpan.');

    final api = _api;
    if (api != null) {
      try {
        final updated = await api.updateProses(
          kode,
          tujuan: tujuan,
          beratHasilKg: beratHasilKg,
          catatan: catatanBersih,
        );
        return _simpan(updated);
      } on ApiException catch (e) {
        return HasilAksi.gagal(e.message);
      }
    }

    final String keterangan;
    if (tujuan == batch.status) {
      keterangan = 'Catatan proses diperbarui';
    } else if (tujuan == StatusBatch.diproses) {
      keterangan = 'Mulai diproses';
    } else {
      keterangan = 'Proses pengolahan selesai';
    }
    final baru = batch
        .copyWith(status: tujuan, beratHasilKg: beratHasilKg, catatanProses: catatanBersih)
        .tambahRiwayat(_jam(), keterangan);
    return _simpan(baru);
  }

  // ---------- Bantuan internal ----------

  static T? _cari<T>(Iterable<T> daftar, bool Function(T) cocok) {
    for (final item in daftar) {
      if (cocok(item)) return item;
    }
    return null;
  }

  static String? _kosongkan(String? teks) {
    final bersih = teks?.trim() ?? '';
    return bersih.isEmpty ? null : bersih;
  }

  String? _cekIsianBatch(String kategoriId, String jalurId, String namaMaterial, double beratKg) {
    if (kategoriById(kategoriId)?.aktif != true) return 'Kategori material tidak tersedia.';
    if (jalurById(jalurId)?.aktif != true) return 'Jalur pemanfaatan tidak tersedia.';
    if (namaMaterial.trim().isEmpty) return 'Nama material wajib diisi.';
    if (beratKg <= 0) return 'Berat harus lebih dari 0 kg.';
    return null;
  }

  /// Id mitra baru mengikuti pola data web: Mitra Sumber MTR-001, MTR-002, ...; Mitra Pengolah MTR-101, MTR-102, ...
  String _idMitraBaru(PeranMitra peran) {
    final sumber = peran == PeranMitra.sumber;
    var terbesar = sumber ? 0 : 100;
    for (final mitra in _mitra.where((m) => m.peran == peran)) {
      final nomor = int.tryParse(mitra.id.replaceFirst('MTR-', '')) ?? 0;
      if (nomor > terbesar) terbesar = nomor;
    }
    return 'MTR-${(terbesar + 1).toString().padLeft(3, '0')}';
  }

  /// Kode batch baru: BR-YYMM-NNN, nomor urut melanjutkan nomor terbesar di bulan yang sama (WIB).
  String _kodeBaru(DateTime sekarang) {
    final wib = keWib(sekarang);
    final awalan = 'BR-${(wib.year % 100).toString().padLeft(2, '0')}${wib.month.toString().padLeft(2, '0')}-';
    var terbesar = 0;
    for (final batch in _batch.where((b) => b.kode.startsWith(awalan))) {
      final nomor = int.tryParse(batch.kode.substring(awalan.length)) ?? 0;
      if (nomor > terbesar) terbesar = nomor;
    }
    return '$awalan${(terbesar + 1).toString().padLeft(3, '0')}';
  }

  (Batch?, String?) _batchPengolah(String kode, Set<StatusBatch> statusDiizinkan) {
    final pengguna = _pengguna;
    if (pengguna == null || pengguna.peran != PeranMitra.pengolah || !pengguna.terverifikasi) {
      return (null, 'Hanya mitra pengolah terverifikasi yang bisa melakukan aksi ini.');
    }
    final batch = batchByKode(kode);
    if (batch == null) return (null, 'Batch tidak ditemukan.');
    if (batch.pengolahId != pengguna.id) return (null, 'Batch ini tidak ditawarkan ke akun kamu.');
    if (!statusDiizinkan.contains(batch.status)) {
      return (null, 'Aksi ini tidak bisa dilakukan untuk batch berstatus ${batch.status.label}.');
    }
    return (batch, null);
  }

  HasilAksi _simpan(Batch baru) {
    final indeks = _batch.indexWhere((b) => b.kode == baru.kode);
    if (indeks < 0) return const HasilAksi.gagal('Batch tidak ditemukan.');
    _batch[indeks] = baru;
    _versiBatch++;
    notifyListeners();
    return HasilAksi.berhasil(baru);
  }
}
