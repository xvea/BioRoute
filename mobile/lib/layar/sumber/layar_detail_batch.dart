import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/daftar_batch.dart';
import '../../logika/format.dart';
import '../../logika/hitung.dart';
import '../../model/batch.dart';
import '../../model/status.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/deret_foto.dart';
import '../../widget/ikon_kategori.dart';
import '../../widget/kartu.dart';
import '../../widget/route_badge.dart';
import '../../widget/segarkan.dart';
import '../../widget/status_badge.dart';
import '../../widget/tata_letak.dart';
import 'layar_catat_batch.dart';

/// Label singkat setiap tahap di pelacak status (urutan sama dengan [tahapBatch]).
const labelTahap = ['Diajukan', 'Tersedia', 'Terjadwal', 'Di tujuan', 'Diproses', 'Selesai'];

/// S7 Detail Batch: status, pelacakan tahap, informasi serah terima, berat, dan riwayat.
class LayarDetailBatch extends StatelessWidget {
  const LayarDetailBatch({super.key, required this.kode});

  /// Kode batch yang ditampilkan.
  final String kode;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final batch = data.batchByKode(kode);
    final teks = Theme.of(context).textTheme;

    if (batch == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Batch')),
        body: Center(
          child: TampilanKosong(
            ikon: Icons.search_off,
            judul: 'Batch tidak ditemukan',
            pesan: 'Batch dengan kode $kode tidak ada.',
          ),
        ),
      );
    }

    final kategori = data.kategoriById(batch.kategoriId);
    final jalur = data.jalurById(batch.jalurId);
    final pengolah = data.mitraById(batch.pengolahId);
    final sumber = data.mitraById(batch.sumberId);
    final selisih = selisihBerat(batch);
    final lewatToleransi = melebihiToleransi(batch, data.parameter.toleransiSelisihKg);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Batch')),
      body: Segarkan.diLuarTab(
        child: ListView(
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
                        child: Text(batch.kode, style: teks.labelLarge!.copyWith(color: Warna.teksRedup)),
                      ),
                      StatusBadge(status: batch.status),
                    ],
                  ),
                  const SizedBox(height: Ukuran.jarakSedang),
                  Row(
                    children: [
                      IkonKategori(kategoriId: batch.kategoriId, ukuran: 52),
                      const SizedBox(width: Ukuran.jarakSedang),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(batch.namaMaterial, style: teks.headlineSmall),
                            Text('${formatKg(batch.beratKg)} dilaporkan', style: teks.titleSmall),
                            Text(
                              '${kategori?.nama ?? 'Kategori'} · diajukan ${formatTanggalJam(batch.diajukanPada)}',
                              style: teks.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (batch.status == StatusBatch.perluRevisi || batch.status == StatusBatch.ditolak) ...[
              const SizedBox(height: Ukuran.jarakSedang),
              KotakInfo(
                judul: batch.status == StatusBatch.perluRevisi ? 'Perlu revisi' : 'Batch ditolak',
                teks: batch.alasan ?? '-',
                jenis: batch.status == StatusBatch.perluRevisi ? JenisInfo.peringatan : JenisInfo.bahaya,
              ),
            ],
            const SizedBox(height: Ukuran.jarakBagian),

            // Pelacakan tahap
            const KepalaBagian(judul: 'Pelacakan status'),
            const SizedBox(height: Ukuran.jarakKecil),
            Kartu(child: _PelacakTahap(batch: batch)),
            const SizedBox(height: Ukuran.jarakBagian),

            // Informasi serah terima
            const KepalaBagian(judul: 'Informasi serah terima'),
            const SizedBox(height: Ukuran.jarakKecil),
            Kartu(
              child: Column(
                children: [
                  BarisInfo(label: 'Kategori', nilai: kategori?.nama ?? tandaKosong),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text('Jalur pemanfaatan', style: teks.bodyMedium!.copyWith(color: Warna.teksRedup)),
                        ),
                        RouteBadge(jalur: jalur),
                      ],
                    ),
                  ),
                  BarisInfo(label: 'Mitra pengolah', nilai: pengolah?.nama ?? 'Belum ditentukan admin'),
                  if (pengolah != null) BarisInfo(label: 'Telepon pengolah', nilai: pengolah.telepon),
                  BarisInfo(label: 'Cara serah terima', nilai: batch.metode.label),
                  BarisInfo(label: 'Jadwal serah terima', nilai: formatTanggalJam(batch.jadwalSerah)),
                  BarisInfo(
                    label: 'Lokasi asal',
                    nilai: '${sumber?.nama ?? batch.sumberId}, ${sumber?.kecamatan ?? ''}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: Ukuran.jarakBagian),

            // Berat dan kondisi
            const KepalaBagian(judul: 'Berat dan kondisi'),
            const SizedBox(height: Ukuran.jarakKecil),
            Kartu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BarisInfo(label: 'Berat dilaporkan', nilai: formatKg(batch.beratKg)),
                  BarisInfo(
                    label: 'Berat diterima',
                    nilai: batch.beratDiterimaKg == null
                        ? 'Ditimbang saat serah terima'
                        : formatKg(batch.beratDiterimaKg),
                  ),
                  if (selisih != null)
                    BarisInfo(
                      label: 'Selisih',
                      nilai: lewatToleransi
                          ? '${formatSelisihKg(selisih)} (di atas toleransi)'
                          : formatSelisihKg(selisih),
                      warnaNilai: lewatToleransi ? Warna.peringatan : null,
                    ),
                  if (batch.beratHasilKg != null) BarisInfo(label: 'Hasil olahan', nilai: formatKg(batch.beratHasilKg)),
                  BarisInfo(label: 'Dihasilkan', nilai: formatTanggalJam(batch.waktuDihasilkan)),
                  BarisInfo(label: 'Kondisi', nilai: batch.kondisi.isEmpty ? tandaKosong : batch.kondisi.join(' · ')),
                  if (batch.kondisiTiba.isNotEmpty)
                    BarisInfo(label: 'Kondisi saat tiba', nilai: batch.kondisiTiba.join(' · ')),
                  if (batch.catatan != null) BarisInfo(label: 'Catatan', nilai: batch.catatan!),
                  const SizedBox(height: Ukuran.jarakSedang),
                  Text('${batch.jumlahFoto} foto', style: teks.bodySmall),
                  const SizedBox(height: Ukuran.jarakKecil),
                  DeretFoto(batch: batch),
                ],
              ),
            ),
            const SizedBox(height: Ukuran.jarakBagian),

            // Riwayat
            const KepalaBagian(judul: 'Riwayat'),
            const SizedBox(height: Ukuran.jarakKecil),
            Kartu(
              child: Column(
                children: [
                  for (final riwayat in batch.riwayat.reversed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 5),
                            child: Icon(Icons.circle, size: 8, color: Warna.brand),
                          ),
                          const SizedBox(width: Ukuran.jarakSedang),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(riwayat.keterangan, style: teks.bodyMedium),
                                Text(formatTanggalJam(riwayat.waktu), style: teks.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: batch.status == StatusBatch.perluRevisi
          ? BilahAksiBawah(
              children: [
                FilledButton.icon(
                  onPressed: () =>
                      Navigator.of(context)
                          .push(MaterialPageRoute<void>(builder: (_) => LayarCatatBatch(kodeRevisi: batch.kode))),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Perbaiki batch'),
                ),
              ],
            )
          : null,
    );
  }
}

/// Pelacak 6 tahap batch; tahap yang sudah lewat dicentang, tahap sekarang ditandai titik (atau silang kalau ditolak).
class _PelacakTahap extends StatelessWidget {
  const _PelacakTahap({required this.batch});

  final Batch batch;

  Widget _lingkaran(int i, int indeks, bool berhenti) {
    // Tahap terakhir (Selesai) yang sudah tercapai juga dicentang
    final sudahLewat = i < indeks || (i == indeks && batch.status == StatusBatch.selesai);
    final sekarang = i == indeks && !sudahLewat;
    final Color warna;
    final Widget? ikon;
    if (sudahLewat) {
      warna = Warna.brand;
      ikon = const Icon(Icons.check, size: 14, color: Warna.latar);
    } else if (sekarang) {
      warna = berhenti ? Warna.bahaya : Warna.brandTua;
      ikon = Icon(berhenti ? Icons.close : Icons.circle, size: berhenti ? 14 : 8, color: Warna.latar);
    } else {
      warna = Warna.latarRedup;
      ikon = null;
    }
    return CircleAvatar(radius: 12, backgroundColor: warna, child: ikon);
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final indeks = indeksTahap(batch);
    final berhenti = batch.status == StatusBatch.ditolak;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < tahapBatch.length; i++)
              Expanded(
                child: Column(
                  children: [
                    _lingkaran(i, indeks, berhenti),
                    const SizedBox(height: 4),
                    Text(
                      labelTahap[i],
                      textAlign: TextAlign.center,
                      style: teks.labelSmall!.copyWith(
                        fontSize: 10,
                        color: i == indeks ? Warna.brandTua : Warna.teksRedup,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: Ukuran.jarakSedang),
        Text(
          berhenti
              ? 'Batch berhenti di tahap ${labelTahap[indeks]} karena ditolak.'
              : 'Tahap ${indeks + 1} dari ${tahapBatch.length}: ${batch.status.label}.',
          style: teks.bodySmall,
        ),
      ],
    );
  }
}
