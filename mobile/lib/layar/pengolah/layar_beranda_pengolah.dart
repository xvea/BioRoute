import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/ringkasan_beranda.dart';
import '../../model/batch.dart';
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
import 'layar_konfirmasi_penerimaan.dart';

/// P1 Beranda Mitra Pengolah: total diterima, batch yang ditawarkan, dan jadwal serah terima.
class LayarBerandaPengolah extends StatelessWidget {
  const LayarBerandaPengolah({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final mitra = data.pengguna;
    final teks = Theme.of(context).textTheme;
    if (mitra == null) return const SizedBox.shrink();
    final ringkasan = ringkasanPengolah(data.batchPengolah);
    final jalur = data.jalurById(mitra.jalurId);

    return Scaffold(
      appBar: KepalaAplikasi(pengguna: mitra, onAvatar: () => KerangkaTab.pindah(context, TabPengolah.profil)),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          // Sapaan
          Wrap(
            spacing: Ukuran.jarakKecil,
            runSpacing: Ukuran.jarakKecil,
            children: [
              VerifikasiBadge(status: mitra.statusVerifikasi),
              RouteBadge(jalur: jalur),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Text('${salamWaktu(DateTime.now())}, ${namaDepan(mitra.penanggungJawab)}', style: teks.headlineMedium),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 18, color: Warna.teksRedup),
              const SizedBox(width: 4),
              Expanded(
                child: Text(mitra.nama, style: teks.bodyLarge!.copyWith(color: Warna.teksRedup)),
              ),
            ],
          ),
          const SizedBox(height: Ukuran.jarakBesar),

          _KartuRingkasan(ringkasan: ringkasan, kapasitasKg: mitra.kapasitasKgPerHari),
          const SizedBox(height: Ukuran.jarakBesar),

          // Batch yang ditawarkan admin
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Warna.brandMuda,
                        borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
                      ),
                      child: const Icon(Icons.move_to_inbox_outlined, color: Warna.brand),
                    ),
                    const SizedBox(width: Ukuran.jarakSedang),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ringkasan.jumlahTersedia == 0
                                ? 'Belum ada batch baru'
                                : '${ringkasan.jumlahTersedia} batch baru menunggu keputusan',
                            style: teks.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Batch yang sudah disetujui admin dan sesuai jalur ${jalur?.nama ?? 'kamu'} akan muncul di sini.',
                            style: teks.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (ringkasan.jumlahTersedia > 0) ...[
                  const SizedBox(height: Ukuran.jarakBesar),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => KerangkaTab.pindah(context, TabPengolah.tersedia),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Lihat batch tersedia'),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBagian),

          // Jadwal serah terima
          KepalaBagian(
            judul: 'Jadwal serah terima (${ringkasan.jadwal.length})',
            teksAksi: 'Penerimaan',
            onAksi: () => KerangkaTab.pindah(context, TabPengolah.penerimaan),
          ),
          const SizedBox(height: Ukuran.jarakKecil),
          if (ringkasan.jadwal.isEmpty)
            const TampilanKosong(
              ikon: Icons.event_available_outlined,
              judul: 'Tidak ada jadwal',
              pesan: 'Batch yang kamu terima akan muncul di sini sesuai jadwal serah terimanya.',
            )
          else
            for (final batch in ringkasan.jadwal) ...[
              _KartuJadwal(batch: batch),
              const SizedBox(height: Ukuran.jarakSedang),
            ],

          // Pengingat proses
          if (ringkasan.dalamProses.isNotEmpty) ...[
            const SizedBox(height: Ukuran.jarakKecil),
            Kartu(
              warna: Warna.brandMuda,
              onTap: () => KerangkaTab.pindah(context, TabPengolah.penerimaan),
              child: Row(
                children: [
                  const Icon(Icons.autorenew, color: Warna.brandTua),
                  const SizedBox(width: Ukuran.jarakSedang),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${ringkasan.dalamProses.length} batch dalam proses',
                          style: teks.titleSmall!.copyWith(color: Warna.brandTua),
                        ),
                        Text('Perbarui tahap proses setelah selesai diolah.', style: teks.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Warna.brandTua),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kartu hijau tua: total diterima, berat yang sedang diolah, dan kapasitas harian.
class _KartuRingkasan extends StatelessWidget {
  const _KartuRingkasan({required this.ringkasan, required this.kapasitasKg});

  final RingkasanPengolah ringkasan;
  final double? kapasitasKg;

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final putihRedup = Warna.latar.withValues(alpha: 0.75);

    Widget kotak(String label, String nilai) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(Ukuran.jarakSedang),
          decoration: BoxDecoration(
            color: Warna.latar.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: teks.bodySmall!.copyWith(color: putihRedup)),
              const SizedBox(height: 2),
              Text(nilai, style: teks.titleLarge!.copyWith(color: Warna.latar)),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Warna.brandTua, borderRadius: BorderRadius.circular(Ukuran.radiusKartu)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TOTAL DITERIMA', style: teks.labelSmall!.copyWith(color: Warna.aksen)),
          const SizedBox(height: Ukuran.jarakKecil),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: formatAngka(ringkasan.totalDiterimaKg),
                  style: teks.displaySmall!.copyWith(color: Warna.latar, fontSize: 40),
                ),
                TextSpan(
                  text: ' kg',
                  style: teks.titleLarge!.copyWith(color: Warna.aksen),
                ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          Row(
            children: [
              kotak('Sedang diolah', formatKg(ringkasan.dalamProsesKg)),
              const SizedBox(width: Ukuran.jarakSedang),
              kotak('Kapasitas harian', formatKg(kapasitasKg)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Satu jadwal serah terima: jam, cara serah, nama sumber, material, dan berat.
class _KartuJadwal extends StatelessWidget {
  const _KartuJadwal({required this.batch});

  final Batch batch;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final sumber = data.mitraById(batch.sumberId);

    return Kartu(
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => LayarKonfirmasiPenerimaan(kode: batch.kode))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Warna.latarRedup,
                  borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
                ),
                child: Text(formatTanggalSingkat(batch.jadwalSerah), style: teks.labelLarge),
              ),
              const SizedBox(width: Ukuran.jarakKecil),
              Expanded(
                child: Text(
                  batch.metode.label,
                  textAlign: TextAlign.right,
                  style: teks.labelMedium!.copyWith(color: Warna.brand),
                ),
              ),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Row(
            children: [
              IkonKategori(kategoriId: batch.kategoriId, ukuran: 40),
              const SizedBox(width: Ukuran.jarakSedang),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sumber?.nama ?? batch.sumberId, style: teks.titleMedium),
                    Text(
                      '${batch.namaMaterial} · ${formatKg(batch.beratKg)}',
                      style: teks.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Warna.teksRedup),
            ],
          ),
          const SizedBox(height: Ukuran.jarakSedang),
          Text('Ketuk untuk mencatat timbangan saat material tiba.', style: teks.bodySmall),
        ],
      ),
    );
  }
}
