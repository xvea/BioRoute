import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/ringkasan_beranda.dart';
import '../../navigasi/kerangka_peran.dart';
import '../../navigasi/kerangka_tab.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/kartu.dart';
import '../../widget/kartu_batch.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import 'layar_detail_batch.dart';

/// Jumlah batch aktif yang ditampilkan di Beranda (sisanya lewat "Lihat semua").
const maksBatchDiBeranda = 3;

/// S1 Beranda Mitra Sumber: total residu yang sudah diterima pengolah, batch perlu revisi, dan batch aktif.
class LayarBerandaSumber extends StatelessWidget {
  const LayarBerandaSumber({super.key});

  void _bukaDetail(BuildContext context, String kode) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LayarDetailBatch(kode: kode)));
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final mitra = data.pengguna;
    final teks = Theme.of(context).textTheme;
    if (mitra == null) return const SizedBox.shrink();
    final ringkasan = ringkasanSumber(data.batchSaya);

    return Scaffold(
      appBar: KepalaAplikasi(pengguna: mitra, onAvatar: () => KerangkaTab.pindah(context, TabSumber.profil)),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          // Sapaan
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${salamWaktu(DateTime.now())},', style: teks.bodyLarge!.copyWith(color: Warna.teksRedup)),
                    Text(mitra.nama, style: teks.headlineMedium),
                  ],
                ),
              ),
              VerifikasiBadge(status: mitra.statusVerifikasi),
            ],
          ),
          const SizedBox(height: Ukuran.jarakBesar),

          // Kartu ringkasan hijau tua
          _KartuRingkasan(ringkasan: ringkasan),
          const SizedBox(height: Ukuran.jarakBesar),

          // Batch yang perlu diperbaiki
          if (ringkasan.perluRevisi.isNotEmpty) ...[
            Kartu(
              warna: Warna.peringatanMuda,
              onTap: () => _bukaDetail(context, ringkasan.perluRevisi.first.kode),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Warna.latar,
                      borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
                    ),
                    child: const Icon(Icons.priority_high, color: Warna.peringatanTua),
                  ),
                  const SizedBox(width: Ukuran.jarakSedang),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${ringkasan.perluRevisi.length} batch perlu revisi',
                          style: teks.titleMedium!.copyWith(color: Warna.peringatanTua),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${ringkasan.perluRevisi.first.kode}: ${ringkasan.perluRevisi.first.alasan ?? 'Perlu diperbaiki'}',
                          style: teks.bodySmall!.copyWith(color: Warna.teks),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Warna.peringatanTua),
                ],
              ),
            ),
            const SizedBox(height: Ukuran.jarakBagian),
          ],

          // Batch aktif
          KepalaBagian(
            judul: 'Batch aktif (${ringkasan.aktif.length})',
            teksAksi: 'Lihat semua',
            onAksi: () => KerangkaTab.pindah(context, TabSumber.batch),
          ),
          const SizedBox(height: Ukuran.jarakKecil),
          if (ringkasan.aktif.isEmpty)
            TampilanKosong(
              ikon: Icons.inventory_2_outlined,
              judul: 'Belum ada batch aktif',
              pesan: 'Catat residu yang siap disalurkan, admin akan meneruskannya ke mitra pengolah.',
              aksi: FilledButton(
                onPressed: () => KerangkaTab.pindah(context, TabSumber.catat),
                child: const Text('Catat batch'),
              ),
            )
          else
            for (final batch in ringkasan.aktif.take(maksBatchDiBeranda)) ...[
              KartuBatch(
                batch: batch,
                kategori: data.kategoriById(batch.kategoriId),
                jalur: data.jalurById(batch.jalurId),
                onTap: () => _bukaDetail(context, batch.kode),
              ),
              const SizedBox(height: Ukuran.jarakSedang),
            ],
          const SizedBox(height: Ukuran.jarakKecil),
          const KotakInfo(
            teks:
                'Pastikan wadah residu tertutup rapat dan terpisah dari plastik sebelum diserahkan ke mitra pengolah.',
          ),
        ],
      ),
    );
  }
}

/// Kartu hijau tua: total diterima, rincian per jalur, dan tombol catat batch.
class _KartuRingkasan extends StatelessWidget {
  const _KartuRingkasan({required this.ringkasan});

  final RingkasanSumber ringkasan;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final putihRedup = Warna.latar.withValues(alpha: 0.75);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Warna.brandTua, borderRadius: BorderRadius.circular(Ukuran.radiusKartu)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 18, color: putihRedup),
              const SizedBox(width: 8),
              Flexible(
                child: Text('Total diterima mitra pengolah', style: teks.bodyMedium!.copyWith(color: putihRedup)),
              ),
            ],
          ),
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
              for (final (i, jalur) in data.jalurAktif.indexed) ...[
                if (i > 0) const SizedBox(width: Ukuran.jarakSedang),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(Ukuran.jarakSedang),
                    decoration: BoxDecoration(
                      color: Warna.latar.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(jalur.nama, style: teks.bodySmall!.copyWith(color: putihRedup)),
                        const SizedBox(height: 2),
                        Text(
                          formatKg(ringkasan.diterimaPerJalurKg[jalur.id] ?? 0),
                          style: teks.titleLarge!.copyWith(color: Warna.latar),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Warna.latar, foregroundColor: Warna.brandTua),
              onPressed: () => KerangkaTab.pindah(context, TabSumber.catat),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Catat batch baru'),
            ),
          ),
        ],
      ),
    );
  }
}
