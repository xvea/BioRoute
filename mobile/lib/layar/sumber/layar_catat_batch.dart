import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/form_catat.dart';
import '../../model/status.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/ikon_kategori.dart';
import '../../widget/kartu.dart';
import '../../widget/route_badge.dart';
import '../../widget/tata_letak.dart';
import 'layar_batch_terkirim.dart';

/// Judul ketiga langkah form catat.
const judulLangkah = ['Foto & jenis', 'Berat & kondisi', 'Serah & kirim'];

/// S2–S4 Catat Batch: form 3 langkah untuk mengajukan batch baru.
/// Kalau [kodeRevisi] diisi, form dipakai untuk memperbaiki batch berstatus Perlu revisi.
class LayarCatatBatch extends StatefulWidget {
  const LayarCatatBatch({super.key, this.kodeRevisi, this.ambilFoto});

  /// Diisi kode batch saat memperbaiki batch Perlu revisi; kosong (null) saat mencatat batch baru.
  final String? kodeRevisi;

  /// Opsional untuk unit test agar tidak memanggil platform channel kamera/galeri.
  final Future<String?> Function()? ambilFoto;

  @override
  State<LayarCatatBatch> createState() => _LayarCatatBatchState();
}

class _LayarCatatBatchState extends State<LayarCatatBatch> {
  late DraftBatch _draft;
  var _langkah = 0;
  final _nama = TextEditingController();
  final _berat = TextEditingController();
  final _catatan = TextEditingController();
  final _gulir = ScrollController();

  bool get _modeRevisi => widget.kodeRevisi != null;

  @override
  void initState() {
    super.initState();
    _draft = DraftBatch();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Mode revisi: isi form dari batch yang ada (cukup sekali, saat layar pertama dibuka)
    final kode = widget.kodeRevisi;
    if (kode != null && _draft.kategoriId == null) {
      final batch = context.read<BioRouteState>().batchByKode(kode);
      if (batch != null) _isiDari(DraftBatch.dariBatch(batch));
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _berat.dispose();
    _catatan.dispose();
    _gulir.dispose();
    super.dispose();
  }

  void _isiDari(DraftBatch draft) {
    _draft = draft;
    _nama.text = draft.namaMaterial;
    _berat.text = draft.beratKg == null ? '' : formatAngka(draft.beratKg!);
    _catatan.text = draft.catatan;
  }

  void _keLangkah(int langkah) {
    setState(() => _langkah = langkah);
    if (_gulir.hasClients) _gulir.jumpTo(0);
  }

  void _lanjut() {
    final data = context.read<BioRouteState>();
    _draft.namaMaterial = _nama.text;
    _draft.catatan = _catatan.text;
    final error = switch (_langkah) {
      0 => cekLangkah1(_draft),
      1 => cekLangkah2(_draft, sekarang: DateTime.now()),
      _ => cekLangkah3(_draft),
    };
    if (error != null) {
      tampilkanPesan(context, error, error: true);
      return;
    }
    if (_langkah < 2) {
      _keLangkah(_langkah + 1);
      return;
    }
    _kirim(data);
  }

  Future<void> _kirim(BioRouteState data) async {
    final kode = widget.kodeRevisi;
    final hasil = kode == null
        ? await data.ajukanBatch(
            kategoriId: _draft.kategoriId!,
            jalurId: _draft.jalurId!,
            namaMaterial: _draft.namaMaterial,
            beratKg: _draft.beratKg!,
            metode: _draft.metode,
            jumlahFoto: _draft.jumlahFoto,
            fotoUrls: _draft.fotoUrls.toList(),
            kondisi: _draft.kondisi.toList(),
            catatan: _draft.catatan,
            waktuDihasilkan: _draft.waktuDihasilkan,
          )
        : await data.perbaikiBatch(
            kode,
            kategoriId: _draft.kategoriId!,
            jalurId: _draft.jalurId!,
            namaMaterial: _draft.namaMaterial,
            beratKg: _draft.beratKg!,
            metode: _draft.metode,
            jumlahFoto: _draft.jumlahFoto,
            fotoUrls: _draft.fotoUrls.toList(),
            kondisi: _draft.kondisi.toList(),
            catatan: _draft.catatan,
            waktuDihasilkan: _draft.waktuDihasilkan,
          );
    if (!mounted) return;
    if (!hasil.berhasil) {
      tampilkanPesan(context, hasil.pesanError!, error: true);
      return;
    }

    final halaman = MaterialPageRoute<void>(builder: (_) => LayarBatchTerkirim(kode: hasil.batch!.kode));
    if (_modeRevisi) {
      Navigator.of(context).pushReplacement(halaman);
    } else {
      // Form di tab Catat dikosongkan lagi supaya siap untuk batch berikutnya
      setState(() {
        _isiDari(DraftBatch());
        _langkah = 0;
      });
      Navigator.of(context).push(halaman);
    }
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _draft.waktuDihasilkan,
      firstDate: sekarang.subtract(const Duration(days: 30)),
      lastDate: sekarang,
      helpText: 'Tanggal residu dihasilkan',
    );
    if (tanggal == null) return;
    final lama = _draft.waktuDihasilkan;
    setState(() => _draft.waktuDihasilkan = DateTime(tanggal.year, tanggal.month, tanggal.day, lama.hour, lama.minute));
  }

  Future<void> _pilihJam() async {
    final jam = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_draft.waktuDihasilkan),
      helpText: 'Jam residu dihasilkan',
    );
    if (jam == null) return;
    final lama = _draft.waktuDihasilkan;
    setState(() => _draft.waktuDihasilkan = DateTime(lama.year, lama.month, lama.day, jam.hour, jam.minute));
  }

  @override
  Widget build(BuildContext context) {
    final isi = switch (_langkah) {
      0 => _langkahFotoJenis(),
      1 => _langkahBeratKondisi(),
      _ => _langkahSerahKirim(),
    };
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: _modeRevisi,
        title: Text(_modeRevisi ? 'Perbaiki Batch ${widget.kodeRevisi}' : 'Catat Batch'),
      ),
      body: Column(
        children: [
          _PenandaLangkah(aktif: _langkah),
          const Divider(),
          Expanded(
            child: ListView(controller: _gulir, padding: const EdgeInsets.all(Ukuran.tepiLayar), children: isi),
          ),
        ],
      ),
      bottomNavigationBar: BilahAksiBawah(
        children: [
          OutlinedButton(
            onPressed: _langkah == 0 ? null : () => _keLangkah(_langkah - 1),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: _lanjut,
            child: Text(_langkah < 2 ? 'Lanjutkan' : (_modeRevisi ? 'Ajukan ulang' : 'Kirim batch')),
          ),
        ],
      ),
    );
  }

  // ---------- Langkah 1: foto & jenis ----------

  List<Widget> _langkahFotoJenis() {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    return [
      if (_modeRevisi) ...[_alasanRevisi(), const SizedBox(height: Ukuran.jarakBesar)],
      _JudulBagian(judul: 'Foto material', keterangan: 'Wajib · maks. $maksFoto'),
      const SizedBox(height: Ukuran.jarakSedang),
      Row(
        children: [
          for (var i = 0; i < maksFoto; i++) ...[
            if (i > 0) const SizedBox(width: Ukuran.jarakSedang),
            Expanded(child: _slotFoto(i)),
          ],
        ],
      ),
      const SizedBox(height: Ukuran.jarakKecil),
      Text(
        'Pastikan foto memperlihatkan residu dan wadahnya dengan jelas.',
        style: teks.bodySmall,
      ),
      const SizedBox(height: Ukuran.jarakBagian),
      const _JudulBagian(judul: 'Jenis material', keterangan: 'Pilih salah satu'),
      const SizedBox(height: Ukuran.jarakSedang),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: Ukuran.jarakSedang,
        crossAxisSpacing: Ukuran.jarakSedang,
        childAspectRatio: 1.05,
        children: [
          for (final kategori in data.kategoriAktif)
            _KartuPilihan(
              terpilih: _draft.kategoriId == kategori.id,
              onTap: () => setState(() {
                // Nama material otomatis diisi nama kategori kalau masih kosong
                if (_nama.text.trim().isEmpty) _nama.text = kategori.nama;
                _draft.kategoriId = kategori.id;
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IkonKategori(kategoriId: kategori.id, ukuran: 40, terpilih: _draft.kategoriId == kategori.id),
                  const Spacer(),
                  Text(kategori.nama, style: teks.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(kategori.contoh, style: teks.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: Ukuran.jarakBesar),
      TextField(
        key: const Key('isian-nama-material'),
        controller: _nama,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Nama material',
          hintText: 'Contoh: Kulit pisang dan sisa sayur',
          prefixIcon: Icon(Icons.edit_outlined),
        ),
      ),
    ];
  }

  Future<void> _tambahFoto() async {
    if (_draft.jumlahFoto >= maksFoto) return;
    if (widget.ambilFoto != null) {
      final dataUrl = await widget.ambilFoto!();
      if (dataUrl == null || !mounted) return;
      setState(() {
        _draft.fotoUrls.add(dataUrl);
        _draft.jumlahFoto = (_draft.jumlahFoto + 1).clamp(0, maksFoto);
      });
      return;
    }
    final teks = Theme.of(context).textTheme;
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Ukuran.tepiLayar, 0, Ukuran.tepiLayar, Ukuran.tepiLayar),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tambah foto material', style: teks.titleMedium),
              const SizedBox(height: Ukuran.jarakSedang),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined, color: Warna.brand),
                title: const Text('Pilih dari Galeri'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_camera_outlined, color: Warna.brand),
                title: const Text('Ambil dari Kamera'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (sumber == null || !mounted) return;

    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: sumber, maxWidth: 800, imageQuality: 65);
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      final dataUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      if (!mounted) return;
      setState(() {
        _draft.fotoUrls.add(dataUrl);
        _draft.jumlahFoto = (_draft.jumlahFoto + 1).clamp(0, maksFoto);
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      tampilkanPesan(context, e.message ?? 'Gagal membuka kamera/galeri.', error: true);
    } on MissingPluginException {
      if (!mounted) return;
      tampilkanPesan(context, 'Fitur pilih foto belum tersedia di perangkat ini.', error: true);
    }
  }

  Uint8List? _bytesDariDataUrl(String dataUrl) {
    final idx = dataUrl.indexOf(',');
    if (idx < 0) return null;
    final payload = dataUrl.substring(idx + 1).trim();
    if (payload.isEmpty) return null;
    try {
      final bytes = base64Decode(payload);
      return bytes.isEmpty ? null : bytes;
    } catch (_) {
      return null;
    }
  }

  Widget _slotFoto(int indeks) {
    final teks = Theme.of(context).textTheme;
    final terisi = indeks < _draft.jumlahFoto;
    final berikutnya = indeks == _draft.jumlahFoto;
    final bytes = terisi && indeks < _draft.fotoUrls.length ? _bytesDariDataUrl(_draft.fotoUrls[indeks]) : null;
    return AspectRatio(
      aspectRatio: 1,
      child: _KartuPilihan(
        terpilih: terisi,
        padding: EdgeInsets.zero,
        onTap: berikutnya ? _tambahFoto : null,
        child: terisi
            ? Stack(
                fit: StackFit.expand,
                children: [
                  if (bytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.memory(bytes, fit: BoxFit.cover),
                    )
                  else
                    const Center(child: Icon(Icons.image_outlined, color: Warna.brand, size: 32)),
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                      child: IconButton(
                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                        padding: EdgeInsets.zero,
                        tooltip: 'Hapus foto ${indeks + 1}',
                        icon: const Icon(Icons.close, size: 16, color: Colors.white),
                        onPressed: () => setState(() {
                          if (indeks < _draft.fotoUrls.length) {
                            _draft.fotoUrls.removeAt(indeks);
                          }
                          _draft.jumlahFoto = (_draft.jumlahFoto - 1).clamp(0, maksFoto);
                        }),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    berikutnya ? Icons.add_a_photo_outlined : Icons.photo_camera_outlined,
                    color: berikutnya ? Warna.brand : Warna.garis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    berikutnya ? 'Tambah foto' : 'Foto ${indeks + 1}',
                    style: teks.labelMedium!.copyWith(color: berikutnya ? Warna.brand : Warna.teksRedup),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _alasanRevisi() {
    final batch = context.watch<BioRouteState>().batchByKode(widget.kodeRevisi);
    return KotakInfo(
      judul: 'Alasan revisi',
      teks: batch?.alasan ?? 'Perbaiki data batch sesuai permintaan.',
      jenis: JenisInfo.peringatan,
    );
  }

  // ---------- Langkah 2: berat & kondisi ----------

  List<Widget> _langkahBeratKondisi() {
    final teks = Theme.of(context).textTheme;
    void ubah(double selisih) => setState(() {
      _draft.beratKg = ubahBerat(_draft.beratKg, selisih);
      _berat.text = formatAngka(_draft.beratKg!);
    });

    return [
      const _JudulBagian(judul: 'Berat material'),
      const SizedBox(height: Ukuran.jarakSedang),
      Kartu(
        child: Row(
          children: [
            IconButton.outlined(tooltip: 'Kurangi 0,5 kg', onPressed: () => ubah(-0.5), icon: const Icon(Icons.remove)),
            const SizedBox(width: Ukuran.jarakSedang),
            Expanded(
              child: TextField(
                key: const Key('isian-berat'),
                controller: _berat,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: teks.displaySmall!.copyWith(color: Warna.brandTua),
                decoration: const InputDecoration(
                  hintText: '0',
                  suffixText: 'kg',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: (nilai) => _draft.beratKg = beratDariTeks(nilai),
              ),
            ),
            const SizedBox(width: Ukuran.jarakSedang),
            IconButton.outlined(tooltip: 'Tambah 0,5 kg', onPressed: () => ubah(0.5), icon: const Icon(Icons.add)),
          ],
        ),
      ),
      const SizedBox(height: Ukuran.jarakKecil),
      Text(
        'Isi hasil timbangan atau perkiraan. Berat akhir ditimbang ulang oleh mitra pengolah saat serah terima.',
        style: teks.bodySmall,
      ),
      const SizedBox(height: Ukuran.jarakBagian),
      const _JudulBagian(judul: 'Waktu dihasilkan'),
      const SizedBox(height: Ukuran.jarakSedang),
      Row(
        children: [
          Expanded(
            child: _TombolIsian(
              label: 'Tanggal',
              nilai: formatTanggal(_draft.waktuDihasilkan),
              ikon: Icons.calendar_today_outlined,
              onTap: _pilihTanggal,
            ),
          ),
          const SizedBox(width: Ukuran.jarakSedang),
          Expanded(
            child: _TombolIsian(
              label: 'Jam',
              nilai: '${formatJam(_draft.waktuDihasilkan)} WIB',
              ikon: Icons.schedule_outlined,
              onTap: _pilihJam,
            ),
          ),
        ],
      ),
      const SizedBox(height: Ukuran.jarakBagian),
      const _JudulBagian(judul: 'Kondisi material', keterangan: 'Pilih yang sesuai'),
      const SizedBox(height: Ukuran.jarakSedang),
      Wrap(
        spacing: Ukuran.jarakKecil,
        runSpacing: Ukuran.jarakKecil,
        children: [
          for (final kondisi in opsiKondisi)
            FilterChip(
              label: Text(kondisi),
              selected: _draft.kondisi.contains(kondisi),
              onSelected: (pilih) =>
                  setState(() => pilih ? _draft.kondisi.add(kondisi) : _draft.kondisi.remove(kondisi)),
            ),
        ],
      ),
      if (_draft.adaKondisiBerisiko) ...[
        const SizedBox(height: Ukuran.jarakSedang),
        const KotakInfo(
          teks: 'Material yang tercampur minyak atau kemasan berisiko ditolak mitra pengolah. Pisahkan dulu bila bisa.',
          jenis: JenisInfo.peringatan,
        ),
      ],
      const SizedBox(height: Ukuran.jarakBagian),
      TextField(
        key: const Key('isian-catatan'),
        controller: _catatan,
        minLines: 3,
        maxLines: 5,
        maxLength: maksPanjangCatatan,
        decoration: const InputDecoration(
          labelText: 'Catatan tambahan (opsional)',
          hintText: 'Contoh: sudah dimasukkan ke 2 ember bertutup, diletakkan di pintu samping.',
          alignLabelWithHint: true,
        ),
      ),
    ];
  }

  // ---------- Langkah 3: serah & kirim ----------

  List<Widget> _langkahSerahKirim() {
    final data = context.watch<BioRouteState>();
    final mitra = data.pengguna;
    final teks = Theme.of(context).textTheme;
    final kategori = data.kategoriById(_draft.kategoriId);

    return [
      Kartu(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.place_outlined, color: Warna.brand),
            const SizedBox(width: Ukuran.jarakSedang),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lokasi residu', style: teks.bodySmall),
                  Text(mitra?.nama ?? '-', style: teks.titleMedium),
                  Text('${mitra?.alamat ?? '-'}, ${mitra?.kecamatan ?? ''}', style: teks.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: Ukuran.jarakBagian),
      const _JudulBagian(judul: 'Cara serah terima'),
      const SizedBox(height: Ukuran.jarakSedang),
      SegmentedButton<MetodeSerah>(
        segments: const [
          ButtonSegment(
            value: MetodeSerah.diambilPengolah,
            label: Text('Diambil pengolah'),
            icon: Icon(Icons.call_received),
          ),
          ButtonSegment(value: MetodeSerah.diantarSumber, label: Text('Diantar sendiri'), icon: Icon(Icons.call_made)),
        ],
        selected: {_draft.metode},
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: Warna.brandMuda,
          selectedForegroundColor: Warna.brandTua,
          side: const BorderSide(color: Warna.garis),
        ),
        onSelectionChanged: (pilihan) => setState(() => _draft.metode = pilihan.first),
      ),
      const SizedBox(height: Ukuran.jarakBagian),
      const _JudulBagian(judul: 'Jalur pemanfaatan', keterangan: 'Pilih satu'),
      const SizedBox(height: Ukuran.jarakSedang),
      for (final jalur in data.jalurAktif) ...[
        _KartuPilihan(
          terpilih: _draft.jalurId == jalur.id,
          onTap: () => setState(() => _draft.jalurId = jalur.id),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RouteBadge(jalur: jalur),
                    const SizedBox(height: 6),
                    Text(jalur.materialDiterima, style: teks.bodySmall),
                  ],
                ),
              ),
              Icon(
                _draft.jalurId == jalur.id ? Icons.check_circle : Icons.radio_button_unchecked,
                color: _draft.jalurId == jalur.id ? Warna.brand : Warna.garis,
              ),
            ],
          ),
        ),
        const SizedBox(height: Ukuran.jarakSedang),
      ],
      const SizedBox(height: Ukuran.jarakSedang),
      const _JudulBagian(judul: 'Ringkasan batch'),
      const SizedBox(height: Ukuran.jarakKecil),
      Kartu(
        child: Column(
          children: [
            BarisInfo(label: 'Material', nilai: _draft.namaMaterial, ikon: Icons.inventory_2_outlined),
            BarisInfo(label: 'Jenis', nilai: kategori?.nama ?? tandaKosong, ikon: Icons.category_outlined),
            BarisInfo(label: 'Berat', nilai: formatKg(_draft.beratKg), ikon: Icons.scale_outlined),
            BarisInfo(label: 'Kondisi', nilai: _draft.kondisi.join(' · '), ikon: Icons.fact_check_outlined),
            BarisInfo(label: 'Foto', nilai: '${_draft.jumlahFoto} foto', ikon: Icons.image_outlined),
          ],
        ),
      ),
      const SizedBox(height: Ukuran.jarakBesar),
      const KotakInfo(teks: teksKeamananMaterial),
    ];
  }
}

/// Penanda 3 langkah di atas form.
class _PenandaLangkah extends StatelessWidget {
  const _PenandaLangkah({required this.aktif});

  final int aktif;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Ukuran.tepiLayar, Ukuran.jarakSedang, Ukuran.tepiLayar, Ukuran.jarakSedang),
      child: Row(
        children: [
          for (var i = 0; i < judulLangkah.length; i++)
            Expanded(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: i <= aktif ? Warna.brand : Warna.latarRedup,
                    child: i < aktif
                        ? const Icon(Icons.check, size: 16, color: Warna.latar)
                        : Text(
                            '${i + 1}',
                            style: teks.labelMedium!.copyWith(color: i == aktif ? Warna.latar : Warna.teksRedup),
                          ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    judulLangkah[i],
                    textAlign: TextAlign.center,
                    style: teks.labelMedium!.copyWith(color: i == aktif ? Warna.brand : Warna.teksRedup),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Judul bagian dengan keterangan kecil di kanan.
class _JudulBagian extends StatelessWidget {
  const _JudulBagian({required this.judul, this.keterangan});

  final String judul;
  final String? keterangan;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(child: Text(judul, style: teks.titleMedium)),
        if (keterangan != null) Text(keterangan!, style: teks.labelMedium!.copyWith(color: Warna.teksRedup)),
      ],
    );
  }
}

/// Kartu yang bisa dipilih: garis hijau tebal saat terpilih.
class _KartuPilihan extends StatelessWidget {
  const _KartuPilihan({
    required this.terpilih,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(Ukuran.jarakSedang),
  });

  final bool terpilih;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: terpilih ? Warna.brandMuda : Warna.latar,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Ukuran.radiusKartu),
        side: BorderSide(color: terpilih ? Warna.brand : Warna.garis, width: terpilih ? 1.5 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Tombol yang tampil seperti kolom isian (untuk tanggal dan jam).
class _TombolIsian extends StatelessWidget {
  const _TombolIsian({required this.label, required this.nilai, required this.ikon, required this.onTap});

  final String label;
  final String nilai;
  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
        const SizedBox(height: 4),
        Material(
          color: Warna.latarRedup,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
            side: const BorderSide(color: Warna.garis),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Expanded(child: Text(nilai, style: teks.bodyLarge)),
                  Icon(ikon, size: 20, color: Warna.brand),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
