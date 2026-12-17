import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/daftar_batch.dart';
import '../../logika/format.dart';
import '../../logika/hitung.dart';
import '../../navigasi/kerangka_peran.dart';
import '../../navigasi/kerangka_tab.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/kartu_batch.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/tata_letak.dart';
import 'layar_detail_batch.dart';

/// S6 Batch Saya: semua batch milik Mitra Sumber, bisa dicari dan disaring per status.
class LayarBatchSaya extends StatefulWidget {
  const LayarBatchSaya({super.key});

  @override
  State<LayarBatchSaya> createState() => _LayarBatchSayaState();
}

class _LayarBatchSayaState extends State<LayarBatchSaya> {
  final _cari = TextEditingController();
  var _saringan = SaringanBatch.semua;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final semua = data.batchSaya;
    final jumlah = hitungPerSaringan(semua);
    final hasil = saringBatch(semua, saringan: _saringan, kueri: _cari.text);
    final kelompok = kelompokkanPerBulan(hasil);
    final diterimaKg = totalKg(semua.where((b) => statusSudahTiba.contains(b.status)));

    return Scaffold(
      appBar: KepalaAplikasi(pengguna: data.pengguna, onAvatar: () => KerangkaTab.pindah(context, TabSumber.profil)),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          Text('Batch Saya', style: teks.headlineLarge),
          Text(
            '${semua.length} batch · ${formatKg(diterimaKg)} diterima pengolah',
            style: teks.bodyMedium!.copyWith(color: Warna.teksRedup),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          TextField(
            key: const Key('isian-cari-batch'),
            controller: _cari,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari kode atau nama material',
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
                for (final saringan in SaringanBatch.values)
                  Padding(
                    padding: const EdgeInsets.only(right: Ukuran.jarakKecil),
                    child: ChoiceChip(
                      label: Text('${saringan.label} (${jumlah[saringan]})'),
                      selected: _saringan == saringan,
                      onSelected: (_) => setState(() => _saringan = saringan),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          if (hasil.isEmpty)
            TampilanKosong(
              ikon: Icons.inventory_2_outlined,
              judul: semua.isEmpty ? 'Belum ada batch' : 'Tidak ada batch yang cocok',
              pesan: semua.isEmpty
                  ? 'Batch yang kamu catat akan muncul di sini.'
                  : 'Coba ubah kata kunci atau pilih saringan lain.',
              aksi: semua.isEmpty
                  ? FilledButton(
                      onPressed: () => KerangkaTab.pindah(context, TabSumber.catat),
                      child: const Text('Catat batch'),
                    )
                  : null,
            )
          else
            for (final grup in kelompok) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: Ukuran.jarakSedang),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(grup.judul.toUpperCase(), style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                    ),
                    Text('${grup.batch.length} batch', style: teks.labelMedium!.copyWith(color: Warna.teksRedup)),
                  ],
                ),
              ),
              for (final batch in grup.batch) ...[
                KartuBatch(
                  batch: batch,
                  kategori: data.kategoriById(batch.kategoriId),
                  jalur: data.jalurById(batch.jalurId),
                  onTap: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => LayarDetailBatch(kode: batch.kode))),
                ),
                const SizedBox(height: Ukuran.jarakSedang),
              ],
              const SizedBox(height: Ukuran.jarakKecil),
            ],
        ],
      ),
    );
  }
}
