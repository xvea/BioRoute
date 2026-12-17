import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../navigasi/kerangka_peran.dart';
import '../../navigasi/kerangka_tab.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/kartu.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import 'layar_detail_batch.dart';

/// Tahap setelah batch diajukan, ditampilkan di S5.
const tahapSetelahDiajukan = [
  (judul: 'Ditinjau admin', isi: 'Admin memeriksa data dan foto batch.'),
  (judul: 'Ditawarkan ke pengolah', isi: 'Batch ditawarkan ke mitra pengolah yang jalurnya sesuai.'),
  (judul: 'Dijadwalkan', isi: 'Pengolah menerima batch dan menentukan jadwal serah terima.'),
];

/// S5 Batch Terkirim: konfirmasi setelah batch diajukan atau diajukan ulang.
class LayarBatchTerkirim extends StatelessWidget {
  const LayarBatchTerkirim({super.key, required this.kode});

  /// Kode batch yang baru diajukan.
  final String kode;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final batch = data.batchByKode(kode);
    final teks = Theme.of(context).textTheme;

    if (batch == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Batch Terkirim')),
        body: const Center(
          child: TampilanKosong(ikon: Icons.search_off, judul: 'Batch tidak ditemukan', pesan: 'Coba buka menu Batch.'),
        ),
      );
    }

    final ajukanUlang = batch.riwayat.length > 1;
    final kategori = data.kategoriById(batch.kategoriId);

    return Scaffold(
      appBar: AppBar(title: const Text('Batch Terkirim')),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          const SizedBox(height: Ukuran.jarakBesar),
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(color: Warna.brandMuda, shape: BoxShape.circle),
              child: const Icon(Icons.check_circle, color: Warna.brandTua, size: 44),
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          Text(
            ajukanUlang ? 'Batch berhasil diajukan ulang' : 'Batch berhasil diajukan',
            textAlign: TextAlign.center,
            style: teks.headlineMedium,
          ),
          const SizedBox(height: Ukuran.jarakKecil),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Warna.brandMuda,
                borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
              ),
              child: Text(batch.kode, style: teks.labelLarge!.copyWith(color: Warna.brandTua)),
            ),
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Text(
            'Admin akan meninjau data sebelum batch ditawarkan ke mitra pengolah.',
            textAlign: TextAlign.center,
            style: teks.bodyLarge!.copyWith(color: Warna.teksRedup),
          ),
          const SizedBox(height: Ukuran.jarakBagian),
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Berat dilaporkan', style: teks.bodyMedium!.copyWith(color: Warna.teksRedup)),
                    ),
                    StatusBadge(status: batch.status),
                  ],
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatAngka(batch.beratKg),
                        style: teks.displaySmall!.copyWith(color: Warna.brandTua),
                      ),
                      TextSpan(
                        text: ' kg',
                        style: teks.titleMedium!.copyWith(color: Warna.teksRedup),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Ukuran.jarakSedang),
                BarisInfo(label: 'Material', nilai: batch.namaMaterial, ikon: Icons.inventory_2_outlined),
                BarisInfo(label: 'Jenis', nilai: kategori?.nama ?? tandaKosong, ikon: Icons.category_outlined),
                BarisInfo(
                  label: 'Dikirim',
                  nilai: formatTanggalJam(batch.riwayat.last.waktu),
                  ikon: Icons.schedule_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBagian),
          const KepalaBagian(judul: 'Tahap berikutnya'),
          const SizedBox(height: Ukuran.jarakKecil),
          Kartu(
            child: Column(
              children: [
                for (final (i, tahap) in tahapSetelahDiajukan.indexed)
                  _BarisTahap(nomor: i + 1, judul: tahap.judul, isi: tahap.isi, aktif: i == 0),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          const KotakInfo(teks: 'Pantau perkembangan batch kapan saja lewat menu Batch.'),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Warna.garis)),
          ),
          padding: const EdgeInsets.fromLTRB(Ukuran.tepiLayar, 12, Ukuran.tepiLayar, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                // Tutup layar-layar sebelumnya dulu, supaya tombol kembali di Detail langsung ke daftar
                onPressed: () => Navigator.of(context)
                  ..popUntil((rute) => rute.isFirst)
                  ..push(MaterialPageRoute<void>(builder: (_) => LayarDetailBatch(kode: kode))),
                child: const Text('Lihat detail batch'),
              ),
              TextButton(
                onPressed: () => KerangkaTab.pindah(context, TabSumber.beranda),
                child: const Text('Kembali ke beranda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satu baris tahap bernomor; tahap aktif ditandai "Sedang berjalan".
class _BarisTahap extends StatelessWidget {
  const _BarisTahap({required this.nomor, required this.judul, required this.isi, required this.aktif});

  final int nomor;
  final String judul;
  final String isi;
  final bool aktif;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: aktif ? Warna.brandTua : Warna.latarRedup,
            child: Text('$nomor', style: teks.labelMedium!.copyWith(color: aktif ? Warna.latar : Warna.teksRedup)),
          ),
          const SizedBox(width: Ukuran.jarakSedang),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: Ukuran.jarakKecil,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(judul, style: teks.titleSmall),
                    if (aktif) Text('Sedang berjalan', style: teks.labelSmall!.copyWith(color: Warna.sukses)),
                  ],
                ),
                Text(isi, style: teks.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
