import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/hitung.dart';
import '../../logika/keputusan_pengolah.dart';
import '../../model/batch.dart';
import '../../model/status.dart';
import '../../navigasi/kerangka_peran.dart';
import '../../navigasi/kerangka_tab.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/ikon_kategori.dart';
import '../../widget/kartu.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/route_badge.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import 'layar_tinjau_batch.dart';

/// P2 Batch Tersedia: batch yang sudah disetujui admin dan ditawarkan ke pengolah ini,
/// bisa dicari dan disaring per kategori.
class LayarBatchTersedia extends StatefulWidget {
  const LayarBatchTersedia({super.key});

  @override
  State<LayarBatchTersedia> createState() => _LayarBatchTersediaState();
}

class _LayarBatchTersediaState extends State<LayarBatchTersedia> {
  final _cari = TextEditingController();
  String? _kategoriId;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final jalur = data.jalurById(data.pengguna?.jalurId);
    final semua = data.batchTersedia;
    final jumlah = hitungPerKategori(semua);
    String teksSumber(Batch batch) {
      final sumber = data.mitraById(batch.sumberId);
      return '${sumber?.nama ?? ''} ${sumber?.kecamatan ?? ''}';
    }

    final hasil = saringTersedia(semua, kategoriId: _kategoriId, kueri: _cari.text, teksSumber: teksSumber);
    // Chip kategori hanya untuk kategori yang ada batch-nya (atau yang sedang dipilih)
    final kategoriChip = data.kategori.where((k) => (jumlah[k.id] ?? 0) > 0 || k.id == _kategoriId);

    return Scaffold(
      appBar: KepalaAplikasi(pengguna: data.pengguna, onAvatar: () => KerangkaTab.pindah(context, TabPengolah.profil)),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          Text('Batch Tersedia', style: teks.headlineLarge),
          Text(
            semua.isEmpty ? 'Belum ada batch yang ditawarkan' : '${semua.length} batch menunggu keputusanmu',
            style: teks.bodyMedium!.copyWith(color: Warna.teksRedup),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          if (semua.isEmpty)
            TampilanKosong(
              ikon: Icons.move_to_inbox_outlined,
              judul: 'Belum ada batch tersedia',
              pesan: 'Batch yang disetujui admin dan sesuai jalur ${jalur?.nama ?? 'kamu'} akan muncul di sini.',
              aksi: OutlinedButton(
                onPressed: () => KerangkaTab.pindah(context, TabPengolah.penerimaan),
                child: const Text('Buka penerimaan'),
              ),
            )
          else ...[
            TextField(
              key: const Key('isian-cari-tersedia'),
              controller: _cari,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari material, sumber, atau kecamatan',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _cari.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_cari.clear),
                      ),
              ),
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: Ukuran.jarakKecil),
                    child: ChoiceChip(
                      label: Text('Semua (${semua.length})'),
                      selected: _kategoriId == null,
                      onSelected: (_) => setState(() => _kategoriId = null),
                    ),
                  ),
                  for (final kategori in kategoriChip)
                    Padding(
                      padding: const EdgeInsets.only(right: Ukuran.jarakKecil),
                      child: ChoiceChip(
                        label: Text('${kategori.nama} (${jumlah[kategori.id] ?? 0})'),
                        selected: _kategoriId == kategori.id,
                        onSelected: (_) => setState(() => _kategoriId = kategori.id),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Ukuran.jarakBesar),
            _KartuTotal(totalKg: totalKg(hasil), jumlahBatch: hasil.length, jalurId: data.pengguna?.jalurId),
            const SizedBox(height: Ukuran.jarakBesar),
            if (hasil.isEmpty)
              const TampilanKosong(
                ikon: Icons.search_off,
                judul: 'Tidak ada batch yang cocok',
                pesan: 'Coba ubah kata kunci atau pilih kategori lain.',
              )
            else
              for (final batch in hasil) ...[_KartuTersedia(batch: batch), const SizedBox(height: Ukuran.jarakSedang)],
          ],
        ],
      ),
    );
  }
}

/// Kotak hijau muda: total berat batch yang sedang ditampilkan dan jalur pengolah.
class _KartuTotal extends StatelessWidget {
  const _KartuTotal({required this.totalKg, required this.jumlahBatch, required this.jalurId});

  final double totalKg;
  final int jumlahBatch;
  final String? jalurId;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Ukuran.jarakBesar),
      decoration: BoxDecoration(color: Warna.brandMuda, borderRadius: BorderRadius.circular(Ukuran.radiusKartu)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: Warna.latar, borderRadius: BorderRadius.circular(Ukuran.radiusKontrol)),
            child: const Icon(Icons.scale_outlined, color: Warna.brand),
          ),
          const SizedBox(width: Ukuran.jarakSedang),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TOTAL TERSEDIA', style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatKg(totalKg),
                        style: teks.titleLarge!.copyWith(color: Warna.brandTua),
                      ),
                      TextSpan(text: ' · $jumlahBatch batch', style: teks.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          RouteBadge(jalur: context.watch<BioRouteState>().jalurById(jalurId)),
        ],
      ),
    );
  }
}

/// Kartu satu batch tersedia: material, sumber, berat, kondisi, batas tinjau, dan tombol Tinjau.
class _KartuTersedia extends StatelessWidget {
  const _KartuTersedia({required this.batch});

  final Batch batch;

  void _tinjau(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LayarTinjauBatch(kode: batch.kode)));
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final sumber = data.mitraById(batch.sumberId);
    final batas = batasTinjau(batch, data.parameter.maksWaktuTinjauJam);

    return Kartu(
      onTap: () => _tinjau(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IkonKategori(kategoriId: batch.kategoriId, ukuran: 44),
              const SizedBox(width: Ukuran.jarakSedang),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(batch.namaMaterial, style: teks.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text(
                      sumber?.nama ?? batch.sumberId,
                      style: teks.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Ukuran.jarakKecil),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatKg(batch.beratKg), style: teks.titleLarge!.copyWith(color: Warna.brandTua)),
                  Text('dilaporkan', style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                ],
              ),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Wrap(
            spacing: Ukuran.jarakSedang,
            runSpacing: 4,
            children: [
              _Keterangan(ikon: Icons.place_outlined, teks: sumber?.kecamatan ?? tandaKosong),
              _Keterangan(ikon: Icons.schedule, teks: 'Diajukan ${formatTanggalSingkat(batch.diajukanPada)}'),
              _Keterangan(ikon: Icons.image_outlined, teks: '${batch.jumlahFoto} foto'),
            ],
          ),
          if (batch.kondisi.isNotEmpty) ...[
            const SizedBox(height: Ukuran.jarakSedang),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final kondisi in batch.kondisi)
                  Lencana(
                    teks: kondisi,
                    ikon: kondisiPerluPerhatian.contains(kondisi) ? Icons.warning_amber_rounded : Icons.check,
                    gaya: kondisiPerluPerhatian.contains(kondisi)
                        ? (latar: Warna.peringatanMuda, teks: Warna.peringatanTua, garis: Warna.peringatanMuda)
                        : (latar: Warna.latarRedup, teks: Warna.teks, garis: Warna.latarRedup),
                  ),
              ],
            ),
          ],
          const SizedBox(height: Ukuran.jarakSedang),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Warna.brandMuda,
              borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, size: 18, color: Warna.brandTua),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Tinjau sebelum ${formatTanggalSingkat(batas)} WIB',
                    style: teks.labelMedium!.copyWith(color: Warna.brandTua),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Row(
            children: [
              Expanded(
                child: _Keterangan(
                  ikon: batch.metode == MetodeSerah.diambilPengolah
                      ? Icons.local_shipping_outlined
                      : Icons.storefront_outlined,
                  teks: batch.metode.label,
                ),
              ),
              const SizedBox(width: Ukuran.jarakKecil),
              FilledButton.icon(
                onPressed: () => _tinjau(context),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Tinjau'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Ikon kecil dan teks abu, contoh ikon lokasi + "Purwokerto Utara".
class _Keterangan extends StatelessWidget {
  const _Keterangan({required this.ikon, required this.teks});

  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 16, color: Warna.teksRedup),
        const SizedBox(width: 4),
        Flexible(
          child: Text(teks, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
