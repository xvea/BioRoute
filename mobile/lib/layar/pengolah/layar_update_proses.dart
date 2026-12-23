import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/penerimaan.dart';
import '../../logika/validasi.dart';
import '../../model/batch.dart';
import '../../model/status.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/kartu.dart';
import '../../widget/route_badge.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import '../../widget/tombol_kirim.dart';

/// P6 Update Proses: memperbarui tahap pengolahan (Antre → Diproses → Selesai), berat hasil, dan catatan proses.
class LayarUpdateProses extends StatefulWidget {
  const LayarUpdateProses({super.key, required this.kode});

  /// Kode batch yang diperbarui tahap prosesnya.
  final String kode;

  @override
  State<LayarUpdateProses> createState() => _LayarUpdateProsesState();
}

class _LayarUpdateProsesState extends State<LayarUpdateProses> with KirimSekali {
  final _hasil = TextEditingController();
  final _catatan = TextEditingController();
  TahapProses? _tujuan;
  var _sudahDiisi = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Isian diambil dari data batch cukup sekali, saat layar pertama dibuka
    if (_sudahDiisi) return;
    _sudahDiisi = true;
    final batch = context.read<BioRouteState>().batchByKode(widget.kode);
    if (batch == null) return;
    _tujuan = tahapProsesDari(batch.status);
    _hasil.text = batch.beratHasilKg == null ? '' : formatAngka(batch.beratHasilKg!);
    _catatan.text = batch.catatanProses ?? '';
  }

  @override
  void dispose() {
    _hasil.dispose();
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _simpan(Batch batch) async {
    final data = context.read<BioRouteState>();
    final errorBerat = cekBeratHasil(_hasil.text, batch.beratDiterimaKg ?? batch.beratKg);
    if (errorBerat != null) {
      tampilkanPesan(context, errorBerat, error: true);
      return;
    }
    final hasil = await kirimSekali(
      () => data.updateProses(
        batch.kode,
        tujuan: _tujuan!.status,
        beratHasilKg: ubahKeAngka(_hasil.text),
        catatan: _catatan.text,
      ),
    );
    if (!mounted || hasil == null) return;
    if (!hasil.berhasil) {
      tampilkanPesan(context, hasil.pesanError!, error: true);
      return;
    }
    tampilkanPesan(context, 'Update proses ${batch.kode} disimpan: ${hasil.batch!.status.label}.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final batch = data.batchByKode(widget.kode);
    if (batch == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Update Proses')),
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
    final sekarang = tahapProsesDari(batch.status);
    final bisaDiubah = batch.status == StatusBatch.diterima || batch.status == StatusBatch.diproses;
    final beratDiterima = batch.beratDiterimaKg ?? batch.beratKg;

    return Scaffold(
      appBar: AppBar(title: const Text('Update Proses')),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KODE BATCH', style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                    Text(batch.kode, style: teks.titleLarge),
                  ],
                ),
              ),
              StatusBadge(status: batch.status),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          _KartuMaterial(batch: batch, data: data),
          const SizedBox(height: Ukuran.jarakBagian),

          const KepalaBagian(judul: 'Tahapan pengolahan'),
          const SizedBox(height: Ukuran.jarakKecil),
          Kartu(
            child: Column(
              children: [
                for (final tahap in TahapProses.values)
                  _BarisTahap(
                    batch: batch,
                    tahap: tahap,
                    sekarang: sekarang,
                    terakhir: tahap == TahapProses.values.last,
                  ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBagian),

          if (bisaDiubah) ...[
            const KepalaBagian(judul: 'Pilih tahap'),
            const SizedBox(height: Ukuran.jarakKecil),
            SegmentedButton<TahapProses>(
              segments: [
                for (final tahap in TahapProses.values)
                  ButtonSegment(
                    value: tahap,
                    label: Text(tahap.label),
                    enabled: sekarang != null && bolehPilihTahap(sekarang, tahap),
                  ),
              ],
              selected: {_tujuan!},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: Warna.brand,
                selectedForegroundColor: Warna.latar,
                side: const BorderSide(color: Warna.garis),
              ),
              onSelectionChanged: (pilihan) => setState(() => _tujuan = pilihan.first),
            ),
            const SizedBox(height: Ukuran.jarakKecil),
            Text(_tujuan?.keterangan ?? '', style: teks.bodySmall),
            const SizedBox(height: Ukuran.jarakBagian),
            TextField(
              key: const Key('isian-berat-hasil'),
              controller: _hasil,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Berat hasil olahan (opsional)',
                hintText: 'Contoh: 4,5',
                prefixIcon: const Icon(Icons.scale_outlined),
                suffixText: 'kg',
                helperText: 'Isi kalau hasil sudah ditimbang. Maks. ${formatKg(beratDiterima)}.',
              ),
            ),
            const SizedBox(height: Ukuran.jarakBesar),
            TextField(
              key: const Key('isian-catatan-proses'),
              controller: _catatan,
              minLines: 3,
              maxLines: 5,
              maxLength: maksPanjangCatatanProses,
              decoration: const InputDecoration(
                labelText: 'Catatan proses (opsional)',
                hintText: 'Contoh: kelembapan media baik, larva mulai aktif makan.',
                alignLabelWithHint: true,
              ),
            ),
          ] else ...[
            const KepalaBagian(judul: 'Hasil pengolahan'),
            const SizedBox(height: Ukuran.jarakKecil),
            Kartu(
              child: Column(
                children: [
                  BarisInfo(label: 'Berat diterima', nilai: formatKg(batch.beratDiterimaKg)),
                  BarisInfo(label: 'Hasil olahan', nilai: formatKg(batch.beratHasilKg)),
                  BarisInfo(label: 'Catatan proses', nilai: batch.catatanProses ?? tandaKosong),
                ],
              ),
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            KotakInfo(
              teks: batch.status == StatusBatch.selesai
                  ? 'Proses batch ini sudah selesai dan tidak bisa diubah lagi.'
                  : 'Tahap proses bisa diperbarui setelah material diterima dan ditimbang.',
            ),
          ],
        ],
      ),
      bottomNavigationBar: bisaDiubah
          ? BilahAksiBawah(
              children: [
                TombolKirim(
                  label: 'Simpan update',
                  labelMengirim: 'Menyimpan…',
                  ikon: Icons.check_circle_outline,
                  mengirim: mengirim,
                  tungguLama: tungguLama,
                  onPressed: () => _simpan(batch),
                ),
              ],
            )
          : null,
    );
  }
}

/// Kartu hijau muda: nama material, sumber, berat diterima, dan jalur.
class _KartuMaterial extends StatelessWidget {
  const _KartuMaterial({required this.batch, required this.data});

  final Batch batch;
  final BioRouteState data;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final sumber = data.mitraById(batch.sumberId);
    return Container(
      padding: const EdgeInsets.all(Ukuran.jarakBesar),
      decoration: BoxDecoration(color: Warna.brandMuda, borderRadius: BorderRadius.circular(Ukuran.radiusKartu)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(batch.namaMaterial, style: teks.headlineSmall),
                    Text('Sumber: ${sumber?.nama ?? batch.sumberId}', style: teks.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: Ukuran.jarakKecil),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Warna.latar,
                  borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
                ),
                child: Text(
                  '${formatKg(batch.beratDiterimaKg ?? batch.beratKg)} diterima',
                  style: teks.labelLarge!.copyWith(color: Warna.brandTua),
                ),
              ),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          RouteBadge(jalur: data.jalurById(batch.jalurId)),
        ],
      ),
    );
  }
}

/// Satu baris garis waktu tahap: lingkaran penanda, judul, dan waktu dari riwayat.
class _BarisTahap extends StatelessWidget {
  const _BarisTahap({required this.batch, required this.tahap, required this.sekarang, required this.terakhir});

  final Batch batch;
  final TahapProses tahap;
  final TahapProses? sekarang;
  final bool terakhir;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final indeksSekarang = sekarang?.index ?? -1;
    // Tahap Selesai yang sudah tercapai juga dianggap sudah lewat (dicentang)
    final sudahLewat = tahap.index < indeksSekarang || (tahap == sekarang && tahap == TahapProses.selesai);
    final aktif = tahap == sekarang && !sudahLewat;
    final waktu = waktuTahapProses(batch, tahap);

    final Widget lingkaran;
    if (sudahLewat) {
      lingkaran = const CircleAvatar(
        radius: 12,
        backgroundColor: Warna.brand,
        child: Icon(Icons.check, size: 14, color: Warna.latar),
      );
    } else if (aktif) {
      lingkaran = const CircleAvatar(
        radius: 12,
        backgroundColor: Warna.brandTua,
        child: Icon(Icons.circle, size: 8, color: Warna.latar),
      );
    } else {
      lingkaran = const CircleAvatar(
        radius: 12,
        backgroundColor: Warna.latarRedup,
        child: Icon(Icons.schedule, size: 14, color: Warna.teksRedup),
      );
    }

    final keterangan = <String>[
      if (waktu != null) formatTanggalJam(waktu),
      if (tahap == TahapProses.antre && batch.beratDiterimaKg != null) 'Bobot ${formatKg(batch.beratDiterimaKg)}',
      if (tahap == TahapProses.selesai && batch.beratHasilKg != null) 'Hasil ${formatKg(batch.beratHasilKg)}',
    ];

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              lingkaran,
              if (!terakhir) Expanded(child: Container(width: 2, color: sudahLewat ? Warna.brand : Warna.garis)),
            ],
          ),
          const SizedBox(width: Ukuran.jarakSedang),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: terakhir ? 0 : Ukuran.jarakBesar),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          tahap.judul,
                          style: teks.titleSmall!.copyWith(
                            color: sudahLewat || aktif ? Warna.brandTua : Warna.teksRedup,
                          ),
                        ),
                      ),
                      if (aktif) ...[
                        const SizedBox(width: Ukuran.jarakKecil),
                        Lencana(
                          teks: 'Saat ini',
                          gaya: (latar: Warna.brandMuda, teks: Warna.brandTua, garis: Warna.brandMuda),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    keterangan.isNotEmpty
                        ? keterangan.join(' · ')
                        : (aktif ? tahap.keterangan : (sudahLewat ? 'Sudah dilewati' : 'Belum dimulai')),
                    style: teks.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
