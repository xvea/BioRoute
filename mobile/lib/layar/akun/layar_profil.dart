import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../model/status.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/kartu.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/route_badge.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';

/// Profil mitra yang sedang masuk (tab Profil untuk kedua peran), berisi data akun dan tombol keluar.
class LayarProfil extends StatelessWidget {
  const LayarProfil({super.key});

  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu masuk lagi untuk mencatat atau menerima batch.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Keluar')),
        ],
      ),
    );
    if (keluar == true && context.mounted) context.read<BioRouteState>().keluar();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final mitra = data.pengguna;
    final teks = Theme.of(context).textTheme;
    if (mitra == null) return const SizedBox.shrink();

    final sumber = mitra.peran == PeranMitra.sumber;
    final namaKategori = mitra.kategoriIds.map((id) => data.kategoriById(id)?.nama ?? id).join(', ');

    return Scaffold(
      appBar: KepalaAplikasi(pengguna: mitra),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          Kartu(
            child: Column(
              children: [
                AvatarInisial(mitra: mitra, ukuran: 72),
                const SizedBox(height: Ukuran.jarakSedang),
                Text(mitra.nama, style: teks.headlineSmall, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(mitra.peran.label, style: teks.bodyMedium!.copyWith(color: Warna.teksRedup)),
                const SizedBox(height: Ukuran.jarakSedang),
                VerifikasiBadge(status: mitra.statusVerifikasi),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBagian),
          const KepalaBagian(judul: 'Data mitra'),
          const SizedBox(height: Ukuran.jarakKecil),
          Kartu(
            child: Column(
              children: [
                BarisInfo(label: 'ID mitra', nilai: mitra.id, ikon: Icons.badge_outlined),
                BarisInfo(label: 'Penanggung jawab', nilai: mitra.penanggungJawab, ikon: Icons.person_outline),
                BarisInfo(label: 'Telepon', nilai: mitra.telepon, ikon: Icons.phone_outlined),
                BarisInfo(label: 'Email', nilai: mitra.email, ikon: Icons.mail_outline),
                BarisInfo(label: 'Alamat', nilai: mitra.alamat, ikon: Icons.place_outlined),
                BarisInfo(label: 'Kecamatan', nilai: mitra.kecamatan, ikon: Icons.map_outlined),
                BarisInfo(
                  label: 'Terdaftar sejak',
                  nilai: formatTanggal(mitra.diajukanPada),
                  ikon: Icons.event_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBagian),
          KepalaBagian(judul: sumber ? 'Residu yang dihasilkan' : 'Layanan pengolahan'),
          const SizedBox(height: Ukuran.jarakKecil),
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sumber) ...[
                  BarisInfo(label: 'Kategori', nilai: namaKategori.isEmpty ? tandaKosong : namaKategori),
                  BarisInfo(label: 'Perkiraan per hari', nilai: formatKg(mitra.estimasiKgPerHari)),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Jalur', style: teks.bodyMedium!.copyWith(color: Warna.teksRedup)),
                        ),
                        RouteBadge(jalur: data.jalurById(mitra.jalurId)),
                      ],
                    ),
                  ),
                  BarisInfo(label: 'Kapasitas per hari', nilai: formatKg(mitra.kapasitasKgPerHari)),
                ],
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          const KotakInfo(
            teks: 'Perubahan data mitra dilakukan oleh admin BioRoute. Hubungi admin bila ada data yang perlu diperbarui.',
          ),
          const SizedBox(height: Ukuran.jarakBagian),
          OutlinedButton.icon(
            onPressed: () => _konfirmasiKeluar(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: Warna.bahaya,
              side: BorderSide(color: Warna.bahaya.withValues(alpha: 0.3)),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          Text('BioRoute Mobile · versi demo (data contoh)', textAlign: TextAlign.center, style: teks.bodySmall),
        ],
      ),
    );
  }
}
