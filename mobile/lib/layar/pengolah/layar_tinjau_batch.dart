import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/keputusan_pengolah.dart';
import '../../model/batch.dart';
import '../../model/status.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/deret_foto.dart';
import '../../widget/kartu.dart';
import '../../widget/route_badge.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import '../../widget/tombol_kirim.dart';

/// P3 Tinjau Batch: pengolah melihat rincian batch yang ditawarkan, lalu menerima (dengan cara dan jadwal
/// serah terima), meminta revisi, atau menolak (dengan alasan).
class LayarTinjauBatch extends StatefulWidget {
  const LayarTinjauBatch({super.key, required this.kode});

  /// Kode batch yang ditinjau.
  final String kode;

  @override
  State<LayarTinjauBatch> createState() => _LayarTinjauBatchState();
}

class _LayarTinjauBatchState extends State<LayarTinjauBatch> with KirimSekali {
  MetodeSerah? _metode;
  late DateTime _jadwal;

  @override
  void initState() {
    super.initState();
    _jadwal = jadwalAwal(DateTime.now());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Cara serah terima awal mengikuti usulan mitra sumber (cukup sekali, saat layar pertama dibuka)
    _metode ??= context.read<BioRouteState>().batchByKode(widget.kode)?.metode;
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _jadwal.isBefore(sekarang) ? sekarang : _jadwal,
      firstDate: sekarang,
      lastDate: sekarang.add(const Duration(days: maksHariJadwal)),
      helpText: 'Tanggal serah terima',
    );
    if (tanggal == null) return;
    setState(() => _jadwal = gabungWaktu(tanggal, jam: _jadwal.hour, menit: _jadwal.minute));
  }

  Future<void> _pilihJam() async {
    final jam = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_jadwal),
      helpText: 'Jam serah terima',
    );
    if (jam == null) return;
    setState(() => _jadwal = gabungWaktu(_jadwal, jam: jam.hour, menit: jam.minute));
  }

  Future<void> _terima(Batch batch) async {
    final data = context.read<BioRouteState>();
    final error = cekJadwal(_jadwal, DateTime.now());
    if (error != null) {
      tampilkanPesan(context, error, error: true);
      return;
    }
    final jadwal = _jadwal;
    final hasil = await kirimSekali(
      () => data.terimaBatch(batch.kode, metode: _metode ?? batch.metode, jadwal: jadwal),
    );
    if (!mounted || hasil == null) return;
    if (!hasil.berhasil) {
      tampilkanPesan(context, hasil.pesanError!, error: true);
      return;
    }
    tampilkanPesan(context, 'Batch ${batch.kode} diterima. Serah terima ${formatTanggalJam(jadwal)}.');
    Navigator.of(context).pop();
  }

  Future<void> _tindakLanjut(Batch batch) async {
    final pilihan = await showModalBottomSheet<TindakLanjut>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _LembarTindakLanjut(kode: batch.kode),
    );
    if (pilihan == null || !mounted) return;
    tampilkanPesan(
      context,
      pilihan == TindakLanjut.tolak
          ? 'Batch ${batch.kode} ditolak.'
          : 'Permintaan revisi ${batch.kode} dikirim ke mitra sumber.',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final batch = data.batchByKode(widget.kode);
    if (batch == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Tinjau Batch')),
        body: Center(
          child: TampilanKosong(
            ikon: Icons.search_off,
            judul: 'Batch tidak ditemukan',
            pesan: 'Batch dengan kode ${widget.kode} tidak ada.',
          ),
        ),
      );
    }

    final teks = Theme.of(context).textTheme;
    final sumber = data.mitraById(batch.sumberId);
    final kategori = data.kategoriById(batch.kategoriId);
    final bisaDiputuskan = batch.status == StatusBatch.tersedia && batch.pengolahId == data.pengguna?.id;
    final kondisiPerhatian = batch.kondisi.where(kondisiPerluPerhatian.contains).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tinjau Batch')),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          if (bisaDiputuskan) ...[
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 18, color: Warna.brandTua),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Beri keputusan sebelum ${formatTanggalJam(batasTinjau(batch, data.parameter.maksWaktuTinjauJam))}',
                    style: teks.labelMedium!.copyWith(color: Warna.brandTua),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Ukuran.jarakSedang),
          ],

          // Ringkasan batch dan sumber
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(batch.kode, style: teks.labelLarge!.copyWith(color: Warna.teksRedup)),
                    ),
                    StatusBadge(status: batch.status),
                  ],
                ),
                const SizedBox(height: Ukuran.jarakKecil),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(batch.namaMaterial, style: teks.headlineSmall)),
                    const SizedBox(width: Ukuran.jarakKecil),
                    Text(formatKg(batch.beratKg), style: teks.headlineSmall!.copyWith(color: Warna.brandTua)),
                  ],
                ),
                Text('${kategori?.nama ?? 'Kategori'} · berat dilaporkan sumber', style: teks.bodySmall),
                const SizedBox(height: Ukuran.jarakSedang),
                Container(
                  padding: const EdgeInsets.all(Ukuran.jarakSedang),
                  decoration: BoxDecoration(
                    color: Warna.brandMuda,
                    borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.storefront_outlined, color: Warna.brand),
                      const SizedBox(width: Ukuran.jarakSedang),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(sumber?.nama ?? batch.sumberId, style: teks.titleSmall),
                            Text('${sumber?.alamat ?? '-'}, ${sumber?.kecamatan ?? ''}', style: teks.bodySmall),
                            if (sumber != null) Text('Telepon ${sumber.telepon}', style: teks.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBagian),

          // Foto
          const KepalaBagian(judul: 'Foto material'),
          Text('${batch.jumlahFoto} foto dari sumber', style: teks.bodySmall),
          const SizedBox(height: Ukuran.jarakKecil),
          DeretFoto(batch: batch),
          const SizedBox(height: Ukuran.jarakBagian),

          // Rincian pengajuan
          const KepalaBagian(judul: 'Rincian pengajuan'),
          const SizedBox(height: Ukuran.jarakKecil),
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: Ukuran.jarakKecil,
                  runSpacing: Ukuran.jarakKecil,
                  children: [
                    for (final kondisi in batch.kondisi)
                      Lencana(
                        teks: kondisi,
                        ikon: kondisiPerluPerhatian.contains(kondisi)
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle,
                        gaya: kondisiPerluPerhatian.contains(kondisi)
                            ? (latar: Warna.peringatanMuda, teks: Warna.peringatanTua, garis: Warna.peringatanMuda)
                            : (latar: Warna.brandMuda, teks: Warna.brandTua, garis: Warna.brandMuda),
                      ),
                  ],
                ),
                const SizedBox(height: Ukuran.jarakKecil),
                BarisInfo(
                  label: 'Dihasilkan',
                  nilai: '${formatTanggalSingkat(batch.waktuDihasilkan)} WIB',
                  ikon: Icons.history,
                ),
                BarisInfo(
                  label: 'Diajukan',
                  nilai: '${formatTanggalSingkat(batch.diajukanPada)} WIB',
                  ikon: Icons.send_outlined,
                ),
                BarisInfo(label: 'Usulan serah', nilai: batch.metode.label, ikon: Icons.swap_horiz),
                if (batch.catatan != null)
                  BarisInfo(label: 'Catatan sumber', nilai: batch.catatan!, ikon: Icons.notes_outlined),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.route_outlined, size: 18, color: Warna.teksRedup),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('Jalur', style: teks.bodyMedium!.copyWith(color: Warna.teksRedup)),
                      ),
                      RouteBadge(jalur: data.jalurById(batch.jalurId)),
                    ],
                  ),
                ),
                if (kategori != null && kategori.kriteria.isNotEmpty) ...[
                  const SizedBox(height: Ukuran.jarakKecil),
                  Text('Kriteria kategori: ${kategori.kriteria.join(' · ')}', style: teks.bodySmall),
                ],
              ],
            ),
          ),
          if (kondisiPerhatian.isNotEmpty) ...[
            const SizedBox(height: Ukuran.jarakSedang),
            KotakInfo(
              teks: 'Sumber menandai material ini: ${kondisiPerhatian.join(', ')}. Cek foto dulu sebelum menerima.',
              jenis: JenisInfo.peringatan,
            ),
          ],
          const SizedBox(height: Ukuran.jarakBagian),

          if (bisaDiputuskan) ...[
            // Keputusan
            const KepalaBagian(judul: 'Keputusan pengolah'),
            const SizedBox(height: Ukuran.jarakKecil),
            Text('Cara serah terima', style: teks.titleSmall),
            const SizedBox(height: Ukuran.jarakKecil),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _KartuMetode(
                    metode: MetodeSerah.diambilPengolah,
                    ikon: Icons.local_shipping_outlined,
                    keterangan: 'Kamu ambil ke lokasi sumber',
                    terpilih: _metode == MetodeSerah.diambilPengolah,
                    onTap: () => setState(() => _metode = MetodeSerah.diambilPengolah),
                  ),
                ),
                const SizedBox(width: Ukuran.jarakSedang),
                Expanded(
                  child: _KartuMetode(
                    metode: MetodeSerah.diantarSumber,
                    ikon: Icons.storefront_outlined,
                    keterangan: 'Sumber antar ke lokasimu',
                    terpilih: _metode == MetodeSerah.diantarSumber,
                    onTap: () => setState(() => _metode = MetodeSerah.diantarSumber),
                  ),
                ),
              ],
            ),
            if (_metode != batch.metode) ...[
              const SizedBox(height: Ukuran.jarakKecil),
              Text(
                'Berbeda dari usulan sumber (${batch.metode.label}). Kabari sumber agar tidak salah paham.',
                style: teks.bodySmall!.copyWith(color: Warna.peringatanTua),
              ),
            ],
            const SizedBox(height: Ukuran.jarakBesar),
            Text('Jadwal serah terima', style: teks.titleSmall),
            const SizedBox(height: Ukuran.jarakKecil),
            Row(
              children: [
                Expanded(
                  child: _TombolWaktu(
                    label: 'Tanggal',
                    nilai: formatTanggal(_jadwal),
                    ikon: Icons.calendar_today_outlined,
                    onTap: _pilihTanggal,
                  ),
                ),
                const SizedBox(width: Ukuran.jarakSedang),
                Expanded(
                  child: _TombolWaktu(
                    label: 'Jam',
                    nilai: '${formatJam(_jadwal)} WIB',
                    ikon: Icons.schedule_outlined,
                    onTap: _pilihJam,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Ukuran.jarakBesar),
            const KotakInfo(teks: teksKeamananMaterial),
            const SizedBox(height: Ukuran.jarakKecil),
            Text(
              'Menolak atau meminta revisi wajib disertai alasan, supaya mitra sumber tahu apa yang perlu diperbaiki.',
              style: teks.bodySmall,
            ),
          ] else
            KotakInfo(
              judul: 'Batch sudah diputuskan',
              teks: 'Status batch ini ${batch.status.label}, jadi tidak perlu ditinjau lagi.',
            ),
        ],
      ),
      bottomNavigationBar: bisaDiputuskan
          ? BilahAksiBawah(
              children: [
                OutlinedButton(
                  onPressed: mengirim ? null : () => _tindakLanjut(batch),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Warna.bahayaTua,
                    side: const BorderSide(color: Warna.bahayaMuda, width: 1.5),
                  ),
                  child: const Text('Tolak / revisi'),
                ),
                TombolKirim(
                  label: 'Terima batch',
                  mengirim: mengirim,
                  tungguLama: tungguLama,
                  onPressed: () => _terima(batch),
                ),
              ],
            )
          : null,
    );
  }
}

/// Lembar bawah untuk meminta revisi atau menolak batch, lengkap dengan alasan.
class _LembarTindakLanjut extends StatefulWidget {
  const _LembarTindakLanjut({required this.kode});

  final String kode;

  @override
  State<_LembarTindakLanjut> createState() => _LembarTindakLanjutState();
}

class _LembarTindakLanjutState extends State<_LembarTindakLanjut> with KirimSekali {
  final _alasan = TextEditingController();
  var _pilihan = TindakLanjut.mintaRevisi;
  String? _error;

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    final data = context.read<BioRouteState>();
    final pilihan = _pilihan;
    final hasil = await kirimSekali(
      () => pilihan == TindakLanjut.tolak
          ? data.tolakBatch(widget.kode, _alasan.text)
          : data.mintaRevisi(widget.kode, _alasan.text),
    );
    if (!mounted || hasil == null) return;
    if (!hasil.berhasil) {
      setState(() => _error = hasil.pesanError);
      return;
    }
    Navigator.of(context).pop(pilihan);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final tolak = _pilihan == TindakLanjut.tolak;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Ukuran.tepiLayar,
        0,
        Ukuran.tepiLayar,
        Ukuran.tepiLayar + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Tindak lanjut ${widget.kode}', style: teks.titleLarge),
            const SizedBox(height: Ukuran.jarakSedang),
            SegmentedButton<TindakLanjut>(
              segments: [
                for (final pilihan in TindakLanjut.values) ButtonSegment(value: pilihan, label: Text(pilihan.label)),
              ],
              selected: {_pilihan},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: tolak ? Warna.bahayaMuda : Warna.peringatanMuda,
                selectedForegroundColor: tolak ? Warna.bahayaTua : Warna.peringatanTua,
                side: const BorderSide(color: Warna.garis),
              ),
              onSelectionChanged: (pilihan) => setState(() {
                _pilihan = pilihan.first;
                _error = null;
              }),
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            Text(_pilihan.keterangan, style: teks.bodySmall),
            const SizedBox(height: Ukuran.jarakBesar),
            Text('Contoh alasan', style: teks.labelMedium!.copyWith(color: Warna.teksRedup)),
            const SizedBox(height: Ukuran.jarakKecil),
            Wrap(
              spacing: Ukuran.jarakKecil,
              runSpacing: Ukuran.jarakKecil,
              children: [
                for (final contoh in _pilihan.contohAlasan)
                  ActionChip(
                    label: Text(contoh),
                    onPressed: () => setState(() {
                      _alasan.text = contoh;
                      _error = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: Ukuran.jarakBesar),
            TextField(
              key: const Key('isian-alasan'),
              controller: _alasan,
              minLines: 2,
              maxLines: 4,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Alasan',
                hintText: 'Tulis alasan minimal 10 karakter',
                alignLabelWithHint: true,
                errorText: _error,
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            TombolKirim(
              label: tolak ? 'Tolak batch' : 'Kirim permintaan revisi',
              mengirim: mengirim,
              tungguLama: tungguLama,
              onPressed: _kirim,
              style: tolak ? FilledButton.styleFrom(backgroundColor: Warna.bahayaTua) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu pilihan cara serah terima: ikon, nama cara, keterangan, dan tanda centang saat terpilih.
class _KartuMetode extends StatelessWidget {
  const _KartuMetode({
    required this.metode,
    required this.ikon,
    required this.keterangan,
    required this.terpilih,
    required this.onTap,
  });

  final MetodeSerah metode;
  final IconData ikon;
  final String keterangan;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Semantics(
      selected: terpilih,
      button: true,
      child: Material(
        color: terpilih ? Warna.brandMuda : Warna.latar,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Ukuran.radiusKartu),
          side: BorderSide(color: terpilih ? Warna.brand : Warna.garis, width: terpilih ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Ukuran.jarakSedang),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(ikon, color: terpilih ? Warna.brand : Warna.teksRedup),
                    const Spacer(),
                    Icon(
                      terpilih ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 20,
                      color: terpilih ? Warna.brand : Warna.garis,
                    ),
                  ],
                ),
                const SizedBox(height: Ukuran.jarakKecil),
                Text(metode.label, style: teks.titleSmall!.copyWith(color: terpilih ? Warna.brandTua : Warna.teks)),
                Text(keterangan, style: teks.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol berbentuk kolom isian untuk memilih tanggal atau jam.
class _TombolWaktu extends StatelessWidget {
  const _TombolWaktu({required this.label, required this.nilai, required this.ikon, required this.onTap});

  final String label;
  final String nilai;
  final IconData ikon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Material(
      color: Warna.latarRedup,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Ukuran.radiusKontrol)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Ukuran.jarakSedang, vertical: 10),
          child: Row(
            children: [
              Icon(ikon, size: 20, color: Warna.brand),
              const SizedBox(width: Ukuran.jarakKecil),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                    Text(nilai, style: teks.titleSmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
