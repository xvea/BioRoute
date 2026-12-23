import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/format.dart';
import '../../logika/hitung.dart';
import '../../logika/penerimaan.dart';
import '../../logika/validasi.dart';
import '../../model/batch.dart';
import '../../model/status.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/ikon_kategori.dart';
import '../../widget/kartu.dart';
import '../../widget/kepala_aplikasi.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import '../../widget/tombol_kirim.dart';

/// P5 Konfirmasi Penerimaan: mencatat hasil timbang dan kondisi material saat tiba di pengolah.
class LayarKonfirmasiPenerimaan extends StatefulWidget {
  const LayarKonfirmasiPenerimaan({super.key, required this.kode});

  /// Kode batch yang ditimbang.
  final String kode;

  @override
  State<LayarKonfirmasiPenerimaan> createState() => _LayarKonfirmasiPenerimaanState();
}

class _LayarKonfirmasiPenerimaanState extends State<LayarKonfirmasiPenerimaan> with KirimSekali {
  final _berat = TextEditingController();
  var _kondisi = <String>{};

  @override
  void dispose() {
    _berat.dispose();
    super.dispose();
  }

  Future<void> _simpan(Batch batch) async {
    final data = context.read<BioRouteState>();
    final error = cekBerat(_berat.text) ?? cekKondisiTiba(_kondisi);
    if (error != null) {
      tampilkanPesan(context, error, error: true);
      return;
    }
    final hasil = await kirimSekali(
      () => data.konfirmasiPenerimaan(
        batch.kode,
        beratDiterimaKg: ubahKeAngka(_berat.text)!,
        kondisiTiba: urutKondisiTiba(_kondisi),
      ),
    );
    if (!mounted || hasil == null) return;
    if (!hasil.berhasil) {
      tampilkanPesan(context, hasil.pesanError!, error: true);
      return;
    }
    tampilkanPesan(context, 'Penerimaan ${batch.kode} disimpan: ${formatKg(hasil.batch!.beratDiterimaKg)}.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final batch = data.batchByKode(widget.kode);
    if (batch == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Konfirmasi Penerimaan')),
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
    final petugas = data.pengguna;
    final bisaDikonfirmasi = batch.status == StatusBatch.dijadwalkan;
    final toleransi = data.parameter.toleransiSelisihKg;
    final info = hitungInfoSelisih(
      laporanKg: batch.beratKg,
      diterimaKg: ubahKeAngka(_berat.text),
      toleransiKg: toleransi,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Penerimaan')),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          // Ringkasan batch
          Kartu(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(batch.kode, style: teks.labelLarge!.copyWith(color: Warna.teksRedup)),
                          Text(batch.namaMaterial, style: teks.headlineSmall),
                        ],
                      ),
                    ),
                    IkonKategori(kategoriId: batch.kategoriId, ukuran: 44),
                  ],
                ),
                const SizedBox(height: Ukuran.jarakSedang),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: Ukuran.jarakSedang, vertical: 6),
                  decoration: BoxDecoration(
                    color: Warna.brandMuda,
                    borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
                  ),
                  child: Column(
                    children: [
                      BarisInfo(
                        label: 'Sumber',
                        nilai: sumber?.nama ?? batch.sumberId,
                        ikon: Icons.storefront_outlined,
                      ),
                      BarisInfo(
                        label: 'Laporan sumber',
                        nilai: '${formatKg(batch.beratKg)} dilaporkan',
                        ikon: Icons.scale_outlined,
                      ),
                      BarisInfo(
                        label: 'Jadwal',
                        nilai: '${formatTanggalSingkat(batch.jadwalSerah)} WIB',
                        ikon: Icons.event_outlined,
                      ),
                      BarisInfo(label: 'Cara serah', nilai: batch.metode.label, ikon: Icons.swap_horiz),
                      if (sumber != null) BarisInfo(label: 'Telepon', nilai: sumber.telepon, ikon: Icons.call_outlined),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Ukuran.jarakBagian),

          if (!bisaDikonfirmasi) ...[
            if (statusSudahTiba.contains(batch.status))
              KotakInfo(
                judul: 'Penerimaan sudah dicatat',
                teks: 'Batch ini berstatus ${batch.status.label}. Berat diterima: ${formatKg(batch.beratDiterimaKg)}.',
              )
            else
              KotakInfo(
                judul: 'Belum bisa dikonfirmasi',
                teks:
                    'Penerimaan hanya bisa dicatat untuk batch berstatus Dijadwalkan. '
                    'Status batch ini: ${batch.status.label}.',
                jenis: JenisInfo.peringatan,
              ),
          ] else ...[
            // Timbangan
            Row(
              children: [
                Expanded(child: Text('Timbangan aktual', style: teks.titleMedium)),
                Text('Wajib', style: teks.labelMedium!.copyWith(color: Warna.teksRedup)),
              ],
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            Kartu(
              warna: Warna.brandMuda,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BERAT DITIMBANG', style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                  TextField(
                    key: const Key('isian-berat-diterima'),
                    controller: _berat,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: teks.displaySmall!.copyWith(color: Warna.brandTua),
                    decoration: InputDecoration(
                      hintText: '0',
                      suffixIcon: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text('kg', style: teks.titleLarge!.copyWith(color: Warna.teksRedup)),
                      ),
                      suffixIconConstraints: const BoxConstraints(minWidth: 32),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Ukuran.jarakKecil),
            Text(
              'Timbang material di lokasimu lalu isi beratnya. Desimal pakai koma, contoh 7,6.',
              style: teks.bodySmall,
            ),
            if (info != null) ...[
              const SizedBox(height: Ukuran.jarakSedang),
              KotakInfo(
                judul: teksSelisih(info),
                teks: info.lewatToleransi
                    ? 'Di atas toleransi ${formatKg(toleransi)}. Pastikan timbangan sudah benar, karena admin akan melihat selisih ini.'
                    : 'Masih dalam toleransi ${formatKg(toleransi)} yang ditetapkan admin.',
                jenis: info.lewatToleransi ? JenisInfo.peringatan : JenisInfo.info,
              ),
            ],
            const SizedBox(height: Ukuran.jarakBagian),

            // Kondisi saat tiba
            Row(
              children: [
                Expanded(child: Text('Kondisi saat tiba', style: teks.titleMedium)),
                Text('Pilih minimal satu', style: teks.labelMedium!.copyWith(color: Warna.teksRedup)),
              ],
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            Wrap(
              spacing: Ukuran.jarakKecil,
              runSpacing: Ukuran.jarakKecil,
              children: [
                for (final kondisi in opsiKondisiTiba)
                  FilterChip(
                    label: Text(kondisi),
                    selected: _kondisi.contains(kondisi),
                    onSelected: (pilih) => setState(() => _kondisi = ubahKondisiTiba(_kondisi, kondisi, pilih: pilih)),
                  ),
              ],
            ),
            if (_kondisi.any(kondisiTibaBermasalah.contains)) ...[
              const SizedBox(height: Ukuran.jarakSedang),
              KotakInfo(
                teks:
                    'Kondisi ini akan tercatat di riwayat batch dan terlihat oleh mitra sumber. '
                    'Hubungi sumber di ${sumber?.telepon ?? 'nomor yang terdaftar'} bila perlu.',
                jenis: JenisInfo.peringatan,
              ),
            ],
            const SizedBox(height: Ukuran.jarakSedang),
            const KotakInfo(teks: teksKeamananMaterial),
            const SizedBox(height: Ukuran.jarakBagian),

            // Petugas
            Kartu(
              child: Row(
                children: [
                  AvatarInisial(mitra: petugas, ukuran: 44),
                  const SizedBox(width: Ukuran.jarakSedang),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PETUGAS PENERIMA', style: teks.labelSmall!.copyWith(color: Warna.teksRedup)),
                        Text(petugas?.penanggungJawab ?? tandaKosong, style: teks.titleMedium),
                        Text(petugas?.nama ?? '', style: teks.bodySmall),
                      ],
                    ),
                  ),
                  if (petugas != null) VerifikasiBadge(status: petugas.statusVerifikasi),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: bisaDikonfirmasi
          ? BilahAksiBawah(
              children: [
                TombolKirim(
                  label: 'Simpan penerimaan',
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
