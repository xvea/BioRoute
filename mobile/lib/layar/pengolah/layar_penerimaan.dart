import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/penerimaan.dart';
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
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import 'layar_konfirmasi_penerimaan.dart';
import 'layar_update_proses.dart';

/// P4 Penerimaan: batch yang sudah diterima pengolah, dikelompokkan per tahap
/// (Terjadwal → Di tujuan → Diproses → Selesai), dengan tombol ke langkah berikutnya.
class LayarPenerimaan extends StatefulWidget {
  const LayarPenerimaan({super.key});

  @override
  State<LayarPenerimaan> createState() => _LayarPenerimaanState();
}

class _LayarPenerimaanState extends State<LayarPenerimaan> {
  // null = belum dipilih pengguna, jadi dipakai tab berjalan pertama yang ada isinya
  TahapPenerimaan? _tahap;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final semua = data.batchPengolah;
    final jumlah = hitungPerTahap(semua);
    final tahap = _tahap ?? tahapAwal(jumlah);
    final daftar = saringPenerimaan(semua, tahap);

    return Scaffold(
      appBar: KepalaAplikasi(pengguna: data.pengguna, onAvatar: () => KerangkaTab.pindah(context, TabPengolah.profil)),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          Text('Penerimaan', style: teks.headlineLarge),
          Text(
            'Kelola jadwal kedatangan, timbangan, dan tahap pengolahan.',
            style: teks.bodyMedium!.copyWith(color: Warna.teksRedup),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final pilihan in TahapPenerimaan.values)
                  Padding(
                    padding: const EdgeInsets.only(right: Ukuran.jarakKecil),
                    child: ChoiceChip(
                      label: Text('${pilihan.label} (${jumlah[pilihan]})'),
                      selected: tahap == pilihan,
                      onSelected: (_) => setState(() => _tahap = pilihan),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          const KotakInfo(judul: 'Standar verifikasi mutu', teks: teksKeamananMaterial),
          const SizedBox(height: Ukuran.jarakBagian),
          Row(
            children: [
              Expanded(
                child: Text(tahap.judulDaftar.toUpperCase(), style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
              ),
              Text('${daftar.length} batch', style: teks.labelMedium!.copyWith(color: Warna.teksRedup)),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          if (daftar.isEmpty)
            _Kosong(tahap: tahap)
          else
            for (final batch in daftar) ...[_KartuPenerimaan(batch: batch), const SizedBox(height: Ukuran.jarakSedang)],
        ],
      ),
    );
  }
}

/// Tampilan kosong yang pesannya menyesuaikan tab.
class _Kosong extends StatelessWidget {
  const _Kosong({required this.tahap});

  final TahapPenerimaan tahap;

  @override
  Widget build(BuildContext context) {
    final (judul, pesan) = switch (tahap) {
      TahapPenerimaan.terjadwal => (
        'Tidak ada jadwal kedatangan',
        'Batch yang kamu terima di tab Tersedia akan muncul di sini sesuai jadwalnya.',
      ),
      TahapPenerimaan.diTujuan => ('Tidak ada antrean', 'Batch yang sudah ditimbang dan belum diolah muncul di sini.'),
      TahapPenerimaan.diproses => ('Tidak ada yang diolah', 'Batch yang sedang diolah muncul di sini.'),
      TahapPenerimaan.selesai => ('Belum ada batch selesai', 'Batch yang selesai diolah muncul di sini.'),
    };
    return TampilanKosong(
      ikon: Icons.local_shipping_outlined,
      judul: judul,
      pesan: pesan,
      aksi: tahap == TahapPenerimaan.terjadwal
          ? OutlinedButton(
              onPressed: () => KerangkaTab.pindah(context, TabPengolah.tersedia),
              child: const Text('Lihat batch tersedia'),
            )
          : null,
    );
  }
}

/// Kartu satu batch di layar Penerimaan. Tombolnya menyesuaikan status batch.
class _KartuPenerimaan extends StatelessWidget {
  const _KartuPenerimaan({required this.batch});

  final Batch batch;

  void _buka(BuildContext context) {
    final layar = batch.status == StatusBatch.dijadwalkan
        ? LayarKonfirmasiPenerimaan(kode: batch.kode)
        : LayarUpdateProses(kode: batch.kode);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => layar));
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final sumber = data.mitraById(batch.sumberId);
    final terjadwal = batch.status == StatusBatch.dijadwalkan;

    final (labelBerat, nilaiBerat) = switch (batch.status) {
      StatusBatch.dijadwalkan => ('Dilaporkan sumber', formatKg(batch.beratKg)),
      StatusBatch.selesai => ('Hasil olahan', formatKg(batch.beratHasilKg)),
      _ => ('Ditimbang', formatKg(batch.beratDiterimaKg)),
    };
    final tombol = switch (batch.status) {
      StatusBatch.dijadwalkan => FilledButton.icon(
        onPressed: () => _buka(context),
        icon: const Icon(Icons.how_to_reg_outlined),
        label: const Text('Konfirmasi tiba'),
      ),
      StatusBatch.selesai => OutlinedButton(onPressed: () => _buka(context), child: const Text('Lihat proses')),
      _ => FilledButton.icon(
        onPressed: () => _buka(context),
        icon: const Icon(Icons.autorenew),
        label: const Text('Update proses'),
      ),
    };

    return Kartu(
      onTap: () => _buka(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: Ukuran.jarakKecil,
            runSpacing: Ukuran.jarakKecil,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: ShapeDecoration(
                  color: terjadwal ? Warna.brandTua : Warna.latarRedup,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  formatTanggalSingkat(batch.jadwalSerah),
                  style: teks.labelMedium!.copyWith(color: terjadwal ? Warna.latar : Warna.teks),
                ),
              ),
              Lencana(
                teks: batch.metode.label,
                ikon: batch.metode == MetodeSerah.diambilPengolah
                    ? Icons.local_shipping_outlined
                    : Icons.storefront_outlined,
                gaya: (latar: Warna.brandMuda, teks: Warna.brandTua, garis: Warna.brandMuda),
              ),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Container(
            padding: const EdgeInsets.all(Ukuran.jarakSedang),
            decoration: BoxDecoration(
              color: Warna.latarRedup,
              borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
            ),
            child: Row(
              children: [
                IkonKategori(kategoriId: batch.kategoriId, ukuran: 44),
                const SizedBox(width: Ukuran.jarakSedang),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(batch.namaMaterial, style: teks.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                      Text(
                        '${sumber?.nama ?? batch.sumberId} · ${sumber?.kecamatan ?? ''}',
                        style: teks.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(batch.kode, style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(labelBerat, style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                    Text(nilaiBerat, style: teks.titleMedium!.copyWith(color: Warna.brandTua)),
                  ],
                ),
              ),
              tombol,
            ],
          ),
        ],
      ),
    );
  }
}
